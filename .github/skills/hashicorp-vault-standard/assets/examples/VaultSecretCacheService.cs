// ==============================================================================
// Padrao Corporativo: .NET Cache & Lease Manager para HashiCorp Vault (VaultSharp)
// ==============================================================================
using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.Extensions.Logging;
using VaultSharp;
using VaultSharp.V1.AuthMethods;
using VaultSharp.V1.AuthMethods.AppRole;
using VaultSharp.V1.AuthMethods.AWS;
using VaultSharp.V1.AuthMethods.Azure;
using VaultSharp.V1.AuthMethods.Kubernetes;

namespace Empresa.Security.Vault
{
    public sealed class CachedSecret<T>
    {
        public T Data { get; init; } = default!;
        public string LeaseId { get; init; } = string.Empty;
        public bool Renewable { get; init; }
        public DateTimeOffset RenewAt { get; init; }
        public DateTimeOffset ExpiresAt { get; init; }
    }

    public class VaultSecretCacheService
    {
        private readonly IVaultClient _vaultClient;
        private readonly ILogger<VaultSecretCacheService> _logger;
        private readonly ConcurrentDictionary<string, object> _cache = new();
        private readonly SemaphoreSlim _lock = new(1, 1);

        public VaultSecretCacheService(ILogger<VaultSecretCacheService> logger)
        {
            _logger = logger;
            var vaultAddr = Environment.GetEnvironmentVariable("VAULT_ADDR")
                ?? throw new InvalidOperationException("VAULT_ADDR nao configurado.");

            IAuthMethodInfo authMethod = ResolveAuthMethod();
            var settings = new VaultClientSettings(vaultAddr, authMethod);
            _vaultClient = new VaultClient(settings);
        }

        private static IAuthMethodInfo ResolveAuthMethod()
        {
            var env = (Environment.GetEnvironmentVariable("VAULT_AUTH_METHOD") ?? "KUBERNETES").ToUpperInvariant();
            var role = Environment.GetEnvironmentVariable("VAULT_ROLE") ?? "default-role";

            return env switch
            {
                "KUBERNETES" => new KubernetesAuthMethodInfo(role, System.IO.File.ReadAllText("/var/run/secrets/kubernetes.io/serviceaccount/token")),
                "AWS_IAM" => new IAMAWSAuthMethodInfo(role),
                "AZURE" => new AzureAuthMethodInfo(role),
                "APPROLE" => new AppRoleAuthMethodInfo(
                    Environment.GetEnvironmentVariable("VAULT_ROLE_ID") ?? throw new InvalidOperationException("VAULT_ROLE_ID ausente"),
                    Environment.GetEnvironmentVariable("VAULT_SECRET_ID") ?? throw new InvalidOperationException("VAULT_SECRET_ID ausente")),
                _ => throw new NotSupportedException($"Metodo de autenticacao Vault nao suportado: {env}")
            };
        }

        public async Task<T> GetDynamicDatabaseCredentialsAsync<T>(string dbRole, string mountPoint = "database")
        {
            var cacheKey = $"db:{mountPoint}:{dbRole}";
            var now = DateTimeOffset.UtcNow;

            if (_cache.TryGetValue(cacheKey, out var entry) && entry is CachedSecret<T> cached)
            {
                // Retorna direto do cache se ainda nao atingiu 80% do TTL
                if (now < cached.RenewAt)
                    return cached.Data;

                // Tenta renovar o lease existente antes de buscar um novo
                if (cached.Renewable && now < cached.ExpiresAt && !string.IsNullOrEmpty(cached.LeaseId))
                {
                    await _lock.WaitAsync();
                    try
                    {
                        var renewed = await _vaultClient.V1.System.RenewLeaseAsync(cached.LeaseId, 0);
                        var ttl = TimeSpan.FromSeconds(renewed.LeaseDurationSeconds);
                        var updated = new CachedSecret<T>
                        {
                            Data = cached.Data,
                            LeaseId = renewed.LeaseId,
                            Renewable = renewed.Renewable,
                            ExpiresAt = now.Add(ttl),
                            RenewAt = now.Add(TimeSpan.FromSeconds(renewed.LeaseDurationSeconds * 0.8))
                        };
                        _cache[cacheKey] = updated;
                        return updated.Data;
                    }
                    catch (Exception ex)
                    {
                        _logger.LogWarning(ex, "Falha ao renovar lease {LeaseId}. Buscando nova credencial.", cached.LeaseId);
                    }
                    finally
                    {
                        _lock.Release();
                    }
                }
            }

            // Cache Miss ou Expirado: solicita nova credencial ao Vault com lock para evitar thundering herd
            await _lock.WaitAsync();
            try
            {
                var secret = await _vaultClient.V1.Secrets.Database.GetCredentialsAsync(dbRole, mountPoint);
                var ttl = TimeSpan.FromSeconds(secret.LeaseDurationSeconds);
                var data = (T)(object)secret.Data;

                _cache[cacheKey] = new CachedSecret<T>
                {
                    Data = data,
                    LeaseId = secret.LeaseId,
                    Renewable = secret.Renewable,
                    ExpiresAt = DateTimeOffset.UtcNow.Add(ttl),
                    RenewAt = DateTimeOffset.UtcNow.Add(TimeSpan.FromSeconds(secret.LeaseDurationSeconds * 0.8))
                };

                return data;
            }
            finally
            {
                _lock.Release();
            }
        }

        public void InvalidateCache(string key) => _cache.TryRemove(key, out _);
    }
}
