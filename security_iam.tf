# ==============================================================================
# FICHIER : security_iam.tf
# IDENTITÉS ET PERMISSIONS EC2
#
# Rôle : Sépare le rôle Web (SSM) du rôle Application (SSM et bootstrap DB).
# Liens : Le module labshop_deploy ajoute au rôle Application les droits Secrets Manager ciblés. Un instance profile est le conteneur qui attache un rôle à une EC2.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Rôles et profils IAM des EC2 Web et Application.


# --- aws_iam_role.test_ec2_ssm ---
# Rôle assumable par EC2 ; les droits effectifs viennent des policies attachées.
resource "aws_iam_role" "test_ec2_ssm" {
  name = "aws-lab-test-ec2-ssm"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}


# --- aws_iam_role_policy_attachment.test_ec2_ssm ---
# Attache la policy gérée SSM au rôle ; ne crée pas de règle réseau.
resource "aws_iam_role_policy_attachment" "test_ec2_ssm" {
  role       = aws_iam_role.test_ec2_ssm.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


# --- aws_iam_instance_profile.test_ec2 ---
# Expose le rôle IAM aux EC2 via leur attribut iam_instance_profile.
resource "aws_iam_instance_profile" "test_ec2" {
  name = "aws-lab-test-ec2-profile"
  role = aws_iam_role.test_ec2_ssm.name
}


# --- aws_iam_role.labshop_application ---
# Rôle assumable par EC2 ; les droits effectifs viennent des policies attachées.
resource "aws_iam_role" "labshop_application" {
  name_prefix = "cloud-security-lab-labshop-app-"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Principal = { Service = "ec2.amazonaws.com" }, Action = "sts:AssumeRole" }]
  })
}


# --- aws_iam_role_policy_attachment.labshop_ssm ---
# Attache la policy gérée SSM au rôle ; ne crée pas de règle réseau.
resource "aws_iam_role_policy_attachment" "labshop_ssm" {
  role       = aws_iam_role.labshop_application.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}


# --- aws_iam_instance_profile.labshop_application ---
# Expose le rôle IAM aux EC2 via leur attribut iam_instance_profile.
resource "aws_iam_instance_profile" "labshop_application" {
  name_prefix = "cloud-security-lab-labshop-app-"
  role        = aws_iam_role.labshop_application.name
}
