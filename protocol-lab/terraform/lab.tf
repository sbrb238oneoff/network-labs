resource "cml2_lab" "interview" {
  title       = "Network Interview Lab"
  description = "Cisco routing and automation practice"
}

resource "cml2_node" "r1" {
  lab_id         = cml2_lab.interview.id
  label          = "R1"
  nodedefinition = "iol-xe"
  x              = -150
  y              = 0
}

resource "cml2_node" "r2" {
  lab_id         = cml2_lab.interview.id
  label          = "R2"
  nodedefinition = "iol-xe"
  x              = 150
  y              = 0
}

resource "cml2_link" "r1_r2" {
  lab_id = cml2_lab.interview.id
  node_a = cml2_node.r1.id
  slot_a = 0
  node_b = cml2_node.r2.id
  slot_b = 0
}

resource "cml2_lifecycle" "start" {
  lab_id = cml2_lab.interview.id
  state  = "STARTED"

depends_on = [
  cml2_node.r1,
  cml2_node.r2,
  cml2_node.mgmt_bridge,
  cml2_node.mgmt_switch,
  cml2_link.r1_r2,
  cml2_link.bridge_switch,
  cml2_link.switch_r1,
  cml2_link.switch_r2
]
}

resource "cml2_node" "mgmt_bridge" {
  lab_id         = cml2_lab.interview.id
  label          = "MGMT-BRIDGE"
  nodedefinition = "external_connector"
  configuration  = "System Bridge"
  x              = 0
  y              = -250
}

resource "cml2_node" "mgmt_switch" {
  lab_id         = cml2_lab.interview.id
  label          = "MGMT-SW"
  nodedefinition = "unmanaged_switch"
  x              = 0
  y              = -125
}

resource "cml2_link" "bridge_switch" {
  lab_id = cml2_lab.interview.id
  node_a = cml2_node.mgmt_bridge.id
  node_b = cml2_node.mgmt_switch.id
}

resource "cml2_link" "switch_r1" {
  lab_id = cml2_lab.interview.id
  node_a = cml2_node.mgmt_switch.id
  node_b = cml2_node.r1.id
  slot_b = 1
}

resource "cml2_link" "switch_r2" {
  lab_id = cml2_lab.interview.id
  node_a = cml2_node.mgmt_switch.id
  node_b = cml2_node.r2.id
  slot_b = 1
}