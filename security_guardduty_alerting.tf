# ==============================================================================
# ALERTES GUARDDUTY
# GuardDuty -> EventBridge -> Lambda -> SNS
# La fonction écrit également ses journaux dans CloudWatch Logs.
# ==============================================================================

# Adresse qui recevra les notifications après confirmation SNS.
variable "security_alert_email" {
  description = "Adresse e-mail destinataire des alertes de sécurité."
  type        = string

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.security_alert_email))
    error_message = "security_alert_email doit contenir une adresse e-mail valide."
  }
}

# ------------------------------------------------------------------------------
# SNS : diffusion des notifications.
# ------------------------------------------------------------------------------

resource "aws_sns_topic" "guardduty_alerts" {
  name = "aws-lab-guardduty-alerts"
}

resource "aws_sns_topic_subscription" "guardduty_email" {
  topic_arn = aws_sns_topic.guardduty_alerts.arn
  protocol  = "email"
  endpoint  = var.security_alert_email
}

# ------------------------------------------------------------------------------
# CloudWatch : journaux de la fonction Lambda.
# ------------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "guardduty_lambda" {
  name              = "/aws/lambda/aws-lab-guardduty-alert"
  retention_in_days = 7
}

# ------------------------------------------------------------------------------
# IAM : rôle exécuté par Lambda.
# Le préfixe correspond aux permissions IAM de ton utilisateur Terraform.
# ------------------------------------------------------------------------------

resource "aws_iam_role" "guardduty_lambda" {
  name = "cloud-security-lab-guardduty-lambda"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Autorise uniquement les logs de cette fonction et ce topic SNS.
resource "aws_iam_role_policy" "guardduty_lambda" {
  name = "guardduty-logs-and-notifications"
  role = aws_iam_role.guardduty_lambda.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteFunctionLogs"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.guardduty_lambda.arn}:*"
      },
      {
        Sid      = "PublishGuardDutyNotifications"
        Effect   = "Allow"
        Action   = "sns:Publish"
        Resource = aws_sns_topic.guardduty_alerts.arn
      }
    ]
  })
}

# ------------------------------------------------------------------------------
# Lambda : archive ZIP et fonction de traitement.
# ------------------------------------------------------------------------------

data "archive_file" "guardduty_lambda" {
  type        = "zip"
  source_file = "${path.module}/lambda/guardduty_alert.py"
  output_path = "${path.module}/lambda/guardduty_alert.zip"
}

resource "aws_lambda_function" "guardduty_alert" {
  function_name = "aws-lab-guardduty-alert"
  description   = "Journalise les findings GuardDuty et notifie par SNS."

  role    = aws_iam_role.guardduty_lambda.arn
  runtime = "python3.13"
  handler = "guardduty_alert.lambda_handler"

  filename         = data.archive_file.guardduty_lambda.output_path
  source_code_hash = data.archive_file.guardduty_lambda.output_base64sha256

  timeout     = 30
  memory_size = 128

  environment {
    variables = {
      SNS_TOPIC_ARN = aws_sns_topic.guardduty_alerts.arn
    }
  }

  depends_on = [
    aws_iam_role_policy.guardduty_lambda,
    aws_cloudwatch_log_group.guardduty_lambda
  ]
}

# ------------------------------------------------------------------------------
# EventBridge : sélection des findings et invocation de Lambda.
# Aucun seuil de sévérité pour les démonstrations du lab.
# ------------------------------------------------------------------------------

resource "aws_cloudwatch_event_rule" "guardduty_findings" {
  name        = "aws-lab-guardduty-findings"
  description = "Transmet les findings GuardDuty à la fonction d'alerte."

  event_pattern = jsonencode({
    source        = ["aws.guardduty"]
    "detail-type" = ["GuardDuty Finding"]
  })
}

# Autorise cette règle EventBridge à invoquer cette fonction.
resource "aws_lambda_permission" "guardduty_eventbridge" {
  statement_id  = "AllowGuardDutyEventBridge"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.guardduty_alert.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.guardduty_findings.arn
}

resource "aws_cloudwatch_event_target" "guardduty_lambda" {
  rule      = aws_cloudwatch_event_rule.guardduty_findings.name
  target_id = "GuardDutyAlertLambda"
  arn       = aws_lambda_function.guardduty_alert.arn

  depends_on = [
    aws_lambda_permission.guardduty_eventbridge
  ]
}

# ------------------------------------------------------------------------------
# Outputs utiles pour la validation.
# ------------------------------------------------------------------------------

output "guardduty_alert_topic_arn" {
  value = aws_sns_topic.guardduty_alerts.arn
}

output "guardduty_alert_lambda_name" {
  value = aws_lambda_function.guardduty_alert.function_name
}

output "guardduty_alert_log_group" {
  value = aws_cloudwatch_log_group.guardduty_lambda.name
}
