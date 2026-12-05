# ==============================================================================
# FICHIER : outputs.tf
# RÉSULTATS DU DÉPLOIEMENT
#
# Rôle : Expose les IDs utiles, les CIDR, l’identité AWS, les endpoints firewall et le DNS ALB.
# Liens : Consulter avec terraform output. Ces outputs ne créent aucune ressource et ne configurent pas de connectivité.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Informations affichées après le déploiement.


# --- application_vpc_id ---
# ID du VPC Application.
output "application_vpc_id" {
  value = module.application_vpc.vpc_id
}


# --- application_vpc_cidr ---
# CIDR du VPC Application (10.0.0.0/16).
output "application_vpc_cidr" {
  value = module.application_vpc.vpc_cidr
}


# --- inspection_vpc_id ---
# ID du VPC Inspection.
output "inspection_vpc_id" {
  description = "Inspection VPC ID"
  value       = module.inspection_vpc.vpc_id
}


# --- inspection_vpc_cidr ---
# CIDR du VPC Inspection (10.1.0.0/16).
output "inspection_vpc_cidr" {
  description = "Inspection VPC CIDR"
  value       = module.inspection_vpc.vpc_cidr
}


# --- firewall_endpoint_ids ---
# Map AZ → endpoint firewall ; les routes de steering sélectionnent l’endpoint de la même AZ.
output "firewall_endpoint_ids" {
  value = {
    for state in aws_networkfirewall_firewall.inspection.firewall_status[0].sync_states :
    state.availability_zone => state.attachment[0].endpoint_id
  }
}


# --- aws_identity ---
# ARN de l’identité utilisée par le provider, utile pour vérifier le compte ciblé.
output "aws_identity" {
  value = data.aws_caller_identity.current.arn
}


# --- application_ec2_id ---
# ID de l’EC2 Application A ; l’instance B existe mais n’est pas exposée par cet output.
output "application_ec2_id" {
  description = "ID de l'EC2 Application pour ouvrir une session SSM."
  value       = aws_instance.application.id
}


# --- web_ec2_id ---
# ID de l’EC2 Web A ; l’instance B existe mais n’est pas exposée par cet output.
output "web_ec2_id" {
  description = "ID de l'EC2 Web pour ouvrir une session SSM."
  value       = aws_instance.web.id
}


# --- labshop_alb_dns_name ---
# DNS public de l’ALB ; ouvrir http:// suivi de cette valeur depuis l’IP autorisée.
output "labshop_alb_dns_name" {
  description = "Nom DNS de l'ALB LabShop."
  value       = aws_lb.labshop.dns_name
}
