# ==============================================================================
# FICHIER : modules/internet_gateway/variables.tf
# MODULE INTERNET_GATEWAY / variables.tf
#
# Rôle : Entrées du module : Crée et attache une Internet Gateway au VPC fourni.
# Liens : Une IGW seule ne suffit pas : une route, les SG et une adresse publique adaptée sont aussi nécessaires.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Inputs are supplied by the root module; do not hardcode environment secrets.

# Module: internet_gateway
# Purpose: Provides a VPC-level Internet Gateway attachment.
# File: Input variables.


# --- vpc_id ---
# Identifiant du VPC cible, fourni par le module appelant.
variable "vpc_id" {
  description = "VPC ID for the Internet Gateway"
  type        = string
}


# --- igw_name ---
# Nom lisible de l’Internet Gateway dans les tags.
variable "igw_name" {
  description = "Name of the Internet Gateway"
  type        = string
}
