# Organisation du projet Terraform LabShop

Les fichiers à la racine sont groupés par composant. Terraform les lit ensemble comme un seul module. Les sous-dossiers dans `modules/` sont des modules réutilisables ou dédiés au déploiement.

## Convention de nommage

- Les fichiers suivent le format `domaine_composant.tf`. Les fichiers standards sont `provider.tf`, `variables.tf` et `outputs.tf`.
- Une couche EC2 tient dans un fichier. Par convention conservée dans ce projet, les adresses `aws_instance.application` et `aws_instance.web` désignent la zone A. Le suffixe `_b` désigne la zone B.

## Où trouver chaque composant

| Fichier | Rôle |
|---|---|
| `compute_ami.tf` | Recherche l’image Amazon Linux des EC2. |
| `compute_application.tf` | EC2 Application A et B. |
| `compute_web.tf` | EC2 Web A et B. |
| `application_deployment.tf` | Relie les quatre instances au module de déploiement SSM sans bloc de migration d’état. |
| `load_balancer.tf` | ALB, listener, target group et ses deux cibles. |
| `database_rds.tf` | PostgreSQL et groupe de subnets de la base. |
| `network_application.tf` | VPC Application, subnets, Internet Gateway et routage applicatif. |
| `network_inspection.tf` | VPC Inspection, subnets et Internet Gateway. |
| `network_inspection_nat.tf` | NAT Gateways et Elastic IP de l’inspection. |
| `network_inspection_routes.tf` | Routage entre TGW, pare-feu et NAT dans le VPC Inspection. |
| `network_transit_gateway.tf` | TGW, attachments et routage inter-VPC. |
| `security_groups.tf` | Security Groups et règles réseau des couches. |
| `security_iam.tf` | Rôles et profils des EC2. |
| `security_firewall.tf` | AWS Network Firewall, policy et règles. |
| `security_firewall_logging.tf` | Journaux du pare-feu dans CloudWatch. |
| `provider.tf`, `variables.tf`, `outputs.tf` | Configuration AWS, entrées et résultats. |
| `modules/labshop_deploy/` | Associations SSM, accès au secret RDS et script de bootstrap GitHub. |
| `tests/smoke_labshop.py` | Vérifie les endpoints de LabShop via l’ALB. |

## Utiliser après ton terraform destroy

Cette version est prévue pour recréer l’infrastructure après ton `terraform destroy` réussi. Les quatre blocs `moved` ont été retirés. Les adresses des ressources et les paramètres restent identiques à l’archive organisée précédente.

1. Extraire le dossier dans un emplacement propre. Ne pas fusionner les anciens `main.tf`, `zone_b.tf`, `application_deploy.tf` ou `web_ec2.tf` avec cette organisation : cela redéclarerait des ressources.
2. Si tu utilisais un backend distant, reprendre sa configuration et sélectionner le même workspace : un nouveau dossier ne change pas le contenu de ce backend. Le state attendu pour cette recréation est vide après le destroy.
3. Copier `terraform.tfvars.example` vers `terraform.tfvars`, ou reprendre tes paramètres locaux. Vérifier l’IP `/32`, le commit et le mode applicatif.
4. Lancer les commandes indiquées dans [DEPLOIEMENT_LABSHOP.md](DEPLOIEMENT_LABSHOP.md).

Aucun fichier `terraform.tfstate`, cache `.terraform/` ou historique `.git/` n’est livré. Il n’est pas nécessaire de supprimer manuellement un state pour utiliser cette archive.

## Comment lire les fichiers .tf

Chaque fichier contient un en-tête expliquant son rôle et ses dépendances, puis des commentaires avant les ressources, variables et outputs. Les paramètres importants sont expliqués près de leur valeur.

- `resource` : objet AWS géré par Terraform.
- `data` : lecture d’une information AWS, sans création de cet objet.
- `module` : appel du code Terraform d’un sous-dossier.
- `variable` : entrée configurable depuis `terraform.tfvars` ou un appel de module.
- `output` : valeur retournée à l’appelant ou affichable avec `terraform output`.
- `locals` : valeurs calculées utilisées dans le même module.
- `for_each` : une instance du bloc par entrée de map ; les clés identifient les instances.
- Une référence comme `module.application_vpc.vpc_id` établit une dépendance implicite.
- `depends_on` ajoute une dépendance qui ne découle pas directement d’une référence d’attribut.

Tous les `.tf` de la racine sont lus ensemble. L’ordre alphabétique des fichiers ne définit pas l’ordre du déploiement. Un sous-dossier n’est exécuté que s’il est appelé comme module.

## Modules réutilisés

| Module | Entrées principales | Sorties principales | Rôle |
|---|---|---|---|
| `vpc` | nom, CIDR | ID, CIDR | Créer un VPC avec DNS |
| `subnets` | VPC, map CIDR/AZ | map des IDs | Créer les subnets nommés |
| `internet_gateway` | VPC, nom | ID IGW | Attacher une IGW |
| `route_tables` | VPC, IGW, subnets publics | table et associations | Routage public |
| `private_route_tables` | VPC, subnets privés | map des tables | Routage dédié par subnet privé |
| `transit_gateway` | configuration interne | ID TGW | Interconnexion centrale |
| `tgw_attachment` | VPC, TGW, subnets, appliance mode | ID attachment | Raccorder un VPC au TGW |
| `labshop_deploy` | instances A/B, RDS, GitHub, mode | secret ARN, IDs associations | Déployer par SSM |
