# ==============================================================================
# FICHIER : compute_ami.tf
# IMAGE DES EC2
#
# Rôle : Sélectionne une AMI Amazon Linux 2023 x86_64 publiée par Amazon.
# Liens : Consommée par compute_application.tf et compute_web.tf. most_recent peut sélectionner une nouvelle AMI lors d’un prochain plan.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Image Amazon Linux 2023 commune aux quatre EC2.


# --- aws_ami.test_al2023 ---
# Lecture seule : recherche l’AMI Amazon Linux selon les filtres ci-dessous.
data "aws_ami" "test_al2023" {
  # Sélectionne la plus récente AMI correspondant aux filtres à chaque rafraîchissement.
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}
