# ==============================================================================
# VPC FLOW LOGS — VPC APPLICATION
#
# Objectif
#   Enregistrer les flux réseau ACCEPT et REJECT des interfaces du VPC
#   Application pour vérifier les communications entre les couches du lab.
#
# Destination
#   CloudWatch Logs : /aws/vpc/flow-logs/application
#   Rétention      : 7 jours
#
# Tests prévus
#   Application -> RDS, TCP 5432 : ACCEPT attendu
#   Web         -> RDS, TCP 5432 : REJECT attendu
# ==============================================================================


# ------------------------------------------------------------------------------
# CLOUDWATCH — STOCKAGE DES JOURNAUX
# ------------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "application_vpc_flow_logs" {
  name              = "/aws/vpc/flow-logs/application"
  retention_in_days = 7

  tags = {
    Name      = "aws-lab-application-vpc-flow-logs"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}


# ------------------------------------------------------------------------------
# IAM — RÔLE UTILISÉ PAR LE SERVICE VPC FLOW LOGS
#
# Le préfixe cloud-security-lab- correspond au périmètre IAM que tu avais
# autorisé pour la création des rôles et iam:PassRole.
# ------------------------------------------------------------------------------

resource "aws_iam_role" "application_vpc_flow_logs" {
  name = "cloud-security-lab-application-vpc-flow-logs"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "vpc-flow-logs.amazonaws.com"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "aws:SourceAccount" = data.aws_caller_identity.current.account_id
          }
          ArnLike = {
            "aws:SourceArn" = "arn:aws:ec2:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:vpc-flow-log/*"
          }
        }
      }
    ]
  })

  tags = {
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}


# ------------------------------------------------------------------------------
# IAM — AUTORISATIONS DE PUBLICATION
#
# Terraform crée le groupe de logs.
# Le service crée les streams et y écrit les événements.
# ------------------------------------------------------------------------------

resource "aws_iam_role_policy" "application_vpc_flow_logs" {
  name = "cloud-security-lab-publish-application-flow-logs"
  role = aws_iam_role.application_vpc_flow_logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "WriteFlowLogStreams"
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "${aws_cloudwatch_log_group.application_vpc_flow_logs.arn}:*"
      },
      {
        Sid      = "DescribeLogGroups"
        Effect   = "Allow"
        Action   = "logs:DescribeLogGroups"
        Resource = "*"
      }
    ]
  })
}


# ------------------------------------------------------------------------------
# VPC FLOW LOG — COLLECTE SUR LE VPC APPLICATION
#
# ALL collecte les flux acceptés et rejetés.
# L'intervalle maximal d'agrégation est de 60 secondes.
# Le format AWS par défaut contient notamment les adresses IP,
# les ports, le protocole et les champs action et log-status.
# ------------------------------------------------------------------------------

resource "aws_flow_log" "application" {
  vpc_id = module.application_vpc.vpc_id

  traffic_type             = "ALL"
  log_destination_type     = "cloud-watch-logs"
  log_destination          = aws_cloudwatch_log_group.application_vpc_flow_logs.arn
  iam_role_arn             = aws_iam_role.application_vpc_flow_logs.arn
  max_aggregation_interval = 60

  # Attend que les permissions de publication soient attachées au rôle.
  depends_on = [
    aws_iam_role_policy.application_vpc_flow_logs
  ]

  tags = {
    Name      = "aws-lab-application-vpc-flow-logs"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}
