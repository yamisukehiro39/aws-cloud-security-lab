# ==============================================================================
# FICHIER : provider.tf
# CONTEXTE TERRAFORM ET AWS
#
# Rôle : Déclare le provider AWS en eu-west-3 avec un profil local facultatif.
# Liens : Les credentials restent dans ta configuration AWS locale. Le lock file conserve la sélection du provider ; ce fichier ne contient aucune clé AWS.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# AWS provider and execution context.
# A named AWS CLI profile is optional; otherwise the standard credential chain is used.
# Never commit access keys or credentials to this repository.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    # Prépare automatiquement le ZIP de la fonction Lambda.
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.0"
    }
  }
}

provider "aws" {
  region  = "eu-west-3"
  profile = var.aws_profile
}

# Identité AWS utilisée par Terraform.
data "aws_caller_identity" "current" {}

# Région réellement sélectionnée par le provider, utilisée dans les politiques IAM.
data "aws_region" "current" {}
