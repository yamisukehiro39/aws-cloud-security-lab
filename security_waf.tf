# ==============================================================================
# FICHIER : security_waf.tf
#
# Rôle :
# Protège l'ALB de LabShop avec les groupes de règles gérés par AWS.
#
# Comportement selon var.labshop_mode :
# - vulnerable : compte les détections sans bloquer via ces groupes.
# - secure     : applique les actions natives des règles AWS.
#
# Les requêtes qui ne déclenchent aucune règle restent autorisées.
# ==============================================================================

# Web ACL régionale associée à l'ALB.
resource "aws_wafv2_web_acl" "labshop" {
  name  = "aws-lab-labshop-waf"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  # Protection contre les attaques web courantes et les injections SQL.
  dynamic "rule" {
    for_each = {
      LabShopCommonRules = {
        name     = "AWSManagedRulesCommonRuleSet"
        priority = 20
      }

      LabShopSQLiRules = {
        name     = "AWSManagedRulesSQLiRuleSet"
        priority = 30
      }
    }

    content {
      name     = rule.value.name
      priority = rule.value.priority

      override_action {
        # Mode vulnerable : remplace le résultat du groupe par Count.
        dynamic "count" {
          for_each = var.labshop_mode == "vulnerable" ? [1] : []

          content {}
        }

        # Mode secure : conserve les actions natives du groupe AWS,
        # notamment le blocage des requêtes détectées par ses règles.
        dynamic "none" {
          for_each = var.labshop_mode == "vulnerable" ? [] : [1]

          content {}
        }
      }

      statement {
        managed_rule_group_statement {
          name        = rule.value.name
          vendor_name = "AWS"
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = true
        metric_name                = rule.key
        sampled_requests_enabled   = true
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "LabShopWebACL"
    sampled_requests_enabled   = true
  }
}

# Stockage des journaux WAF pendant 7 jours.
resource "aws_cloudwatch_log_group" "labshop_waf" {
  name              = "aws-waf-logs-labshop"
  retention_in_days = 7
}

# Envoi des journaux WAF vers CloudWatch Logs.
resource "aws_wafv2_web_acl_logging_configuration" "labshop" {
  resource_arn = aws_wafv2_web_acl.labshop.arn

  log_destination_configs = [
    aws_cloudwatch_log_group.labshop_waf.arn
  ]
}

# Association du WAF à l'Application Load Balancer.
resource "aws_wafv2_web_acl_association" "labshop" {
  resource_arn = aws_lb.labshop.arn
  web_acl_arn  = aws_wafv2_web_acl.labshop.arn
}