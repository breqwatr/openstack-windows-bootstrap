locals {
  name_prefix = "${var.org_code}-${var.environment}-win"

  # Stable keys: lowering vm_count removes the highest-numbered VMs only.
  vm_names = toset([
    for i in range(1, var.vm_count + 1) : format("%s-%02d", local.name_prefix, i)
  ])

  # Baseline metadata on every instance. User-supplied var.metadata is merged
  # first so these keys always win and stay consistent.
  baseline_metadata = {
    managed_by  = "opentofu"
    stack       = "openstack-windows-bootstrap"
    environment = var.environment
    org_code    = var.org_code
    os_family   = "windows"
  }

  instance_metadata = merge(var.metadata, local.baseline_metadata)
}
