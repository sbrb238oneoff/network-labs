locals {
  # Fixed slots prevent Terraform from silently changing device interface mapping.
  # IOSv slot0=Gi0/0, slot1=Gi0/1, slot2=Gi0/2; Desktop slot0=eth0.
  links = {
    "src-r1" = { a = "SRC", slot_a = 0, b = "R1", slot_b = 0 }
    "r1-r2"  = { a = "R1", slot_a = 1, b = "R2", slot_b = 0 }
    "r1-r5"  = { a = "R1", slot_a = 2, b = "R5", slot_b = 0 }
    "r5-r2"  = { a = "R5", slot_a = 1, b = "R2", slot_b = 2 }
    "r2-r3"  = { a = "R2", slot_a = 1, b = "R3", slot_b = 0 }
    "r3-r4"  = { a = "R3", slot_a = 1, b = "R4", slot_b = 0 }
    "r4-rcv" = { a = "R4", slot_a = 1, b = "RCV", slot_b = 0 }
  }

  all_node_ids = merge(
    { for name, node in cml2_node.routers : name => node.id },
    { for name, node in cml2_node.hosts : name => node.id }
  )
}

resource "cml2_link" "topology" {
  for_each = local.links

  lab_id = cml2_lab.routing.id
  node_a = local.all_node_ids[each.value.a]
  slot_a = each.value.slot_a
  node_b = local.all_node_ids[each.value.b]
  slot_b = each.value.slot_b
}
