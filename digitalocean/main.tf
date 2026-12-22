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
    source_addresses = ["0.0.0.0/0", "::/0"] # Open to the internet so GitHub Actions runners can reach it. key-only login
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

  outbound_rule {
    protocol              = "udp"
    port_range            = "all"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

output "crud-mongo" {
  value = digitalocean_droplet.crud-mongo.ipv4_address
}
