resource "openstack_compute_instance_v2" "windows" {
  for_each = local.vm_names

  name            = each.key
  flavor_id       = var.flavor_id
  security_groups = [openstack_networking_secgroup_v2.windows.name]

  # Boot from volume only: the image is copied into a new Cinder volume.
  block_device {
    uuid                  = var.image_id
    source_type           = "image"
    destination_type      = "volume"
    boot_index            = 0
    volume_size           = var.boot_volume_size
    volume_type           = var.boot_volume_type
    delete_on_termination = var.delete_volume_on_termination
  }

  network {
    uuid = var.network_id
  }

  metadata = local.instance_metadata
}
