# ==============================================================================
# FICHIER : security_firewall_logging.tf
# JOURNAUX NETWORK FIREWALL
#
# Rôle : Crée les groupes CloudWatch et raccorde les journaux FLOW et ALERT du firewall.
# Liens : Les FLOW décrivent les flux ; les ALERT reflètent les événements émis par le moteur. Ce fichier ne configure pas les logs Nginx/API ni les logs WAF.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# ==============================================================================
# CLOUDWATCH LOG GROUPS — LOGS DU FIREWALL
# FLOW : informations sur les flux observés par le moteur stateful.
# ALERT : événements produits par les règles/actions générant des alertes.
# Conservation limitée à 7 jours pour le lab.
# ==============================================================================


# --- aws_cloudwatch_log_group.firewall ---
# Destination CloudWatch des logs ; retention_in_days fixe leur conservation.
resource "aws_cloudwatch_log_group" "firewall" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = toset(["FLOW", "ALERT"])

  name              = "/aws/network-firewall/inspection/${lower(each.key)}"
  retention_in_days = 7

  tags = {
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}

# ==============================================================================
# ACTIVATION DE LA LIVRAISON DES LOGS
# Associe chaque type de logs à son groupe CloudWatch.
# Cette configuration ne modifie ni les routes ni les règles de filtrage.
# Activer ALERT ne crée pas automatiquement une alerte pour chaque paquet.
# ==============================================================================


# --- aws_networkfirewall_logging_configuration.inspection ---
# Relie les types de journaux du firewall aux destinations CloudWatch.
resource "aws_networkfirewall_logging_configuration" "inspection" {
  firewall_arn = aws_networkfirewall_firewall.inspection.arn

  logging_configuration {
    dynamic "log_destination_config" {
      # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
      for_each = aws_cloudwatch_log_group.firewall

      content {
        log_destination = {
          logGroup = log_destination_config.value.name
        }

        log_destination_type = "CloudWatchLogs"
        log_type             = log_destination_config.key
      }
    }
  }
}
