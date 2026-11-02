terraform {
  required_providers {
    cml2 = {
      source  = "CiscoDevNet/cml2"
      version = "0.8.5"
    }
  }
}

provider "cml2" {
  address     = var.cml_address
  username    = var.cml_username
  password    = var.cml_password
  skip_verify = true
}
