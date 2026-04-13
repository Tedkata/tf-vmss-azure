locals {
  subnets = {
    lb = {
      name           = "snet-lb"
      address_prefix = "10.0.1.0/24"
    }

    app = {
      name           = "snet-app"
      address_prefix = "10.0.2.0/24"
    }

    db = {
      name           = "snet-db"
      address_prefix = "10.0.3.0/24"
    }
  }
}