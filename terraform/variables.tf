variable "aws_region" {
  description = "Región de AWS"
  type        = string
  default     = "us-west-1"
}

variable "project_name" {
  description = "Nombre base para los recursos"
  type        = string
  default     = "notificacion-service"
}
