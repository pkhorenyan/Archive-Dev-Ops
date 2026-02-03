variable "pm_api_url" {
  type        = string
  description = "Proxmox API URL"
}

variable "pm_api_token_id" {
  type        = string
  description = "Proxmox API token ID"
}

variable "pm_api_token_secret" {
  type        = string
  sensitive   = true
  description = "Proxmox API token secret"
}

variable "target_node" {
  type        = string
  default     = "pve"
  description = "Target Proxmox node"
}

variable "template_name" {
  type        = string
  description = "Name of the template to clone"
}

variable "ssh_key" {
  type        = string
  description = "SSH public key for VM access"
}

variable "container_count" {
  type        = number
  default     = 3
  description = "Number of containers to create"
}