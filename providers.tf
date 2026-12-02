terraform {
  required_providers {
    vault = {
      source  = "hashicorp/vault"
      version = ">= 5.10.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 3.0.1"
    }

    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }

    technitium = {
      source  = "registry.terraform.io/bartei/technitium"
      version = "1.0.1"
    }

    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.29.2"
    }
  }
}

provider "vault" {
  address = "https://openbao.k8s.deep-thonk.com"
}

provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "admin@k8s-deep-thonk"
}

provider "random" {
}

provider "technitium" {
  server_url = var.technitium_server_url
  api_token  = var.technitium_api_token
}

provider "tailscale" {
  api_key = var.tailscale_api_token
  tailnet = "taile812.ts.net"
}
