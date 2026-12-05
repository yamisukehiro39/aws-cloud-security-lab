# ==============================================================================
# FICHIER : compute_application.tf
# COUCHE APPLICATION — A ET B
#
# Rôle : Crée les deux EC2 privées hébergeant les API Python sur TCP/8000.
# Liens : Entrées depuis le SG Web ; connexion à RDS sur TCP/5432. Installation effectuée par application_deployment.tf via SSM.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# EC2 Application en zones A et B. Les suffixes des adresses existantes sont conservés.


# --- aws_instance.application ---
# Instance EC2 privée ; le subnet fixe son AZ et le profil IAM donne son identité AWS. Zone A.
resource "aws_instance" "application" {
  ami           = data.aws_ami.test_al2023.id
  instance_type = "t3.micro"

  subnet_id = module.application_subnets.subnet_ids["private-app"]
  # false : administration via SSM et sortie via le chemin privé d’inspection.
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.application.id]
  # Profil IAM utilisé par l’agent SSM et les opérations AWS autorisées sur cette EC2.
  iam_instance_profile = aws_iam_instance_profile.labshop_application.name

  metadata_options {
    http_endpoint = "enabled"
    # IMDSv2 obligatoire : les appels aux métadonnées nécessitent un jeton.
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
    # Le volume racine est supprimé quand cette EC2 est terminée.
    delete_on_termination = true
  }

  user_data = <<-EOF
    #!/bin/bash
    systemctl enable --now amazon-ssm-agent
  EOF

  # Prépare les permissions et le chemin réseau avant le démarrage de l'EC2.
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [
    aws_iam_role_policy_attachment.labshop_ssm,
    aws_vpc_security_group_egress_rule.private_tiers_https["application"],
    aws_route.application_private_to_tgw,
    aws_route.inspection_tgw_to_firewall,
    aws_route.inspection_firewall_to_nat,
    aws_route.inspection_firewall_to_tgw,
    aws_route.inspection_nat_to_internet,
    aws_route.inspection_nat_to_firewall,
  ]

  tags = {
    Name      = "aws-lab-application"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}


# --- aws_instance.application_b ---
# Instance EC2 privée ; le subnet fixe son AZ et le profil IAM donne son identité AWS. Zone B.
resource "aws_instance" "application_b" {
  ami           = data.aws_ami.test_al2023.id
  instance_type = "t3.micro"

  subnet_id = module.application_subnets.subnet_ids["private-app-b"]
  # false : administration via SSM et sortie via le chemin privé d’inspection.
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.application.id]
  # Profil IAM utilisé par l’agent SSM et les opérations AWS autorisées sur cette EC2.
  iam_instance_profile = aws_iam_instance_profile.labshop_application.name

  metadata_options {
    http_endpoint = "enabled"
    # IMDSv2 obligatoire : les appels aux métadonnées nécessitent un jeton.
    http_tokens = "required"
  }

  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
    # Le volume racine est supprimé quand cette EC2 est terminée.
    delete_on_termination = true
  }

  user_data = "#!/bin/bash\nsystemctl enable --now amazon-ssm-agent\n"

  # Prépare les permissions et le chemin réseau avant le démarrage de l'EC2.
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [
    aws_iam_role_policy_attachment.labshop_ssm,
    aws_vpc_security_group_egress_rule.private_tiers_https["application"],
    aws_route.application_private_to_tgw,
    aws_route.inspection_tgw_to_firewall,
    aws_route.inspection_firewall_to_nat,
    aws_route.inspection_firewall_to_tgw,
    aws_route.inspection_nat_to_internet,
    aws_route.inspection_nat_to_firewall,
  ]

  tags = {
    Name      = "aws-lab-application"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
    TierZone  = "eu-west-3b"
  }
}
