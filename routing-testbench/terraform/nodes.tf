locals {
  # Router configurations are intentionally only L3 addressing.
  # Dynamic routing is added in later, independently testable phases.
  routers = {
    R1 = { x = 0, y = 0 }
    R2 = { x = 250, y = 0 }
    R3 = { x = 500, y = 0 }
    R4 = { x = 750, y = 0 }
    R5 = { x = 125, y = 180 }
  }

  hosts = {
    SRC = { x = -190, y = 0 }
    RCV = { x = 950, y = 0 }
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
  nodedefinition = var.desktop_nodedefinition
  configuration  = file("${path.module}/../configs/${lower(each.key)}.sh")
  x              = each.value.x
  y              = each.value.y
}
