# AWS Cloud Security Lab — Terraform

[![Terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.5-7B42BC?logo=terraform)](https://developer.hashicorp.com/terraform)
[![AWS](https://img.shields.io/badge/AWS-eu--west--3-232F3E?logo=amazonwebservices)](https://aws.amazon.com/)
[![Terraform CI](https://github.com/yamisukehiro39/aws-cloud-security-lab/actions/workflows/terraform.yml/badge.svg)](https://github.com/yamisukehiro39/aws-cloud-security-lab/actions/workflows/terraform.yml)

Laboratoire pédagogique Infrastructure as Code déployant une architecture AWS multi-couches et multi-AZ, avec inspection centralisée du trafic, journalisation et détection des menaces. L'infrastructure est décrite avec Terraform et déploie l'application de démonstration LabShop par AWS Systems Manager.

> Ce projet crée des ressources AWS facturables, notamment AWS Network Firewall, NAT Gateway, Transit Gateway, RDS et EC2. Consultez le plan Terraform et la tarification AWS avant tout déploiement.

## Architecture

```mermaid
flowchart LR
    client["Client autorisé /32"] --> waf["AWS WAF"]

    subgraph appvpc["VPC Application — 10.0.0.0/16"]
        alb["ALB public — 2 AZ"] --> web["Web / Nginx — 2 EC2 privées"]
        web --> api["API — 2 EC2 privées"]
        api --> rds["RDS PostgreSQL — privé et chiffré"]
    end

    waf --> alb
    web --> tgw["Transit Gateway"]
    api --> tgw

    subgraph inspection["VPC Inspection — 10.1.0.0/16"]
        fw["AWS Network Firewall — 2 AZ"] --> nat["NAT Gateway par AZ"]
    end

    tgw --> fw
    nat --> internet["Internet"]

    waf -. journaux .-> logs["CloudWatch Logs"]
    fw -. journaux .-> logs
    appvpc -. VPC Flow Logs .-> logs

    gd["GuardDuty"] --> eb["EventBridge"] --> lambda["Lambda"] --> sns["SNS / e-mail"]
```

### Contrôles mis en œuvre

- segmentation réseau ALB → Web → Application → Base de données par Security Groups ;
- VPC Application et VPC Inspection répartis sur `eu-west-3a` et `eu-west-3b` ;
- inspection de sortie avec Transit Gateway et AWS Network Firewall ;
- AWS WAF avec les groupes gérés Common Rule Set et SQLi Rule Set ;
- VPC Flow Logs et journaux Network Firewall/WAF dans CloudWatch Logs ;
- GuardDuty → EventBridge → Lambda → SNS pour les alertes ;
- accès d'administration aux EC2 par Systems Manager, sans SSH entrant ;
- mot de passe maître RDS généré et géré par AWS Secrets Manager ;
- IMDSv2 obligatoire sur les instances EC2 et permissions IAM ciblées.

## Structure du dépôt

| Chemin | Rôle |
|---|---|
| `network_*.tf` | VPC, subnets, routes, Transit Gateway et chemin d'inspection |
| `compute_*.tf` | AMI et instances Web/Application dans deux AZ |
| `security_*.tf` | Security Groups, IAM, WAF, Firewall, Flow Logs et GuardDuty |
| `database_rds.tf` | PostgreSQL privé et chiffré |
| `load_balancer.tf` | ALB, listener, target group et health checks |
| `modules/` | Modules Terraform réutilisables et déploiement SSM de LabShop |
| `lambda/guardduty_alert.py` | Traitement des findings GuardDuty et notification SNS |
| `tests/` | Contrôles fonctionnels légers après déploiement |

La carte détaillée des fichiers et des modules se trouve dans [ORGANISATION.md](ORGANISATION.md).

## Prérequis

- Terraform `>= 1.5` ;
- un compte AWS et des identifiants disponibles via la chaîne standard du provider ;
- des permissions suffisantes pour les services décrits ;
- Python 3 pour le smoke test ;
- une adresse e-mail valide pour confirmer l'abonnement SNS.

## Démarrage rapide

```powershell
git clone https://github.com/yamisukehiro39/aws-cloud-security-lab.git
cd aws-cloud-security-lab

Copy-Item terraform.tfvars.example terraform.tfvars
# Renseigner votre IP publique /32 et l'adresse de notification.

terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=lab.tfplan
terraform apply lab.tfplan
```

Le profil `aws_profile` est facultatif. Sans cette variable, le provider utilise la chaîne d'identifiants AWS standard. Ne versionnez jamais `terraform.tfvars`, les fichiers de plan ou le state.

Après l'apply :

```powershell
$albDns = terraform output -raw labshop_alb_dns_name
python .\tests\smoke_labshop.py "http://$albDns"
```

Le guide complet est disponible dans [DEPLOIEMENT_LABSHOP.md](DEPLOIEMENT_LABSHOP.md).

## Modes de démonstration

- `secure` — les actions natives des règles AWS WAF sont appliquées ;
- `vulnerable` — les détections WAF sont comptées pour les scénarios pédagogiques.

Le mode `vulnerable` doit rester limité à un laboratoire isolé avec données fictives. L'entrée ALB est restreinte à `allowed_client_cidr`, attendu au format `/32`.

## Limites connues

- l'ALB du laboratoire écoute en HTTP ; ajoutez ACM et un listener HTTPS avant tout usage réel ;
- RDS est Single-AZ et `skip_final_snapshot = true` afin de faciliter la destruction du lab ;
- la rétention des journaux est courte (7 jours) pour limiter les coûts ;
- le backend Terraform distant n'est pas imposé : configurez-en un avec verrouillage avant un travail d'équipe ;
- ce dépôt est une démonstration pédagogique, pas une référence de production prête à l'emploi.

## Validation continue

La GitHub Action exécute automatiquement :

```text
terraform fmt -check -recursive
terraform init -backend=false
terraform validate
```

Une validation réussie ne remplace pas la revue d'un `terraform plan` dans le compte cible.

## Encadrement et contribution à l'architecture

- **Encadrante :** [Dr Ing. Chaïmaâ Kissi](https://www.linkedin.com/in/dr-ing-cha%C3%AFma%C3%A2-kissi-40017278/)
- **Architecture proposée par :** [Khalid Amatoch](https://www.linkedin.com/in/khalid-amatoch/)

Merci pour leur accompagnement, leurs orientations et la proposition de cette architecture de sécurité cloud.

## Contribution et sécurité

Consultez [CONTRIBUTING.md](CONTRIBUTING.md) avant toute modification. Pour signaler une vulnérabilité sans l'exposer publiquement, suivez [SECURITY.md](SECURITY.md).
