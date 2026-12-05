# ==============================================================================
# FICHIER : compute_web.tf
# COUCHE WEB — A ET B
#
# Rôle : Crée les deux EC2 privées hébergeant Nginx et le frontend.
# Liens : L’ALB les contacte sur TCP/80. Nginx relaie /api/ vers les API sur TCP/8000 ; le bootstrap SSM configure les backends.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# EC2 Web en zones A et B.


# --- aws_instance.web ---
# Instance EC2 privée ; le subnet fixe son AZ et le profil IAM donne son identité AWS. Zone A.
resource "aws_instance" "web" {
  # Réutilise la même AMI Amazon Linux 2023 que l'EC2 Application.
  ami           = data.aws_ami.test_al2023.id
  instance_type = "t3.micro"

  subnet_id = module.application_subnets.subnet_ids["private-web"]
  # false : administration via SSM et sortie via le chemin privé d’inspection.
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.web.id]

  # Donne à l'agent SSM les permissions nécessaires pour joindre Systems Manager.
  # Profil IAM utilisé par l’agent SSM et les opérations AWS autorisées sur cette EC2.
  iam_instance_profile = aws_iam_instance_profile.test_ec2.name

  # Exige un jeton IMDSv2 pour accéder aux métadonnées de l'instance.
  metadata_options {
    http_endpoint = "enabled"
    # IMDSv2 obligatoire : les appels aux métadonnées nécessitent un jeton.
    http_tokens = "required"
  }

  # Chiffre le disque système et le supprime à la terminaison de l'instance.
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
    # Le volume racine est supprimé quand cette EC2 est terminée.
    delete_on_termination = true
  }

  # Démarre l'agent SSM et l'active pour les prochains démarrages.
  user_data = <<-EOF
    #!/bin/bash
    systemctl enable --now amazon-ssm-agent
  EOF

  # Crée les permissions SSM, la sortie HTTPS du SG Web et les routes
  # d'inspection avant de lancer l'instance.
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [
    aws_iam_role_policy_attachment.test_ec2_ssm,
    aws_vpc_security_group_egress_rule.private_tiers_https["web"],
    aws_route.application_private_to_tgw,
    aws_route.inspection_tgw_to_firewall,
    aws_route.inspection_firewall_to_nat,
    aws_route.inspection_firewall_to_tgw,
    aws_route.inspection_nat_to_internet,
    aws_route.inspection_nat_to_firewall,
  ]

  tags = {
    Name      = "aws-lab-web"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}


# --- aws_instance.web_b ---
# Instance EC2 privée ; le subnet fixe son AZ et le profil IAM donne son identité AWS. Zone B.
resource "aws_instance" "web_b" {
  # Réutilise la même AMI Amazon Linux 2023 que l'EC2 Application.
  ami           = data.aws_ami.test_al2023.id
  instance_type = "t3.micro"

  subnet_id = module.application_subnets.subnet_ids["private-web-b"]
  # false : administration via SSM et sortie via le chemin privé d’inspection.
  associate_public_ip_address = false
  vpc_security_group_ids      = [aws_security_group.web.id]

  # Donne à l'agent SSM les permissions nécessaires pour joindre Systems Manager.
  # Profil IAM utilisé par l’agent SSM et les opérations AWS autorisées sur cette EC2.
  iam_instance_profile = aws_iam_instance_profile.test_ec2.name

  # Exige un jeton IMDSv2 pour accéder aux métadonnées de l'instance.
  metadata_options {
    http_endpoint = "enabled"
    # IMDSv2 obligatoire : les appels aux métadonnées nécessitent un jeton.
    http_tokens = "required"
  }

  # Chiffre le disque système et le supprime à la terminaison de l'instance.
  root_block_device {
    volume_size = 8
    volume_type = "gp3"
    encrypted   = true
    # Le volume racine est supprimé quand cette EC2 est terminée.
    delete_on_termination = true
  }

  # Démarre l'agent SSM et l'active pour les prochains démarrages.
  user_data = "#!/bin/bash\nsystemctl enable --now amazon-ssm-agent\n"

  # Crée les permissions SSM, la sortie HTTPS du SG Web et les routes
  # d'inspection avant de lancer l'instance.
  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [
    aws_iam_role_policy_attachment.test_ec2_ssm,
    aws_vpc_security_group_egress_rule.private_tiers_https["web"],
    aws_route.application_private_to_tgw,
    aws_route.inspection_tgw_to_firewall,
    aws_route.inspection_firewall_to_nat,
    aws_route.inspection_firewall_to_tgw,
    aws_route.inspection_nat_to_internet,
    aws_route.inspection_nat_to_firewall,
  ]

  tags = {
    Name      = "aws-lab-web"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
    TierZone  = "eu-west-3b"
  }
}
