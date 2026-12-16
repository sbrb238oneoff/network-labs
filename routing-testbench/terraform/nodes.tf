locals {
  routers = {
    R1 = { x = 0, y = 0 }
    R2 = { x = 250, y = 0 }
    R3 = { x = 500, y = 0 }
    R4 = { x = 750, y = 0 }
    R5 = { x = 125, y = 180 }
  }

  hosts = {
    SRC = {
      x          = -190
      y          = 0
      ip_address = "172.16.10.10/24"
      gateway    = "172.16.10.1"
    }
    RCV = {
      x          = 950
      y          = 0
      ip_address = "172.16.20.10/24"
      gateway    = "172.16.20.1"
    }
  }
}

resource "cml2_node" "routers" {
  for_each = local.routers

  lab_id         = cml2_lab.routing.id
  label          = each.key
  nodedefinition = var.router_nodedefinition
  configuration  = file("${path.module}/../configs/${lower(each.key)}.cfg")
  x              = each.value.x
  y              = each.value.y
}

resource "cml2_node" "hosts" {
  for_each = local.hosts

  lab_id         = cml2_lab.routing.id
  label          = each.key
  nodedefinition = var.host_nodedefinition

  configuration = templatefile("${path.module}/../configs/ubuntu.yaml.tftpl", {
    hostname   = lower(each.key)
    ip_address = each.value.ip_address
    gateway    = each.value.gateway
    password   = var.host_password
  })

  x = each.value.x
  y = each.value.y
}