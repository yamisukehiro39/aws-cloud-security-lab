# ==============================================================================
# FICHIER : modules/vpc/main.tf
# MODULE VPC / main.tf
#
# Rôle : Crée un VPC avec résolution DNS et noms DNS activés.
# Liens : Appelé séparément pour Application et Inspection ; le CIDR provient du module racine.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: vpc
# Purpose: Reusable Virtual Private Cloud definition.
# File: Resources.

# Creates an AWS VPC with DNS resolution and hostnames enabled.

# --- aws_vpc.this ---
# VPC isolé doté de son CIDR et de ses fonctions DNS.
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = var.vpc_name
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}
