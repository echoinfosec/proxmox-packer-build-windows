# Proxmox Packer Build Windows

Creates a Windows Proxmox template with Packer. Built for Windows 10, 2016, and 2019

## Usage

### 1. Prerequisites
1. Install Packer
2. Clone this repository
3. Upload the Windows ISO to Proxmox

### 2. Variables
Change the following variables in the given files:

| Variable Name | File Name |
|-|-|
| default_admin_password | variables.pkr.hcl |
| proxmox_url  | proxmox.auto.pkvars.hcl |
| api_username | proxmox.auto.pkvars.hcl |
| api_password | proxmox.auto.pkvars.hcl |
| iso_url      | main.pkr.hcl            |

You may need to change other variables depending on your Proxmox configuration. 

### 3. Execution
In the cloned directory, run:

```bash
packer init .
packer build -var 'win_version=<VERSION>' .
```

Swap `<VERSION>` with the version to build. Example:

```bash
packer build -var 'win_version=2019' .
```

## Info

- Default username: `packer`
- Default password: `packer`
- Default Administrator password: `AdminPassword`

Scripts and Autounattend.xml modified from the awesome [Game of Active Directory](https://github.com/Orange-Cyberdefense/GOAD) project. 
