# ==============================================================================
# FICHIER : modules/subnets/main.tf
# MODULE SUBNETS / main.tf
#
# Rôle : Crée un subnet pour chaque entrée de la map subnets.
# Liens : Chaque entrée porte un nom, un CIDR et une AZ ; les IDs sont retournés avec les mêmes clés.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: subnets
# Purpose: Creates named subnets across specified Availability Zones.
# File: Resources.

# Creates one subnet per item in var.subnets. Public IP auto-assignment is disabled.

# --- aws_subnet.this ---
# Subnet créé dans l’AZ indiquée ; ne reçoit pas automatiquement d’IP publique pour ses EC2.
resource "aws_subnet" "this" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = var.subnets

  vpc_id            = var.vpc_id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  # false désactive l’attribution automatique d’IP publique aux instances de ce subnet.
  map_public_ip_on_launch = false

  tags = {
    Name        = each.key
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }


}
