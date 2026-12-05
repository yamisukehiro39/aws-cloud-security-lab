# ==============================================================================
# FICHIER : modules/subnets/outputs.tf
# MODULE SUBNETS / outputs.tf
#
# Rôle : Sorties transmises au module racine : Crée un subnet pour chaque entrée de la map subnets.
# Liens : Chaque entrée porte un nom, un CIDR et une AZ ; les IDs sont retournés avec les mêmes clés.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: subnets
# Purpose: Creates named subnets across specified Availability Zones.
# File: Outputs.


# --- subnet_ids ---
# Map des IDs indexés par nom de subnet ; utilisée par les EC2, RDS, ALB et attachments.
output "subnet_ids" {
  description = "IDs of the created subnets"
  value = {
    for name, subnet in aws_subnet.this :
    name => subnet.id
  }
}
