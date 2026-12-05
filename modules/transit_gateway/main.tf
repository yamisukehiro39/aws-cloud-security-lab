# ==============================================================================
# FICHIER : modules/transit_gateway/main.tf
# MODULE TRANSIT_GATEWAY / main.tf
#
# Rôle : Crée le routeur TGW central avec associations et propagations automatiques désactivées.
# Liens : Les attachments, associations et routes explicites sont définis dans network_transit_gateway.tf.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: transit_gateway
# Purpose: Provisions a central AWS Transit Gateway.
# File: Resources.

# Creates the central TGW with automatic association and propagation disabled;
# all attachment associations and routes are explicitly managed in root network_transit_gateway.tf.

# --- aws_ec2_transit_gateway.this ---
# Routeur central entre VPC ; les associations et propagations automatiques sont désactivées.
resource "aws_ec2_transit_gateway" "this" {
  description = "Central Transit Gateway - AWS Security Lab"

  dns_support = "enable"

  # Désactivé : les associations de tables TGW sont déclarées explicitement à la racine.
  default_route_table_association = "disable"
  # Désactivé : les routes TGW sont déclarées explicitement à la racine.
  default_route_table_propagation = "disable"

  tags = {
    Name        = "aws-lab-central-tgw"
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}
