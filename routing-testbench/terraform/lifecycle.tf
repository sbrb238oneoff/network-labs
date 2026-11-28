resource "cml2_lifecycle" "start" {
  lab_id = cml2_lab.routing.id
  state  = "STARTED"

  depends_on = [
    cml2_node.routers,
    cml2_node.hosts,
    cml2_link.topology
  ]
}
