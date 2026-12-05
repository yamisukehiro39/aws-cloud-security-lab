# ==============================================================================
# FICHIER : modules/route_tables/outputs.tf
# MODULE ROUTE_TABLES / outputs.tf
#
# Rôle : Sorties transmises au module racine : Crée une table publique, sa route par défaut vers l’IGW et les associations aux subnets.
# Liens : Utilisé pour les deux subnets publics ALB du VPC Application.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: route_tables
# Purpose: Creates public routing to an Internet Gateway.
# File: Outputs.


# --- public_route_table_id ---
# ID de la table commune des subnets publics.
output "public_route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public.id
}


# --- public_association_ids ---
# Map des associations entre subnets publics et table publique.
output "public_association_ids" {
  description = "Public subnet route table associations"

  value = {
    for name, association in aws_route_table_association.public :
    name => association.id
  }
}
