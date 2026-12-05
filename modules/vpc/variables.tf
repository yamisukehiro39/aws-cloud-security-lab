# ==============================================================================
# FICHIER : modules/vpc/variables.tf
# MODULE VPC / variables.tf
#
# Rôle : Entrées du module : Crée un VPC avec résolution DNS et noms DNS activés.
# Liens : Appelé séparément pour Application et Inspection ; le CIDR provient du module racine.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Inputs are supplied by the root module; do not hardcode environment secrets.

# Module: vpc
# Purpose: Reusable Virtual Private Cloud definition.
# File: Input variables.


# --- vpc_name ---
# Nom lisible utilisé dans les tags du VPC.
variable "vpc_name" {
  description = "Name of the VPC"
  type        = string
}


# --- vpc_cidr ---
# Plage IPv4 du VPC en notation CIDR ; les subnets doivent rester à l’intérieur.
variable "vpc_cidr" {
  description = "CIDR block of the VPC"
  type        = string
}
