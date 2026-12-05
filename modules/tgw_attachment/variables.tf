# ==============================================================================
# FICHIER : modules/tgw_attachment/variables.tf
# MODULE TGW_ATTACHMENT / variables.tf
#
# Rôle : Entrées du module : Raccorde un VPC au TGW via les subnets dédiés dans les AZ choisies.
# Liens : L’appelant choisit appliance_mode ; aucune route TGW implicite n’est activée par ce module.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Inputs are supplied by the root module; do not hardcode environment secrets.

# Module: tgw_attachment
# Purpose: Connects a VPC to a Transit Gateway with configurable appliance mode.
# File: Input variables.


# --- tgw_id ---
# ID du Transit Gateway auquel raccorder le VPC.
variable "tgw_id" {
  type = string
}


# --- vpc_id ---
# Identifiant du VPC cible, fourni par le module appelant.
variable "vpc_id" {
  type = string
}


# --- subnet_ids ---
# Liste des subnets d’attachment, un subnet par AZ retenue.
variable "subnet_ids" {
  type = list(string)
}


# --- appliance_mode ---
# enable sur Inspection pour conserver l’affinité AZ des flux traversant une appliance stateful.
variable "appliance_mode" {
  type    = string
  default = "disable"
}


# --- attachment_name ---
# Nom du rattachement VPC ↔ TGW dans les tags.
variable "attachment_name" {
  type = string
}
