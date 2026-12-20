module "management_groups" {
  source = "./modules/management_groups"
}

module "hub_spoke" {
  source   = "./modules/hub_spoke"
  location = "eastus2"
  tags = {
    ManagedBy = "Terraform"
    Framework = "CAF"
  }
}
