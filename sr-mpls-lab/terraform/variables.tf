variable "cml_address" {
  type    = string
  default = "https://10.10.20.161"
}

variable "cml_username" {
  type    = string
  default = "developer"
}

variable "cml_password" {
  type      = string
  sensitive = true
}
