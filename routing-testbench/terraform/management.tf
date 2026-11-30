resource "cml2_node" "mgmt_ext" {
  lab_id         = cml2_lab.routing.id
  label          = "MGMT-EXT"
  nodedefinition = "external_connector"
  configuration  = "System Bridge"
}

resource "cml2_node" "mgmt_sw" {
  lab_id         = cml2_lab.routing.id
  label          = "MGMT-SW"
  nodedefinition = "unmanaged_switch"
}

resource "cml2_link" "mgmt_uplink" {
  lab_id = cml2_lab.routing.id
  node_a = cml2_node.mgmt_ext.id
  slot_a = 0
  node_b = cml2_node.mgmt_sw.id
  slot_b = 0
}

resource "cml2_link" "mgmt_routers" {
  for_each = {
    R1 = 1
    R2 = 2
    R3 = 3
    R4 = 4
    R5 = 5
  }

  lab_id = cml2_lab.routing.id
  node_a = cml2_node.routers[each.key].id
  slot_a = 3
  node_b = cml2_node.mgmt_sw.id
  slot_b = each.value
}