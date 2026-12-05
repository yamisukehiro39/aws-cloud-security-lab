# ==============================================================================
# FICHIER : modules/internet_gateway/main.tf
# MODULE INTERNET_GATEWAY / main.tf
#
# Rôle : Crée et attache une Internet Gateway au VPC fourni.
# Liens : Une IGW seule ne suffit pas : une route, les SG et une adresse publique adaptée sont aussi nécessaires.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: internet_gateway
# Purpose: Provides a VPC-level Internet Gateway attachment.
# File: Resources.

# Attaches an Internet Gateway to the specified VPC.

# --- aws_internet_gateway.this ---
# Passerelle Internet attachée au VPC fourni.
resource "aws_internet_gateway" "this" {
  vpc_id = var.vpc_id

  tags = {
    Name        = var.igw_name
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }

}
