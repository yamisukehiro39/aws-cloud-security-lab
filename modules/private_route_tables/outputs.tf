# ==============================================================================
# FICHIER : modules/private_route_tables/outputs.tf
# MODULE PRIVATE_ROUTE_TABLES / outputs.tf
#
# Rôle : Sorties transmises au module racine : Crée une table dédiée et une association pour chaque subnet privé fourni.
# Liens : Les routes par défaut vers TGW sont ajoutées à la racine, dans network_application.tf.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Exposes resource identifiers so root modules can connect components safely.

# Module: private_route_tables
# Purpose: Creates and associates private subnet route tables.
# File: Outputs.


# --- route_table_ids ---
# Map des IDs des tables privées, utilisée pour créer leurs routes par défaut.
output "route_table_ids" {
  value = {
    for name, rt in aws_route_table.this :
    name => rt.id
  }
}
