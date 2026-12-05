# ==============================================================================
# FICHIER : modules/labshop_deploy/main.tf
# MODULE LABSHOP_DEPLOY / main.tf
#
# Rôle : Déploie le commit GitHub via SSM sur les instances fournies et prépare l’accès aux secrets.
# Liens : Application d’abord (API et DB), Web ensuite (frontend et proxy). Les mots de passe ne sont pas passés dans les paramètres Terraform.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

terraform {
  required_version = ">= 1.5"
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.0, < 7.0" }
  }
}

# --- aws_secretsmanager_secret.runtime ---
# Conteneur du secret runtime ; le script SSM renseigne sa valeur, pas Terraform.
resource "aws_secretsmanager_secret" "runtime" {
  name_prefix = "labshop-runtime-"
  description = "Dedicated PostgreSQL labshop_app credentials, provisioned by SSM"
  # Délai de récupération du secret après demande de suppression (7 jours).
  recovery_window_in_days = 7
}

# --- aws_iam_role_policy.bootstrap ---
# Droits limités aux ARN des secrets master RDS et runtime de ce déploiement.
resource "aws_iam_role_policy" "bootstrap" {
  name_prefix = "labshop-bootstrap-"
  role        = var.application_role_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = ["secretsmanager:GetSecretValue"], Resource = var.master_secret_arn },
      { Effect = "Allow", Action = ["secretsmanager:GetSecretValue", "secretsmanager:PutSecretValue"], Resource = aws_secretsmanager_secret.runtime.arn }
    ]
  })
}

# --- aws_ssm_association.application ---
# Déclaration State Manager exécutée sur les IDs EC2 cibles après leur enregistrement SSM. Installe les API et initialise la DB.
resource "aws_ssm_association" "application" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each         = var.application_instances
  name             = "AWS-RunShellScript"
  association_name = each.key == "a" ? "aws-lab-install-labshop" : "aws-lab-install-labshop-${each.key}"
  # Terraform attend au maximum 1800 secondes le succès de l’association.
  wait_for_success_timeout_seconds = 1800
  targets {
    key    = "InstanceIds"
    values = [each.value.id]
  }
  parameters = {
    # Délai maximal du script SSM en secondes ; distinct de l’attente côté Terraform.
    executionTimeout = "1500"
    # Rend le template Bash avec les paramètres puis normalise les fins de ligne Windows en LF.
    commands = replace(templatefile("${path.module}/bootstrap.sh.tftpl", {
      repository_url = var.repository_url
      commit         = var.commit
      role           = "app"
      config_b64 = base64encode(jsonencode({
        region             = var.region
        db_host            = var.db_host
        db_name            = var.db_name
        master_secret_arn  = var.master_secret_arn
        runtime_secret_arn = aws_secretsmanager_secret.runtime.arn
        mode               = var.mode
        cookie_secure      = var.cookie_secure
        redeploy_token     = var.redeploy_token
      }))
    }), "\r\n", "\n")
  }
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [aws_iam_role_policy.bootstrap]
}

# --- aws_ssm_association.web ---
# Déclaration State Manager exécutée sur les IDs EC2 cibles après leur enregistrement SSM. Installe Nginx après le succès des associations Application.
resource "aws_ssm_association" "web" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each         = var.web_instance_ids
  name             = "AWS-RunShellScript"
  association_name = each.key == "a" ? "aws-lab-install-nginx" : "aws-lab-install-nginx-${each.key}"
  # Terraform attend au maximum 1800 secondes le succès de l’association.
  wait_for_success_timeout_seconds = 1800
  targets {
    key    = "InstanceIds"
    values = [each.value]
  }
  parameters = {
    # Délai maximal du script SSM en secondes ; distinct de l’attente côté Terraform.
    executionTimeout = "1500"
    # Rend le template Bash avec les paramètres puis normalise les fins de ligne Windows en LF.
    commands = replace(templatefile("${path.module}/bootstrap.sh.tftpl", {
      repository_url = var.repository_url
      commit         = var.commit
      role           = "web"
      config_b64 = base64encode(jsonencode({
        # Liste des IP privées de toutes les APIs ; Nginx pourra joindre les instances A et B.
        upstreams      = [for node in var.application_instances : node.private_ip]
        mode           = var.mode
        redeploy_token = var.redeploy_token
      }))
    }), "\r\n", "\n")
  }
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [aws_ssm_association.application]
}

# --- runtime_secret_arn ---
# Référence du secret applicatif ; n’expose pas sa valeur.
output "runtime_secret_arn" { value = aws_secretsmanager_secret.runtime.arn }

# --- application_associations ---
# Map zone → ID de l’association SSM Application, pour le suivi State Manager.
output "application_associations" { value = { for k, a in aws_ssm_association.application : k => a.association_id } }

# --- web_associations ---
# Map zone → ID de l’association SSM Web, pour le suivi State Manager.
output "web_associations" { value = { for k, a in aws_ssm_association.web : k => a.association_id } }
