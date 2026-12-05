# Politique de sécurité

Ce dépôt est un laboratoire pédagogique. N'utilisez que des données fictives et un compte AWS dédié ou correctement isolé.

## Signaler un problème

N'ouvrez pas d'issue publique contenant des identifiants, des ARN sensibles, des adresses IP, des extraits de state Terraform ou des détails exploitables. Utilisez l'onglet **Security** du dépôt GitHub pour ouvrir un signalement privé.

Incluez, dans la mesure du possible :

- le fichier et la ressource concernés ;
- l'impact observé ;
- les étapes minimales de reproduction ;
- une proposition de correction, si elle est connue.

## Données à ne jamais versionner

- `terraform.tfstate` et ses sauvegardes ;
- `terraform.tfvars` et les fichiers de backend ;
- clés AWS, jetons, mots de passe ou clés privées ;
- plans Terraform ;
- captures ou vidéos affichant des identifiants de compte, ARN ou données d'exploitation.
