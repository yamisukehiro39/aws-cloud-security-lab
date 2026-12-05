# ==============================================================================
# FICHIER : database_rds.tf
# BASE POSTGRESQL RDS
#
# Rôle : Crée le subnet group DB et l’instance PostgreSQL privée awslab.
# Liens : Deux subnets DB ne signifient pas Multi-AZ : multi_az=false est conservé. Le mot de passe master est géré par RDS dans Secrets Manager.
# Les fichiers .tf de ce dossier forment un même module ; leur ordre de nom
# ne fixe pas l’ordre de création. Les références et depends_on le déterminent.
# ==============================================================================

# Regroupe les deux subnets privés dans lesquels RDS pourra placer PostgreSQL.

# --- aws_db_subnet_group.database ---
# Liste les subnets privés où RDS peut placer son instance ; ne crée pas de réplication.
resource "aws_db_subnet_group" "database" {
  name        = "aws-lab-database"
  description = "Private database subnets in eu-west-3a and eu-west-3b"

  subnet_ids = [
    module.application_subnets.subnet_ids["private-database-a"],
    module.application_subnets.subnet_ids["private-database-b"],
  ]
}


# --- aws_db_instance.database ---
# Instance PostgreSQL privée. Le bootstrap SSM crée les tables SQL après disponibilité de RDS.
resource "aws_db_instance" "database" {
  identifier     = "aws-lab-postgres"
  engine         = "postgres"
  instance_class = "db.t3.micro"

  db_name = "awslab"
  port    = 5432

  # RDS génère et stocke le mot de passe administrateur dans Secrets Manager.
  username                    = "labadmin"
  manage_master_user_password = true

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.database.name
  vpc_security_group_ids = [aws_security_group.database.id]
  publicly_accessible    = false
  # false conserve une base Single-AZ, même si le subnet group couvre A et B.
  multi_az = false

  # Pour ce lab jetable, la suppression ne crée pas de snapshot final.
  # true : la destruction de RDS ne crée pas de snapshot final ; données non conservées par ce mécanisme.
  skip_final_snapshot = true

  tags = {
    Name      = "aws-lab-postgres"
    Project   = "AWS-Cloud-Security-Lab"
    ManagedBy = "Terraform"
  }
}
