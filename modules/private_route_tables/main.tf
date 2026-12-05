# ==============================================================================
# FICHIER : modules/private_route_tables/main.tf
# MODULE PRIVATE_ROUTE_TABLES / main.tf
#
# Rôle : Crée une table dédiée et une association pour chaque subnet privé fourni.
# Liens : Les routes par défaut vers TGW sont ajoutées à la racine, dans network_application.tf.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Module: private_route_tables
# Purpose: Creates and associates private subnet route tables.
# File: Resources.

# Creates a separate route table per private subnet.

# --- aws_route_table.this ---
# Table de routage du VPC ; les blocs aws_route ajoutent les destinations et leurs cibles.
resource "aws_route_table" "this" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = var.private_subnet_ids

  vpc_id = var.vpc_id

  tags = {
    Name        = "${each.key}-rt"
    Project     = "AWS-Cloud-Security-Lab"
    Environment = "Lab"
    ManagedBy   = "Terraform"
  }
}

# Links every private subnet to its corresponding route table.

# --- aws_route_table_association.this ---
# Lie explicitement le subnet à sa table afin de ne pas utiliser la table principale par défaut.
resource "aws_route_table_association" "this" {
  # Une instance du bloc par entrée de cette map ; each.key est la clé et each.value sa valeur.
  for_each = var.private_subnet_ids

  subnet_id      = each.value
  route_table_id = aws_route_table.this[each.key].id
}
