# ==============================================================================
# FICHIER : modules/vpc/outputs.tf
# MODULE VPC / outputs.tf
#
# Rôle : Sorties transmises au module racine : Crée un VPC avec résolution DNS et noms DNS activés.
# Liens : Appelé séparément pour Application et Inspection ; le CIDR provient du module racine.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: vpc
# Purpose: Reusable Virtual Private Cloud definition.
# File: Outputs.


# --- vpc_id ---
# ID du VPC créé ; utilisé pour les subnets, SG et attachments.
output "vpc_id" {
  description = "ID of the created VPC"
  value       = aws_vpc.this.id
}


# --- vpc_cidr ---
# CIDR du VPC créé ; utilisé notamment pour les routes de retour.
output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.this.cidr_block
}
