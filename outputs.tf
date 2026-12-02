output "vms" {
  description = "Windows VMs keyed by name."
  value = {
    for name, vm in openstack_compute_instance_v2.windows : name => {
      id         = vm.id
      private_ip = vm.access_ip_v4
    }
  }
}

output "security_group_id" {
  description = "ID of the security group attached to the VMs."
  value       = openstack_networking_secgroup_v2.windows.id
}
