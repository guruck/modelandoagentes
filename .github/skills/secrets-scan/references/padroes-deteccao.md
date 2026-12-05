# Padrões de detecção

## Cloud providers
| Provedor | Regex | FP comum |
| AWS Access Key | `AKIA[0-9A-Z]{16}` | docs, terraform examples |
| AWS Session | `ASIA[0-9A-Z]{16}` | raro em código — quase sempre real |
| Azure | connection strings `DefaultEndpointsProtocol` + `AccountKey=` | sas tokens em URLs públicas |
| GCP | `"private_key": "-----BEGIN PRIVATE KEY` em service-account JSON | fixtures de teste |

## CI/CD e código
| GitHub PAT clássico | `ghp_[A-Za-z0-9]{36}` | quase nunca FP |
| GitHub fine-grained | `github_pat_[A-Za-z0-9_]{82}` | idem |
| GitLab | `glpat-[A-Za-z0-9_-]{20}` | idem |
| npm token | `npm_[A-Za-z0-9]{36}` | idem |

## Comunicação
| Slack | `xox[baprs]-[A-Za-z0-9-]{10,}` | webhooks `hooks.slack.com/services/...` são outra classe |
| Discord webhook | `discord(app)?.com/api/webhooks/\d+/[\w-]+` | tratar como secret |

## Bancos e filas
| URI genérica | `[a-z]+://[^:\/\s]+:[^@\/\s]+@` | localhost dev, `user:pass@host` em docs |
| MongoDB SRV | `mongodb(\+srv)?://` com credencial | idem |

## Criptografia
| Chave privada | `-----BEGIN [A-Z ]*PRIVATE KEY( BLOCK)?-----` | chaves de teste em fixtures |
| Chave simétrica | `(?i)(aes|des|secret)[_-]?key\s*[:=]\s*["'][A-Za-z0-9+/=]{16,}` | — |

## JWT e sessões
| JWT | `eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{8,}` | tokens em testes, docs |
| Session cookie hardcoded | `session_secret|SESSION_SECRET` com valor literal | `.env.example` |

## Genéricos de alta entropia
Strings >20 chars em variáveis nomeadas `*secret*|*token*|*key*|*password*`
com charset misto — aplicar triagem de entropia antes de reportar.