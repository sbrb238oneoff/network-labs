resource "cml2_lab" "sr_lab" {
  title       = "SR-MPLS Lab"
  description = "IS-IS Segment Routing MPLS and L3VPN"
}

resource "cml2_node" "pe1" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "PE1"
  nodedefinition = "cat8000v"
  x              = 0
  y              = 0
  configuration  = file("${path.module}/../configs/pe1.cfg")
}

resource "cml2_lifecycle" "start" {
  lab_id = cml2_lab.sr_lab.id
  state  = "STARTED"

  depends_on = [
    cml2_node.pe1,
    cml2_node.p1,
    cml2_node.pe2,
    cml2_link.pe1_p1,
    cml2_link.p1_pe2,
    cml2_link.pe1_source,
    cml2_link.pe2_receiver,
    cml2_link.mgmt_uplink,
    cml2_link.mgmt_pe1,
    cml2_link.mgmt_p1,
    cml2_link.mgmt_pe2
  ]
}
resource "cml2_node" "p1" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "P1"
  nodedefinition = "cat8000v"
  x              = 150
  y              = 0
  configuration  = file("${path.module}/../configs/p1.cfg")
}

resource "cml2_node" "pe2" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "PE2"
  nodedefinition = "cat8000v"
  x              = 300
  y              = 0
  configuration  = file("${path.module}/../configs/pe2.cfg")
}

resource "cml2_link" "pe1_p1" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.pe1.id
  slot_a = 0
  node_b = cml2_node.p1.id
  slot_b = 0
}

resource "cml2_link" "p1_pe2" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.p1.id
  slot_a = 1
  node_b = cml2_node.pe2.id
  slot_b = 0
}