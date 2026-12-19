
variable "alert_email" {
  description = "Email address for ShopScale AWS alerts"
  type        = string
}


variable "image_tag" {
  description = "Docker image tag for ShopScale deployment"
  type        = string
  default     = "initial"
}

