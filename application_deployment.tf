# ==============================================================================
# FICHIER : application_deployment.tf
# DÉPLOIEMENT GITHUB PAR SSM
#
# Rôle : Relie les EC2 Application A/B, Web A/B et RDS au module labshop_deploy.
# Liens : Version destinée à une recréation après destroy : aucune migration d’adresse d’état. Le code est récupéré au SHA configuré ; augmenter le token permet de rejouer la même version.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Déploiement neuf de LabShop depuis GitHub avec quatre associations SSM.


# --- labshop_deploy ---
# Appel du module qui crée les associations SSM et prépare les permissions de bootstrap.
module "labshop_deploy" {
  source         = "./modules/labshop_deploy"
  repository_url = var.labshop_repository
  commit         = var.labshop_commit
  mode           = var.labshop_mode
  # Le listener de load_balancer.tf utilise HTTP.
  cookie_secure         = false
  redeploy_token        = var.labshop_redeploy_token
  application_role_name = aws_iam_role.labshop_application.name
  application_instances = {
    a = { id = aws_instance.application.id, private_ip = aws_instance.application.private_ip }
    b = { id = aws_instance.application_b.id, private_ip = aws_instance.application_b.private_ip }
  }
  web_instance_ids = {
    a = aws_instance.web.id
    b = aws_instance.web_b.id
  }
  db_host           = aws_db_instance.database.address
  db_name           = aws_db_instance.database.db_name
  master_secret_arn = aws_db_instance.database.master_user_secret[0].secret_arn
  region            = "eu-west-3"
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [aws_iam_role_policy_attachment.labshop_ssm]
}
