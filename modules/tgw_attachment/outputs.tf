# ==============================================================================
# FICHIER : modules/tgw_attachment/outputs.tf
# MODULE TGW_ATTACHMENT / outputs.tf
#
# Rôle : Sorties transmises au module racine : Raccorde un VPC au TGW via les subnets dédiés dans les AZ choisies.
# Liens : L’appelant choisit appliance_mode ; aucune route TGW implicite n’est activée par ce module.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: tgw_attachment
# Purpose: Connects a VPC to a Transit Gateway with configurable appliance mode.
# File: Outputs.


# --- attachment_id ---
# ID du rattachement, utilisé par les associations et routes TGW.
output "attachment_id" {
  value = aws_ec2_transit_gateway_vpc_attachment.this.id
}
