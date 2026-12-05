# ==============================================================================
# FICHIER : modules/transit_gateway/outputs.tf
# MODULE TRANSIT_GATEWAY / outputs.tf
#
# Rôle : Sorties transmises au module racine : Crée le routeur TGW central avec associations et propagations automatiques désactivées.
# Liens : Les attachments, associations et routes explicites sont définis dans network_transit_gateway.tf.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: transit_gateway
# Purpose: Provisions a central AWS Transit Gateway.
# File: Outputs.


# --- tgw_id ---
# ID du TGW central, transmis aux attachments et aux routes.
output "tgw_id" {
  description = "Transit Gateway ID"
  value       = aws_ec2_transit_gateway.this.id
}
