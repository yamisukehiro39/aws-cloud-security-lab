# ==============================================================================
# FICHIER : network_application.tf
# RÉSEAU APPLICATION
#
# Rôle : Définit le VPC 10.0.0.0/16 et les subnets ALB, Web, App, DB et TGW sur deux AZ.
# Liens : Subnets ALB : route Internet via IGW. Subnets privés : route par défaut via TGW. Les routes locales du VPC restent prioritaires pour Web → App → RDS.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# VPC Application, subnets, Internet Gateway et routage.


# --- application_vpc ---
# Crée ce VPC isolé ; ses IDs et CIDR sont réutilisés par les autres composants.
module "application_vpc" {
  source = "./modules/vpc"

  vpc_name = "aws-lab-application-vpc"
  vpc_cidr = "10.0.0.0/16"
}


# --- application_subnets ---
# Crée les subnets nommés de ce VPC à partir des CIDR et AZ de la map ci-dessous.
module "application_subnets" {
  source = "./modules/subnets"

  vpc_id = module.application_vpc.vpc_id
  subnets = {
    "public-alb-a" = {
      cidr = "10.0.1.0/24"
      az   = "eu-west-3a"
    }

    "public-alb-b" = {
      cidr = "10.0.5.0/24"
      az   = "eu-west-3b"
    }

    "private-web" = {
      cidr = "10.0.2.0/24"
      az   = "eu-west-3a"
    }

    "private-web-b" = {
      cidr = "10.0.7.0/24"
      az   = "eu-west-3b"
    }

    "private-app-b" = {
      cidr = "10.0.8.0/24"
      az   = "eu-west-3b"
    }

    "private-app" = {
      cidr = "10.0.3.0/24"
      az   = "eu-west-3a"
    }

    "private-database-a" = {
      cidr = "10.0.4.0/24"
      az   = "eu-west-3a"
    }

    "private-database-b" = {
      cidr = "10.0.6.0/24"
      az   = "eu-west-3b"
    }

    "application-tgw-a" = {
      cidr = "10.0.10.0/24"
      az   = "eu-west-3a"
    }

    "application-tgw-b" = {
      cidr = "10.0.11.0/24"
      az   = "eu-west-3b"
    }
  }

}


# --- application_igw ---
# Attache l’IGW au VPC ; les routes publiques sont déclarées séparément.
module "application_igw" {
  source = "./modules/internet_gateway"

  vpc_id   = module.application_vpc.vpc_id
  igw_name = "aws-lab-application-igw"
}


# --- application_route_tables ---
# Crée le routage public des deux subnets ALB via l’IGW Application.
module "application_route_tables" {
  source = "./modules/route_tables"

  vpc_id           = module.application_vpc.vpc_id
  igw_id           = module.application_igw.igw_id
  route_table_name = "aws-lab-application-public-rt"

  public_subnet_ids = {
    "public-alb-a" = module.application_subnets.subnet_ids["public-alb-a"]
    "public-alb-b" = module.application_subnets.subnet_ids["public-alb-b"]
  }
}


# --- application_private_routes ---
# Crée une table par subnet privé ; la route TGW est ajoutée après cet appel.
module "application_private_routes" {
  source = "./modules/private_route_tables"

  vpc_id = module.application_vpc.vpc_id

  private_subnet_ids = {
    "application-web"   = module.application_subnets.subnet_ids["private-web"]
    "application-app"   = module.application_subnets.subnet_ids["private-app"]
    "application-web-b" = module.application_subnets.subnet_ids["private-web-b"]
    "application-app-b" = module.application_subnets.subnet_ids["private-app-b"]
    "application-db"    = module.application_subnets.subnet_ids["private-database-a"]
    "application-db-b"  = module.application_subnets.subnet_ids["private-database-b"]
  }
}


# --- aws_route.application_private_to_tgw ---
# Route par défaut des subnets privés Application vers le TGW, puis vers Inspection.
resource "aws_route" "application_private_to_tgw" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = module.application_private_routes.route_table_ids

  route_table_id         = each.value
  destination_cidr_block = "0.0.0.0/0"
  transit_gateway_id     = module.central_tgw.tgw_id

  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [module.application_tgw_attachment]
}
