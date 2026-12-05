# ==============================================================================
# FICHIER : modules/internet_gateway/outputs.tf
# MODULE INTERNET_GATEWAY / outputs.tf
#
# Rôle : Sorties transmises au module racine : Crée et attache une Internet Gateway au VPC fourni.
# Liens : Une IGW seule ne suffit pas : une route, les SG et une adresse publique adaptée sont aussi nécessaires.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: internet_gateway
# Purpose: Provides a VPC-level Internet Gateway attachment.
# File: Outputs.


# --- igw_id ---
# ID de l’IGW à utiliser dans gateway_id des routes publiques.
output "igw_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.this.id
}
