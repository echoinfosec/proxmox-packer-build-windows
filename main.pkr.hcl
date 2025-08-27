packer {
    required_plugins {
        vmware = {
            version = "~> 1"
            source = "github.com/hashicorp/proxmox"
        }
        windows-update = {
            version = "0.14.0"
            source = "github.com/rgl/windows-update"
        }
    }
}


locals {
    buildtime = formatdate("YYYY-MM-DD hh:mm ZZZ", timestamp())
}

source "proxmox-iso" "windows" {
    # connect to proxmox
    insecure_skip_tls_verify    = var.proxmox_skip_tls_verify
    proxmox_url                 = var.proxmox_url
    node                        = var.proxmox_node
    username                    = var.api_username
    password                    = var.api_password

    # iso instructions
    boot_iso {
        iso_file    = var.iso_url[var.win_version]
        type        = "ide"
        unmount     = false
    }


    additional_iso_files {
        cd_files = ["./scripts/fix-network.ps1", "./scripts/enable-winrm.ps1", "./scripts/disable-winrm.ps1"]
        # dynamically populate the Autounattend.xml file with variables
        cd_content = { 
            "Autounattend.xml" = templatefile("./Autounattend.xml.tftpl", { 
                image_name      = var.image_name[var.win_version],
                virtio_version  = var.virtio_version[var.win_version],
                win_version     = var.win_version,
                timezone        = var.timezone,
                locale          = var.locale,
                username        = var.winadmin_username,
                password        = var.winadmin_password,
                admin_password  = var.default_admin_password
            })
        }
        cd_label            = "Unattend"
        iso_storage_pool    = "${var.iso_storage_pool}"
        unmount             = true
        device              = "sata0"
    }

    additional_iso_files {
        iso_file      = "local:iso/virtio-win.iso"
        unmount       = true
        device        = "sata1"
    }

    # template info
    vm_name                 = "template-win${var.win_version}"
    template_name           = "template-win${var.win_version}"
    template_description    = "Generated on ${local.buildtime} by Packer"

    # machine specs
    memory      = var.memory
    cores       = var.cpu
    sockets     = 2

    disks {
        storage_pool    = var.disk_storage_pool
        disk_size       = var.disk_size
        type            = "ide"     # required for windows
        format          = "raw"
    }

    network_adapters {
        bridge  = "vmbr0"
        model   = "virtio"  # required for packer
    }

    # Boot
    boot_wait = "1m30s"

    # winrm
    communicator          = "winrm"
    winrm_username        = var.winadmin_username
    winrm_password        = var.winadmin_password
    winrm_port            = 5985
    winrm_timeout         = "30m"
    winrm_insecure        = true
    winrm_use_ssl         = false
}


build {
    name    = "Basic Windows Build"
    sources = ["source.proxmox-iso.windows"]

    provisioner "windows-restart" {
    }

    # update windows, excluding preview updates
    provisioner "windows-update" {
        pause_before = "30s"
        search_criteria = "IsInstalled=0"
        filters = [
            "exclude:$_.Title -like '*Preview*'",
            "include:$true"
        ]
    }

    provisioner "windows-restart" {
    }

    # set winrm start to auto
    provisioner "windows-shell" {
        inline = [ "sc config winrm start= auto" ]
    }
}
