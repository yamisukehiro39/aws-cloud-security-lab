# ==============================================================================
# FICHIER : variables.tf
# PARAMÈTRES UTILISATEUR
#
# Rôle : Centralise l’IP autorisée, le dépôt GitHub, le commit, le mode et le token de déploiement.
# Liens : Renseigner terraform.tfvars à partir de terraform.tfvars.example. Les valeurs de tfvars remplacent les valeurs par défaut.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Paramètres du projet. Les valeurs locales sont lues depuis terraform.tfvars.


# --- aws_profile ---
# Laisser null pour utiliser la chaîne d'identifiants AWS standard (variables, rôle, SSO, etc.).
variable "aws_profile" {
  description = "Nom facultatif du profil AWS CLI utilisé localement."
  type        = string
  default     = null
  nullable    = true
}


# --- allowed_client_cidr ---
# Ton IP publique au format IPv4/CIDR, généralement x.x.x.x/32 ; utilisée par l’entrée du SG ALB.
variable "allowed_client_cidr" {
  description = "Adresse IPv4 publique autorisée à accéder à l'ALB."
  type        = string

  validation {
    condition     = can(cidrhost(var.allowed_client_cidr, 0)) && can(regex("/32$", var.allowed_client_cidr))
    error_message = "allowed_client_cidr doit être une adresse IPv4 unique au format x.x.x.x/32."
  }
}


# --- labshop_repository ---
# URL HTTPS du dépôt public LabShop ; aucun token GitHub dans cette valeur.
variable "labshop_repository" {
  type    = string
  default = "https://github.com/yamisukehiro39/labshop.git"
}


# --- labshop_commit ---
# SHA Git complet de 40 caractères ; changer cette valeur déploie une autre version.
variable "labshop_commit" {
  type    = string
  default = "36f3aaa13f5c508fdcbf2d4c4bd18f63492af793"
}


# --- labshop_redeploy_token ---
# Valeur arbitraire à incrémenter pour rejouer les associations sans changer le commit.
variable "labshop_redeploy_token" {
  type    = string
  default = "1"
}


# --- labshop_mode ---
# secure active les contrôles applicatifs ; vulnerable active les scénarios pédagogiques.
variable "labshop_mode" {
  type    = string
  default = "secure"

  validation {
    condition     = contains(["secure", "vulnerable"], var.labshop_mode)
    error_message = "labshop_mode doit valoir secure ou vulnerable."
  }
}
