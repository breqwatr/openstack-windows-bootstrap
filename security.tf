resource "openstack_networking_secgroup_v2" "windows" {
  name        = "${local.name_prefix}-sg"
  description = "RDP and ICMP for ${local.name_prefix} Windows VMs"
}

resource "openstack_networking_secgroup_rule_v2" "rdp" {
  for_each = toset(var.rdp_allowed_cidrs)

  security_group_id = openstack_networking_secgroup_v2.windows.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 3389
  port_range_max    = 3389
  remote_ip_prefix  = each.value
  description       = "RDP from ${each.value}"
}

resource "openstack_networking_secgroup_rule_v2" "icmp" {
  for_each = toset(var.rdp_allowed_cidrs)

  security_group_id = openstack_networking_secgroup_v2.windows.id
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "icmp"
  remote_ip_prefix  = each.value
  description       = "ICMP from ${each.value}"
}
