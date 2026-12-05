# ==============================================================================
# FICHIER : modules/tgw_attachment/main.tf
# MODULE TGW_ATTACHMENT / main.tf
#
# Rôle : Raccorde un VPC au TGW via les subnets dédiés dans les AZ choisies.
# Liens : L’appelant choisit appliance_mode ; aucune route TGW implicite n’est activée par ce module.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: tgw_attachment
# Purpose: Connects a VPC to a Transit Gateway with configurable appliance mode.
# File: Resources.

# Attaches VPC subnets to the TGW. The appliance-mode setting is passed by the caller.
# Automatic TGW route-table association and propagation are disabled.

# --- aws_ec2_transit_gateway_vpc_attachment.this ---
# Points d’attachement du VPC au TGW ; les routes sont gérées séparément.
resource "aws_ec2_transit_gateway_vpc_attachment" "this" {
  transit_gateway_id = var.tgw_id
  vpc_id             = var.vpc_id
  subnet_ids         = var.subnet_ids

  # Valeur transmise par l’appelant ; activée pour l’attachment Inspection.
  appliance_mode_support = var.appliance_mode

  transit_gateway_default_route_table_association = false
  transit_gateway_default_route_table_propagation = false

  tags = {
    Name        = var.attachment_name
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}
