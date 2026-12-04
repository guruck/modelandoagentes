variable "aws_region" {
  description = "Região AWS ou região de laboratório associada ao endpoint"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}(-gov)?-[a-z]+-[0-9]+$", var.aws_region))
    error_message = "A região deve seguir o formato AWS, por exemplo us-east-1."
  }
}

variable "bucket_name" {
  description = "Nome globalmente único do bucket de histórico de infraestrutura"
  type        = string

  validation {
    condition     = length(var.bucket_name) >= 3 && length(var.bucket_name) <= 63
    error_message = "O nome do bucket deve conter entre 3 e 63 caracteres."
  }

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name))
    error_message = "Use somente letras minúsculas, números, ponto e hífen."
  }
}

variable "environment" {
  description = "Ambiente de implantação, usado para identificar o recurso"
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "development", "homologation", "production"], var.environment)
    error_message = "O ambiente deve ser lab, development, homologation ou production."
  }
}

variable "aws_endpoint" {
  description = "Endpoint AWS opcional para laboratório, como um emulador compatível com S3"
  type        = string
  default     = ""

  validation {
    condition     = var.aws_endpoint == "" || can(regex("^https?://", var.aws_endpoint))
    error_message = "O endpoint deve ser uma URL HTTP ou HTTPS."
  }
}

variable "additional_tags" {
  description = "Tags adicionais que não contenham dados sensíveis"
  type        = map(string)
  default     = {}
}
