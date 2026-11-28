variable "cml_address" {
  description = "CML controller HTTPS URL for the current reservation."
  type        = string
  default     = "https://10.10.20.161"
}

variable "cml_username" {
  description = "Username for the CML web/API controller."
  type        = string
  default     = "developer"
}

variable "cml_password" {
  description = "CML web/API password. Enter interactively or set TF_VAR_cml_password; do not commit."
  type        = string
  sensitive   = true
}

variable "router_nodedefinition" {
  description = "CML node-definition ID. Must support GigabitEthernet0/0 through 0/2 (IOSv default)."
  type        = string
  default     = "iosv"
}

variable "desktop_nodedefinition" {
  description = "CML graphical Linux desktop node-definition ID."
  type        = string
  default     = "desktop"
}
