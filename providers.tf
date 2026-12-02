# Credentials come from clouds.yaml (~/.config/openstack/clouds.yaml,
# /etc/openstack/clouds.yaml, or ./clouds.yaml). Nothing secret lives here.
provider "openstack" {
  cloud = var.cloud
}
