# ==============================================================================
# FICHIER : modules/private_route_tables/variables.tf
# MODULE PRIVATE_ROUTE_TABLES / variables.tf
#
# Rôle : Entrées du module : Crée une table dédiée et une association pour chaque subnet privé fourni.
# Liens : Les routes par défaut vers TGW sont ajoutées à la racine, dans network_application.tf.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Inputs are supplied by the root module; do not hardcode environment secrets.

# Module: private_route_tables
# Purpose: Creates and associates private subnet route tables.
# File: Input variables.


# --- vpc_id ---
# Identifiant du VPC cible, fourni par le module appelant.
variable "vpc_id" {
  type = string
}


# --- private_subnet_ids ---
# Map nom → ID des subnets privés ; crée une table par entrée.
variable "private_subnet_ids" {
  type = map(string)
}
