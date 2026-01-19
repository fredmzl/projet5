# ⚡ Référence des Commandes

Guide de référence complet de toutes les commandes disponibles dans le projet.

## 🎯 Commandes Mise

### Installation & Configuration

```bash
# Installer tous les outils définis dans .mise/config.toml
mise install

# Forcer la réinstallation de tous les outils
mise install --force

# Afficher les outils installés
mise ls

# Afficher les outils disponibles (non installés)
mise ls --missing
```

### Setup & Préparation

```bash
# Configuration complète du projet
mise run setup
# • Initialise TFLint
# • Installe les hooks pre-commit
# • Télécharge les dépendances Terratest

# Préparer l'environnement Terraform
mise run tf:prepare
# • Initialise Terraform
# • Crée/sélectionne le workspace
# • Génère les clés SSH
```

### Vérifications de Code

```bash
# ★ Commande principale : tout vérifier
mise run tf:checkall
# • terraform fmt
# • terraform validate
# • tflint
# • tfsec

# Formater le code Terraform
mise run tf:fmt

# Analyser avec TFLint
mise run tf:lint

# Scanner la sécurité avec TFSec
mise run tf:scan
```

### Tests

```bash
# Lancer tous les tests Terratest
mise run tf:test
# ⚠️ Crée des ressources AWS temporaires
```

### Documentation

```bash
# Démarrer le serveur MkDocs
mise run doc:start
# Accessible sur http://localhost:8000

# Arrêter le serveur MkDocs
mise run doc:stop

# Redémarrer le serveur MkDocs
mise run doc:restart
```

### Utilitaires

```bash
# Lister toutes les tâches disponibles
mise tasks

# Afficher l'aide d'une tâche
mise run setup --help

# Exécuter une tâche avec des variables d'environnement
VERBOSE=true mise run tf:test
```

## 🏗️ Commandes Terraform

### Initialisation

```bash
# Initialiser Terraform (première fois)
terraform init

# Réinitialiser (supprime .terraform/)
terraform init -reconfigure

# Mettre à jour les providers
terraform init -upgrade
```

### Planification

```bash
# Créer un plan
terraform plan

# Plan avec fichier de sortie
terraform plan -out=tfplan

# Plan ciblant une ressource spécifique
terraform plan -target=module.network.aws_vpc.main_vpc

# Plan de destruction
terraform plan -destroy
```

### Application

```bash
# Appliquer les changements
terraform apply

# Appliquer un plan sauvegardé
terraform apply tfplan

# Appliquer sans confirmation
terraform apply -auto-approve

# Appliquer une ressource spécifique
terraform apply -target=module.compute.aws_instance.web_server
```

### Destruction

```bash
# Détruire l'infrastructure
terraform destroy

# Détruire sans confirmation
terraform destroy -auto-approve

# Détruire une ressource spécifique
terraform destroy -target=module.network.aws_vpc.main_vpc
```

### Formatage et Validation

```bash
# Formater tous les fichiers .tf
terraform fmt

# Formater récursivement
terraform fmt -recursive

# Vérifier le format (sans modifier)
terraform fmt -check

# Valider la configuration
terraform validate
```

### État (State)

```bash
# Afficher l'état complet
terraform show

# Lister toutes les ressources
terraform state list

# Afficher une ressource spécifique
terraform state show module.compute.aws_instance.web_server

# Déplacer une ressource dans l'état
terraform state mv SOURCE DESTINATION

# Supprimer une ressource de l'état (sans la détruire)
terraform state rm module.compute.aws_instance.web_server

# Pull de l'état distant
terraform state pull

# Push de l'état (dangereux !)
terraform state push
```

### Outputs

```bash
# Afficher tous les outputs
terraform output

# Afficher un output spécifique
terraform output instance_public_ip

# Format JSON
terraform output -json

# Format brut (sans quotes)
terraform output -raw instance_public_ip
```

### Workspaces

```bash
# Lister les workspaces
terraform workspace list

# Créer un nouveau workspace
terraform workspace new staging

# Sélectionner un workspace
terraform workspace select dev

# Afficher le workspace courant
terraform workspace show

# Supprimer un workspace
terraform workspace delete staging
```

### Import de Ressources

```bash
# Importer une ressource AWS existante
terraform import module.compute.aws_instance.web_server i-1234567890abcdef0
```

### Graphe de Dépendances

```bash
# Générer le graphe
terraform graph

# Générer le graphe au format DOT et convertir en PNG
terraform graph | dot -Tpng > graph.png
```

## 🔧 Commandes TFLint

```bash
# Analyser le répertoire courant
tflint

# Analyser avec fichier de config spécifique
tflint --config .tflint.hcl

# Initialiser TFLint (télécharge les plugins)
tflint --init

# Forcer la réinitialisation
tflint --init --force

# Format JSON
tflint --format json

# Format compact
tflint --format compact
```

## 🔒 Commandes TFSec

```bash
# Scanner le projet
tfsec .

# Avec fichier de configuration
tfsec . --config-file=.tfsec/config.yml

# Format JSON
tfsec . --format json

# Ignorer les warnings
tfsec . --minimum-severity MEDIUM

# Scanner un module spécifique
tfsec ./tf-modules/network/
```

## 🧪 Commandes Terratest

```bash
# Lancer tous les tests
cd tests && go test -v

# Lancer avec timeout
cd tests && go test -v -timeout 30m

# Lancer un test spécifique
cd tests && go test -v -run TestTerraformVPCCreation

# Mode parallèle (si plusieurs tests)
cd tests && go test -v -parallel 2

# Mettre à jour les dépendances Go
cd tests && go mod tidy
```

## ☁️ Commandes AWS CLI

### Identity & Credentials

```bash
# Vérifier l'identité AWS
aws sts get-caller-identity

# Configurer les credentials
aws configure

# Lister les profils
aws configure list-profiles
```

### EC2

```bash
# Lister les instances
aws ec2 describe-instances --region eu-west-3

# Lister les instances avec filtre
aws ec2 describe-instances \
  --filters "Name=tag:Project,Values=oc-p5-ex1" \
  --region eu-west-3

# Obtenir l'IP publique d'une instance
aws ec2 describe-instances \
  --instance-ids i-xxxxx \
  --query 'Reservations[0].Instances[0].PublicIpAddress' \
  --output text
```

### VPC

```bash
# Lister les VPCs
aws ec2 describe-vpcs --region eu-west-3

# Détails d'un VPC
aws ec2 describe-vpcs --vpc-ids vpc-xxxxx --region eu-west-3

# Lister les sous-réseaux
aws ec2 describe-subnets --region eu-west-3
```

### S3 (Backend)

```bash
# Lister les buckets
aws s3 ls

# Voir le contenu du bucket terraform
aws s3 ls s3://oc-tf-state-bucket/oc/p5/ex1/

# Télécharger le state file
aws s3 cp s3://oc-tf-state-bucket/oc/p5/ex1/terraform.tfstate .
```

## 🔄 Pre-commit

```bash
# Installer les hooks
pre-commit install

# Lancer manuellement sur tous les fichiers
pre-commit run --all-files

# Lancer un hook spécifique
pre-commit run terraform-fmt --all-files

# Mettre à jour les hooks
pre-commit autoupdate

# Désinstaller les hooks
pre-commit uninstall
```

## 📝 Commandes Git (avec Conventional Commits)

```bash
# Commit avec message conventionnel
git commit -m "feat: ajout du module compute"
git commit -m "fix: correction du security group"
git commit -m "docs: mise à jour du README"
git commit -m "refactor: restructuration des modules"
git commit -m "chore: mise à jour des dépendances"

# Types de commits disponibles :
# feat     - Nouvelle fonctionnalité
# fix      - Correction de bug
# docs     - Documentation uniquement
# style    - Formatage du code
# refactor - Refactoring sans changer la fonctionnalité
# test     - Ajout/modification de tests
# chore    - Tâches de maintenance
```

## 🐚 Commandes Système Utiles

```bash
# Obtenir votre IP publique
curl -s ifconfig.me
curl -s icanhazip.com

# Générer une clé SSH
ssh-keygen -t ed25519 -f .ssh/default.key -N ""

# Tester la connexion SSH
ssh -i .ssh/default.key -o ConnectTimeout=5 ubuntu@IP_ADDRESS

# Voir les processus Python (MkDocs)
ps aux | grep mkdocs

# Tuer le processus MkDocs
kill $(cat .mkdocs.pid)
```

## 📋 Workflows Complets

### Premier Déploiement

```bash
mise install
mise run setup
mise run tf:prepare
mise run tf:checkall
terraform plan
terraform apply
```

### Modification de Code

```bash
# 1. Modifier les fichiers
vim main.tf

# 2. Vérifier
mise run tf:fmt
mise run tf:checkall

# 3. Planifier
terraform plan

# 4. Appliquer
terraform apply

# 5. Commit
git add .
git commit -m "feat: description du changement"
```

### Nettoyage Complet

```bash
terraform destroy
rm -rf .terraform .terraform.lock.hcl
rm -rf .ssh
```

## 💡 Astuces

### Variables d'Environnement Utiles

```bash
# Désactiver la couleur Terraform
export TF_NO_COLOR=1

# Log détaillé Terraform
export TF_LOG=DEBUG
export TF_LOG_PATH=terraform.log

# AWS Profile
export AWS_PROFILE=default

# Workspace Terraform
export TF_WORKSPACE=dev
```

## 🆘 Commandes de Dépannage

```bash
# Réinitialiser complètement Terraform
rm -rf .terraform .terraform.lock.hcl
terraform init

# Réinitialiser Mise
mise cache clear
mise install --force

# Vérifier les outils installés
which terraform tflint tfsec aws

# Afficher les versions
terraform version
tflint --version
tfsec --version
aws --version

# Vérifier la configuration AWS
aws configure list
aws sts get-caller-identity

# Débloquer le state S3 (si verrouillé)
terraform force-unlock LOCK_ID
```
