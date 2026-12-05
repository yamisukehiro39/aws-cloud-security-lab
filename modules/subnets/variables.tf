# ==============================================================================
# FICHIER : modules/subnets/variables.tf
# MODULE SUBNETS / variables.tf
#
# Rôle : Entrées du module : Crée un subnet pour chaque entrée de la map subnets.
# Liens : Chaque entrée porte un nom, un CIDR et une AZ ; les IDs sont retournés avec les mêmes clés.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Inputs are supplied by the root module; do not hardcode environment secrets.

# Module: subnets
# Purpose: Creates named subnets across specified Availability Zones.
# File: Input variables.


# --- vpc_id ---
# Identifiant du VPC cible, fourni par le module appelant.
variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}


# --- subnets ---
# Map nom → {cidr, az} ; chaque clé devient une instance du bloc for_each.
variable "subnets" {
  description = "Subnet configuration"
  type = map(object({
    cidr = string
    az   = string
  }))
}
