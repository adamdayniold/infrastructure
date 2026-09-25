terraform {
  required_version = ">= 1.0.0"
  # Link to HCP Terraform
  cloud {
    organization = "ad-learning"

    workspaces {
      name = "crud-mongodb-production"
    }
  }
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean",
      version = "~> 2.0"
    }
  }
}

# resource "tfe_workspace" "do_space" {
#   name         = "crud-mongodb-workspace"
#   organization = "ad-learning"
# }

# resource "tfe_workspace_settings" "settings" {
#   workspace_id   = tfe_workspace.do_space.id
#   execution_mode = "local" # Or "local"
# }

# variable "do_token" {}
# variable "pvt_key" {}


provider "digitalocean" {}

data "digitalocean_ssh_key" "terraform" {
  name = "Adam-Macbook"
}

resource "digitalocean_droplet" "crud-mongo" {
  image  = "ubuntu-24-04-x64"
  name   = "crud-mongo"
  region = "sgp1"
  size   = "s-1vcpu-1gb"
  tags   = ["crud-mongodb", "stage"]
  ssh_keys = [
    data.digitalocean_ssh_key.terraform.id
  ]
}

resource "digitalocean_firewall" "web_firewall" {
  name = "only-allow-web-and-ssh"

  droplet_ids = [digitalocean_droplet.crud-mongo.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"] # Or restrict to your IP
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  # Outbound: Allow the droplet to talk to the internet (to pull docker images, packages, etc.)
  outbound_rule {
    protocol              = "tcp"
    port_range            = "all"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

output "crud-mongo" {
  value = digitalocean_droplet.crud-mongo.ipv4_address
}

# Allow all outbound traffic (safest for general server updates and internet access)
# outbound_rule {
#   protocol              = "tcp"
#   port_range            = "all"
#   destination_addresses = ["0.0.0.0/0", "::/0"]
# }

# outbound_rule {
#   protocol              = "udp"
#   port_range            = "all"
#   destination_addresses = ["0.0.0.0/0", "::/0"]
# }
