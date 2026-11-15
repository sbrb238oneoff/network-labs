resource "cml2_node" "source" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "SRC"
  nodedefinition = "alpine"
  ram            = 512
  x              = 0
  y              = 180

  configuration = <<-EOT
    hostname SRC
    ip addr add 172.16.10.10/24 dev eth0
    ip link set eth0 up
    ip route add default via 172.16.10.1
  EOT
}

resource "cml2_node" "receiver" {
  lab_id         = cml2_lab.sr_lab.id
  label          = "RCV"
  nodedefinition = "alpine"
  ram            = 512
  x              = 300
  y              = 180

  configuration = <<-EOT
    hostname RCV
    ip addr add 172.16.20.10/24 dev eth0
    ip link set eth0 up
    ip route add default via 172.16.20.1
  EOT
}

resource "cml2_link" "pe1_source" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.pe1.id
  slot_a = 1
  node_b = cml2_node.source.id
  slot_b = 0
}

resource "cml2_link" "pe2_receiver" {
  lab_id = cml2_lab.sr_lab.id
  node_a = cml2_node.pe2.id
  slot_a = 1
  node_b = cml2_node.receiver.id
  slot_b = 0
}