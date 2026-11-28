terraform {
  required_version = ">= 1.4.0"

  required_providers {
    cml2 = {
      source  = "CiscoDevNet/cml2"
      version = "= 0.8.5"
    }
  }
}
