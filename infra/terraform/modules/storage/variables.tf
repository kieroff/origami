variable "name_prefix" {
  type = string
}

variable "buckets" {
  description = "Map de buckets a criar"
  type = map(object({
    versioning     = bool
    lifecycle_days = number
  }))
}

variable "kms_key_arn" {
  description = "ARN da chave KMS para encryption (vazio = AES256)"
  type        = string
  default     = ""
}

variable "tags" {
  type    = map(string)
  default = {}
}
