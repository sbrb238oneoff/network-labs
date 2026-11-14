
# External management connectivity to CML's System Bridge.
# Version 0.8.5 uses the connector label "System Bridge".

resource "cml2_node" "mgmt_ext" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "MGMT-EXT"
  nodedefinition = "external_connector"
  configuration  = "System Bridge"
  x              = 50
  y              = 200
}

resource "cml2_node" "mgmt_sw" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "MGMT-SW"
  nodedefinition = "unmanaged_switch"
  x              = 150
  y              = 200
}

resource "cml2_link" "mgmt_uplink" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.mgmt_ext.id
  slot_a = 0
  node_b = cml2_node.mgmt_sw.id
  slot_b = 0
}

resource "cml2_link" "mgmt_pe1" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.pe1.id
  slot_a = 2 # GigabitEthernet3
  node_b = cml2_node.mgmt_sw.id
  slot_b = 1
}

resource "cml2_link" "mgmt_p1" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.p1.id
  slot_a = 2 # GigabitEthernet3
  node_b = cml2_node.mgmt_sw.id
  slot_b = 2
}

resource "cml2_link" "mgmt_pe2" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.pe2.id
  slot_a = 2 # GigabitEthernet3
  node_b = cml2_node.mgmt_sw.id
  slot_b = 3
}
