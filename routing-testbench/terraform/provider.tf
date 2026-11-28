provider "cml2" {
  address     = var.cml_address
  username    = var.cml_username
  password    = var.cml_password
  skip_verify = true # DevNet CML commonly uses an internal CA.
}
