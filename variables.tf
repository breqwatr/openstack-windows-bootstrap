variable "cloud" {
  description = "Name of the cloud entry in clouds.yaml."
  type        = string
}

# Naming convention: <org_code>-<environment>-win-<NN>, e.g. "ops-dev-win-01".
# Windows NetBIOS names are limited to 15 characters. org_code (max 4) and
# environment (3) are constrained so the longest name is exactly 15.
variable "org_code" {
  description = "Short code for the owning organisation or team, 2 to 4 lowercase letters/digits, starting with a letter."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,3}$", var.org_code))
    error_message = "org_code must be 2 to 4 characters, lowercase letters and digits, starting with a letter."
  }
}

variable "environment" {
  description = "Environment code: dev, tst, stg or prd."
  type        = string

  validation {
    condition     = contains(["dev", "tst", "stg", "prd"], var.environment)
    error_message = "environment must be one of: dev, tst, stg, prd."
  }
}

variable "vm_count" {
  description = "Number of Windows VMs to create."
  type        = number
  default     = 3

  validation {
    condition     = var.vm_count >= 1 && var.vm_count <= 99
    error_message = "vm_count must be between 1 and 99."
  }
}

variable "image_id" {
  description = "ID of the Windows image in Glance."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.image_id))
    error_message = "image_id must be a UUID."
  }
}

variable "flavor_id" {
  description = "ID of the flavor used for all VMs."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.flavor_id))
    error_message = "flavor_id must be a UUID."
  }
}

variable "network_id" {
  description = "ID of the existing project network to attach the VMs to."
  type        = string

  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.network_id))
    error_message = "network_id must be a UUID."
  }
}

variable "boot_volume_size" {
  description = "Boot volume size in GB."
  type        = number
  default     = 80
}

variable "boot_volume_type" {
  description = "Cinder volume type for the boot volume. null uses the cloud default."
  type        = string
  default     = null
}

variable "delete_volume_on_termination" {
  description = "Delete the boot volume when the instance is destroyed."
  type        = bool
  default     = true
}

variable "rdp_allowed_cidrs" {
  description = "CIDRs allowed to reach RDP (3389/tcp) and ICMP. Empty means the security group is created with no ingress rules."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.rdp_allowed_cidrs : can(cidrhost(c, 0))])
    error_message = "Every entry in rdp_allowed_cidrs must be a valid CIDR."
  }
}

variable "metadata" {
  description = "Optional extra metadata applied to every instance (e.g. owner, project, cost_centre). Merged over the baseline keys set in locals.tf."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k, v in var.metadata : length(k) <= 255 && length(v) <= 255])
    error_message = "Metadata keys and values must be 255 characters or fewer."
  }
}
