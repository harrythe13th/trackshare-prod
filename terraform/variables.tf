variable "region" {
  type    = string
  default = "ap-south-1" # Mumbai, closest to India
}

variable "instance_type" {
  type    = string
  default = "t3.small" # 2 GB RAM; the Go build needs more than a t3.micro comfortably has
}

variable "volume_size_gb" {
  type    = number
  default = 20
}

variable "name" {
  type    = string
  default = "trackshare"
}

# 0.0.0.0/0 = SSH reachable from any device/network. Narrow this if you want.
variable "ssh_allowed_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

# Public keys of your other devices (phone, laptop...). Added to the server by Ansible.
variable "extra_ssh_public_keys" {
  type    = list(string)
  default = []
}
