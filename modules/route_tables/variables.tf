# ==============================================================================
# FICHIER : modules/route_tables/variables.tf
# MODULE ROUTE_TABLES / variables.tf
#
# Rôle : Entrées du module : Crée une table publique, sa route par défaut vers l’IGW et les associations aux subnets.
# Liens : Utilisé pour les deux subnets publics ALB du VPC Application.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Inputs are supplied by the root module; do not hardcode environment secrets.

# Module: route_tables
# Purpose: Creates public routing to an Internet Gateway.
# File: Input variables.


# --- route_table_name ---
# Nom de la table de routage publique.
variable "route_table_name" {
  description = "Name of the public route table"
  type        = string
}


# --- vpc_id ---
# Identifiant du VPC cible, fourni par le module appelant.
variable "vpc_id" {
  description = "VPC ID for the public route table"
  type        = string
}


# --- igw_id ---
# ID de l’Internet Gateway utilisée comme cible de la route par défaut.
variable "igw_id" {
  description = "ID of the Internet Gateway"
  type        = string
}


# --- public_subnet_ids ---
# Map nom → ID des subnets publics à associer à la table commune.
variable "public_subnet_ids" {
  description = "Map of public subnet IDs"
  type        = map(string)
}
