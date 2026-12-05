# ==============================================================================
# FICHIER : network_transit_gateway.tf
# INTERCONNEXION DES VPC
#
# Rôle : Crée le TGW, les deux attachments, leurs tables de routage et les routes explicites.
# Liens : L’attachment Inspection active appliance mode pour les flux stateful.
# Prérequis : le compte AWS possède déjà AWSServiceRoleForVPCTransitGateway.
# Les fichiers .tf de ce dossier forment un même module  et leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Transit Gateway, attachments et routes entre VPC.


# --- central_tgw ---
# Crée le TGW partagé par les deux VPC, sans routage automatique.
module "central_tgw" {
  source = "./modules/transit_gateway"
}


# --- application_tgw_attachment ---
# Raccorde le VPC au TGW avec un subnet dédié par AZ. Voir appliance_mode ci-dessous.
module "application_tgw_attachment" {
  source = "./modules/tgw_attachment"

  tgw_id = module.central_tgw.tgw_id
  vpc_id = module.application_vpc.vpc_id

  subnet_ids = [
    module.application_subnets.subnet_ids["application-tgw-a"],
    module.application_subnets.subnet_ids["application-tgw-b"]
  ]

  appliance_mode  = "disable"
  attachment_name = "aws-lab-application-tgw-attachment"
}


# --- inspection_tgw_attachment ---
# Raccorde le VPC au TGW avec un subnet dédié par AZ. Voir appliance_mode ci-dessous.
module "inspection_tgw_attachment" {
  source = "./modules/tgw_attachment"

  tgw_id = module.central_tgw.tgw_id
  vpc_id = module.inspection_vpc.vpc_id

  subnet_ids = [
    module.inspection_subnets.subnet_ids["inspection-tgw-a"],
    module.inspection_subnets.subnet_ids["inspection-tgw-b"]
  ]

  appliance_mode  = "enable"
  attachment_name = "aws-lab-inspection-tgw-attachment"
}


# --- aws_ec2_transit_gateway_route_table.application ---
# Table TGW choisie pour le trafic arrivant depuis l’attachment associé.
resource "aws_ec2_transit_gateway_route_table" "application" {
  transit_gateway_id = module.central_tgw.tgw_id

  tags = {
    Name      = "aws-lab-tgw-rt-application"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}


# --- aws_ec2_transit_gateway_route_table.inspection ---
# Table TGW choisie pour le trafic arrivant depuis l’attachment associé.
resource "aws_ec2_transit_gateway_route_table" "inspection" {
  transit_gateway_id = module.central_tgw.tgw_id

  tags = {
    Name      = "aws-lab-tgw-rt-inspection"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}


# --- aws_ec2_transit_gateway_route_table_association.application ---
# Choisit la table TGW utilisée par le trafic entrant via cet attachment.
resource "aws_ec2_transit_gateway_route_table_association" "application" {
  transit_gateway_attachment_id  = module.application_tgw_attachment.attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.application.id
}


# --- aws_ec2_transit_gateway_route_table_association.inspection ---
# Choisit la table TGW utilisée par le trafic entrant via cet attachment.
resource "aws_ec2_transit_gateway_route_table_association" "inspection" {
  transit_gateway_attachment_id  = module.inspection_tgw_attachment.attachment_id
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.inspection.id
}


# --- aws_ec2_transit_gateway_route.application_to_inspection ---
# Route du TGW : envoie la destination vers l’attachment indiqué.
resource "aws_ec2_transit_gateway_route" "application_to_inspection" {
  destination_cidr_block         = "0.0.0.0/0"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.application.id
  transit_gateway_attachment_id  = module.inspection_tgw_attachment.attachment_id
}


# --- aws_ec2_transit_gateway_route.inspection_to_application ---
# Route du TGW : envoie la destination vers l’attachment indiqué.
resource "aws_ec2_transit_gateway_route" "inspection_to_application" {
  destination_cidr_block         = "10.0.0.0/16"
  transit_gateway_route_table_id = aws_ec2_transit_gateway_route_table.inspection.id
  transit_gateway_attachment_id  = module.application_tgw_attachment.attachment_id
}
