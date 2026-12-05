# Déployer LabShop depuis GitHub

Le dépôt public `https://github.com/yamisukehiro39/labshop.git` contient le frontend, les API et les migrations SQL. Cette archive contient le projet d’infrastructure et ses modules Terraform locaux. La version applicative par défaut est le commit `36f3aaa13f5c508fdcbf2d4c4bd18f63492af793`.

## Recréer après destroy

1. Extrais le ZIP dans un dossier propre. La version précédente de cette infrastructure a déjà été détruite ; cette version crée directement les ressources aux adresses organisées, sans blocs `moved`. Voir [ORGANISATION.md](ORGANISATION.md) pour le backend et le workspace.
2. Vérifie tes identifiants AWS et `allowed_client_cidr` dans ton `terraform.tfvars`. Le profil `aws_profile` est facultatif : sans lui, le provider utilise la chaîne d'identifiants AWS standard. Le fichier `terraform.tfvars.example` sert de modèle. Utilise ton IP publique actuelle avec le suffixe `/32`.
3. Depuis ton projet Terraform, exécute :

```powershell
terraform init
terraform validate
terraform plan
```

Après un destroy complet et avec le state attendu, le plan doit montrer les créations de cette infrastructure, sans migration d’adresse. Vérifie les ressources proposées puis lance `terraform apply`. Le profil IAM Application, le secret runtime et les quatre associations SSM sont créés directement. Aucun apply n’a été exécuté lors de la préparation de cette archive.

## Chemin du déploiement

- Terraform passe l’URL et le SHA à SSM. Les scripts sont normalisés en LF.
- Sur les EC2 Application A et B, le bootstrap récupère le commit, prépare PostgreSQL et installe l’API. Le rôle Application lit le secret master RDS et gère le secret du compte applicatif. Les EC2 Web gardent leur profil SSM.
- Après le succès des associations Application, SSM installe le frontend et Nginx sur les deux EC2 Web. Les deux API sont configurées comme backends. L’ALB conserve son contrôle `/api/health`.
- Les EC2 doivent joindre GitHub et les dépôts de paquets en HTTPS. Les EC2 Application doivent aussi joindre Secrets Manager et RDS. Si AWS refuse une opération, vérifie le message et les permissions du profil `terraform-admin` sur le nouveau rôle, le profil IAM et les associations SSM.

## Tester après l’apply

Vérifie le statut **Success** des associations dans State Manager et **Healthy** pour les deux cibles Web de l’ALB.

```powershell
$albDns = terraform output -raw labshop_alb_dns_name
python .\tests\smoke_labshop.py "http://$albDns"
```

Ouvre aussi `http://$albDns/` dans ton navigateur. Le mode initial est `secure`. L’ALB fourni utilise HTTP. Utilise uniquement les identifiants et les données fictives du lab.

## Publier une nouvelle version

Après un push dans le dépôt LabShop, récupère le SHA complet avec `git rev-parse HEAD`. Dans ton `terraform.tfvars` local, mets à jour `labshop_commit` et relance `terraform apply`.

Un apply sans changement ne relance pas SSM. Pour rejouer le même commit, augmente `labshop_redeploy_token` dans ton `terraform.tfvars`, puis applique à nouveau.

## Ce qui reste configuré comme auparavant

- Région `eu-west-3`, AZ A/B ; deux Web et deux Application.
- ALB HTTP et `cookie_secure=false` transmis à l’application pour ce laboratoire.
- RDS privé, `multi_az=false`, `skip_final_snapshot=true` : le destroy supprime les données sans snapshot final.
- Network Firewall : règle de blocage sur l’IP de test déjà présente, puis autorisation TCP/443 ; aucune nouvelle politique n’a été ajoutée.
- Les mises à jour GitHub utilisent un SHA précis ; un apply sans changement ne relance pas les associations.

Les rôles de service AWS sont liés au compte. Si le rôle TGW existe encore indépendamment de ce state, sa création peut être refusée : vérifier la ressource existante avant de choisir de l’importer ou de ne plus la gérer ici. Ce point préexiste à la suppression des blocs `moved`.
