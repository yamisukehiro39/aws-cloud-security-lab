# ==============================================================================
# FICHIER : modules/labshop_deploy/variables.tf
# MODULE LABSHOP_DEPLOY / variables.tf
#
# Rôle : Entrées du module : Déploie le commit GitHub via SSM sur les instances fournies et prépare l’accès aux secrets.
# Liens : Application d’abord (API et DB), Web ensuite (frontend et proxy). Les mots de passe ne sont pas passés dans les paramètres Terraform.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# --- repository_url ---
# URL HTTPS d’un dépôt GitHub public ; validée avant interpolation dans le bootstrap.
variable "repository_url" {
  type        = string
  description = "Public GitHub repository without credentials"
  validation {
    condition     = can(regex("^https://github[.]com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+[.]git$", var.repository_url))
    error_message = "Use https://github.com/OWNER/REPO.git without a token."
  }
}

# --- commit ---
# SHA Git immuable de 40 caractères, validé avant exécution du bootstrap.
variable "commit" {
  type        = string
  description = "Immutable full Git SHA; change it to deploy a new release"
  validation {
    condition     = can(regex("^[a-f0-9]{40}$", var.commit))
    error_message = "Provide a full 40-character lowercase Git commit SHA."
  }
}

# --- application_instances ---
# Map zone → {id, private_ip} ; cible SSM des APIs et liste des upstreams Nginx.
variable "application_instances" {
  type = map(object({ id = string, private_ip = string }))
  validation {
    condition     = length(var.application_instances) > 0
    error_message = "At least one application instance is required."
  }
}

# --- web_instance_ids ---
# Map zone → ID EC2 ; une association SSM Web par entrée.
variable "web_instance_ids" {
  type = map(string)
  validation {
    condition     = length(var.web_instance_ids) > 0
    error_message = "At least one web instance is required."
  }
}

# --- application_role_name ---
# Nom du rôle IAM Application auquel ajouter les droits sur les secrets requis.
variable "application_role_name" { type = string }

# --- db_host ---
# Adresse DNS RDS, sans port ; utilisée pour la connexion PostgreSQL et la vérification TLS.
variable "db_host" { type = string }

# --- db_name ---
# Nom de la base PostgreSQL à initialiser, awslab dans le module racine.
variable "db_name" { type = string }

# --- master_secret_arn ---
# ARN du secret administrateur géré par RDS ; ce paramètre est une référence, pas le mot de passe.
variable "master_secret_arn" { type = string }

# --- region ---
# Région passée au bootstrap pour les appels Secrets Manager.
variable "region" {
  type    = string
  default = "eu-west-3"
}

# --- mode ---
# Mode secure ou vulnerable envoyé aux deux couches pour garder le même comportement.
variable "mode" {
  type    = string
  default = "secure"
  validation {
    condition     = contains(["secure", "vulnerable"], var.mode)
    error_message = "Mode must be secure or vulnerable."
  }
}

# --- cookie_secure ---
# true réserve le cookie à HTTPS ; le module racine passe false pour son ALB HTTP de labo.
variable "cookie_secure" {
  type        = bool
  default     = true
  description = "Set false only for existing HTTP-only lab ALB"
}

# --- redeploy_token ---
# Changer ce marqueur modifie la commande SSM et déclenche son exécution à l’apply.
variable "redeploy_token" {
  type        = string
  default     = "1"
  description = "Increment to rerun same commit (e.g. secret refresh); never place secrets here"
}
