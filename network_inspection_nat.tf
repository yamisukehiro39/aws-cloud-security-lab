# ==============================================================================
# FICHIER : network_inspection_nat.tf
# SORTIE INTERNET CENTRALISÉE
#
# Rôle : Crée une Elastic IP et une NAT Gateway publique dans chaque AZ Inspection.
# Liens : Aller : Firewall → NAT de la même AZ → IGW. Retour : NAT → Firewall → TGW. La NAT traduit les adresses ; elle ne remplace pas les routes.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# ==============================================================================
# NAT GATEWAY — SUBNETS PAR AZ
# Chaque NAT Gateway est placée dans le subnet NAT de sa propre AZ.
# Le routage Firewall → NAT → IGW est défini dans network_inspection_routes.tf.
# ==============================================================================

locals {
  inspection_nat_subnets = {
    "eu-west-3a" = module.inspection_subnets.subnet_ids["inspection-nat-a"]
    "eu-west-3b" = module.inspection_subnets.subnet_ids["inspection-nat-b"]
  }
}

# ==============================================================================
# ELASTIC IP — UNE ADRESSE PUBLIQUE PAR NAT GATEWAY
# Ces adresses serviront d'adresses sources publiques pour la sortie Internet.
# ==============================================================================


# --- aws_eip.inspection_nat ---
# Adresse publique fixe allouée à la NAT Gateway correspondante.
resource "aws_eip" "inspection_nat" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = local.inspection_nat_subnets

  domain = "vpc"

  tags = {
    Name      = "aws-lab-inspection-nat-eip-${each.key}"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}

# ==============================================================================
# NAT GATEWAY PUBLIQUES — UNE PAR AZ
# Traduisent les adresses sources privées pour permettre la sortie Internet.
# Chaque NAT utilise son Elastic IP et dépend de l'IGW Inspection.
# Les routes aller et retour restent nécessaires pour assurer la communication.
# ==============================================================================


# --- aws_nat_gateway.inspection ---
# NAT publique : traduit la source privée pour la sortie Internet, avec son EIP et sa route IGW.
resource "aws_nat_gateway" "inspection" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = local.inspection_nat_subnets

  allocation_id     = aws_eip.inspection_nat[each.key].id
  subnet_id         = each.value
  connectivity_type = "public"

  # Dépendances explicites : attendre ces ressources en plus des dépendances déduites des références.
  depends_on = [module.inspection_igw]

  tags = {
    Name      = "aws-lab-inspection-nat-${each.key}"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}
