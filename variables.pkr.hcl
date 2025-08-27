
# location and language

variable "timezone" {
    type = string
}

variable "locale" {
    type    = string
    default = "en-US"
}


# machine credentials and connections

variable "default_admin_password" {
    type        = string
    description = "The password for the default local Administrator."
    default     = "AdminPassword"
}

variable "winadmin_username" {
    type        = string
    description = "The username for the local admin account to use for setup."
    default     = "packer"
}

variable "winadmin_password" {
    type        = string
    description = "The password for the local admin account to use for setup."
    default     = "packer"
}

variable "winrm_timeout" {
    type        = string
    description = "The maximum amount of time Packer will wait to connect before giving up."
    default     = "2h"
}


# machine specs

variable "disk_size" {
    type    = string
    default = "20G"
}

variable "memory" {
    type    = string
    default = "4096"
}

variable "cpu" {
    type    = string
    default = "4"
}


# windows version mappings

variable "win_version" {
  type          = string
  description   = "The Windows version to build. Must be one of: 10, 2016, 2019."

  validation {
    condition       = contains(["10", "2016", "2019"], var.win_version)
    error_message   = "Windows version must be one of: 10, 2016, 2019."
  }
}

variable "image_name" {
    type = map(string)
    description = "Windows versions mapped to their image name."
    default = {
        "10": "Windows 10 Enterprise Evaluation",
        "2016": "Windows Server 2016 SERVERSTANDARD",
        "2019": "Windows Server 2019 SERVERDATACENTER"
    }
}

variable "virtio_version" {
    type = map(string)
    description = "Windows versions mapped to their VirtIO drivers' file path."
    default = {
        "10": "w10",
        "2016": "2k16",
        "2019": "2k19"
    }
}

variable "iso_url" {
    type = map(string)
    description = "Windows versions mapped to their ISOs' file path."
    default = {
        "10": "local:iso/windows10.iso",
        "2016": "local:iso/windows2016.iso",
        "2019": "local:iso/windows2019.iso"
    }
}


# proxmox variables

variable "proxmox_skip_tls_verify" {
    description = "Whether Packer should only connect to Proxmox if it can verify the certificate. Should be true if there is not a valid certificate, and false if there is."
    type        = bool
}

variable "proxmox_url" {
    description = "The URL of the Proxmox server API, including port and path."
    type        = string
}

variable "proxmox_node" {
    description = "The name of the Proxmox node, which should be the same as its hostname."
    type        = string
}

variable "api_username" {
    description = "The username of an an account with the ability to manage machines."
    type        = string
}

variable "api_password" {
    description = "The password of an an account with the ability to manage machines."
    type        = string
}

variable "iso_storage_pool" {
    description = "The name of the storage pool where uploaded ISOs are stored."
    type        = string
}

variable "disk_storage_pool" {
    description = "The name of the storage pool where virtual machine disks are stored."
    type        = string
}
