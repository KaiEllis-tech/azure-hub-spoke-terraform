variable "subscription_id" {
  description = "Azure subscription to deploy into"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralus"
}

variable "prefix" {
  description = "Name prefix for resources"
  type        = string
  default     = "hubspoke-lab"
}

variable "vm_size" {
  description = "Size for the test VMs"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Linux admin user on the test VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}
variable "disk_controller_type" {
  description = "Disk controller: SCSI for older VM sizes, NVMe for v6 and newer"
  type        = string
  default     = "SCSI"
}
