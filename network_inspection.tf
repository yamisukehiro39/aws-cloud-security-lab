# ==============================================================================
# FICHIER : network_inspection.tf
# RÉSEAU INSPECTION
#
# Rôle : Définit le VPC 10.1.0.0/16 avec un subnet TGW, Firewall et NAT dans chaque AZ.
# Liens : Les passerelles NAT et routes sont dans network_inspection_nat.tf et network_inspection_routes.tf ; le firewall est dans security_firewall.tf.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# VPC Inspection, subnets et Internet Gateway.


# --- inspection_vpc ---
# Crée ce VPC isolé ; ses IDs et CIDR sont réutilisés par les autres composants.
module "inspection_vpc" {
  source = "./modules/vpc"

  vpc_name = "aws-lab-inspection-vpc"
  vpc_cidr = "10.1.0.0/16"
}


# --- inspection_subnets ---
# Crée les subnets nommés de ce VPC à partir des CIDR et AZ de la map ci-dessous.
module "inspection_subnets" {
  source = "./modules/subnets"

  vpc_id = module.inspection_vpc.vpc_id

  subnets = {
    "inspection-tgw-a" = {
      cidr = "10.1.1.0/24"
      az   = "eu-west-3a"
    }

    "inspection-firewall-a" = {
      cidr = "10.1.2.0/24"
      az   = "eu-west-3a"
    }

    "inspection-nat-a" = {
      cidr = "10.1.3.0/24"
      az   = "eu-west-3a"
    }

    "inspection-tgw-b" = {
      cidr = "10.1.11.0/24"
      az   = "eu-west-3b"
    }

    "inspection-firewall-b" = {
      cidr = "10.1.12.0/24"
      az   = "eu-west-3b"
    }

    "inspection-nat-b" = {
      cidr = "10.1.13.0/24"
      az   = "eu-west-3b"
    }
  }
}


# --- inspection_igw ---
# Attache l’IGW au VPC ; les routes publiques sont déclarées séparément.
module "inspection_igw" {
  source = "./modules/internet_gateway"

  vpc_id   = module.inspection_vpc.vpc_id
  igw_name = "aws-lab-inspection-igw"
}
