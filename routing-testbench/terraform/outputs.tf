output "lab_id" {
  description = "CML lab UUID."
  value       = cml2_lab.routing.id
}

output "router_node_ids" {
  value = { for name, node in cml2_node.routers : name => node.id }
}

output "desktop_node_ids" {
  value = { for name, node in cml2_node.hosts : name => node.id }
}

output "lab_name" {
  value = cml2_lab.routing.title
}
