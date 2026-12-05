# ==============================================================================
# FICHIER : modules/route_tables/main.tf
# MODULE ROUTE_TABLES / main.tf
#
# Rôle : Crée une table publique, sa route par défaut vers l’IGW et les associations aux subnets.
# Liens : Utilisé pour les deux subnets publics ALB du VPC Application.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: route_tables
# Purpose: Creates public routing to an Internet Gateway.
# File: Resources.

# Creates the public route table.

# --- aws_route_table.public ---
# Table de routage du VPC ; les blocs aws_route ajoutent les destinations et leurs cibles.
resource "aws_route_table" "public" {
  vpc_id = var.vpc_id

  tags = {
    Name        = var.route_table_name
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}

# Adds a default IPv4 route (0.0.0.0/0) to the Internet Gateway.

# --- aws_route.internet ---
# Route par défaut des subnets publics vers l’IGW.
resource "aws_route" "internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = var.igw_id
}

# Associates each public subnet with the public route table.

# --- aws_route_table_association.public ---
# Lie explicitement le subnet à sa table afin de ne pas utiliser la table principale par défaut.
resource "aws_route_table_association" "public" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = var.public_subnet_ids

  subnet_id      = each.value
  route_table_id = aws_route_table.public.id
}
