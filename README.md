# Projet 5 - Exercice 1 : Infrastructure AWS avec Terraform

## 📋 Présentation du projet

Ce projet déploie une infrastructure AWS complète comprenant un VPC, des sous-réseaux publics, une instance EC2 et les ressources réseaux nécessaires. Il s'agit d'un exercice pratique pour apprendre à gérer une infrastructure as code avec Terraform sur AWS.

Le projet utilise une architecture modulaire avec deux modules personnalisés :
- **Module Network** : Gestion du VPC, des sous-réseaux, de l'Internet Gateway et des tables de routage
- **Module Compute** : Gestion de l'instance EC2, du security group et de la clé SSH

## 🎯 Ce que fait ce projet

L'infrastructure déployée comprend :

- **VPC** : Réseau virtuel privé (10.0.0.0/16)
- **Sous-réseaux publics** : 2 sous-réseaux dans différentes zones de disponibilité
- **Internet Gateway** : Accès Internet pour les ressources publiques
- **Tables de routage** : Routage du trafic vers Internet
- **Instance EC2** : Serveur Ubuntu 22.04 LTS (t3.micro) avec :
  - Volume racine chiffré (20 Go)
  - Metadata IMDSv2 activé pour la sécurité
  - Clé SSH pour l'accès
- **Security Group** : Règles de firewall permettant :
  - SSH (port 22) depuis votre IP publique
  - Trafic sortant illimité

### Outputs disponibles

- **instance_public_ip** : Adresse IP publique de l'instance EC2
- **ssh_connection** : Commande SSH prête à l'emploi pour se connecter

## 🛠️ Outils utilisés

### Outils de développement

- **[Terraform](https://www.terraform.io/)** (v1.14.3) : Infrastructure as Code
- **[AWS CLI](https://aws.amazon.com/cli/)** (v2.33.0) : Gestion des ressources AWS
- **[tflint](https://github.com/terraform-linters/tflint)** (v0.60.0) : Linter pour Terraform
- **[tfsec](https://github.com/aquasecurity/tfsec)** (v1.28.14) : Scanner de sécurité pour Terraform
- **[pre-commit](https://pre-commit.com/)** (v4.5.1) : Hooks de validation avant commit
- **[Go](https://golang.org/)** (v1.25.6) : Pour les tests Terratest

### Outils de test

- **[Terratest](https://terratest.gruntwork.io/)** : Framework de test pour infrastructure
- Tests inclus :
  - Validation de la syntaxe Terraform
  - Vérification du plan (création de ressources)
  - Tests d'intégration

### Outils de documentation

- **[MkDocs](https://www.mkdocs.org/)** : Générateur de documentation statique
- **MkDocs Material Theme** : Thème moderne pour la documentation

### Gestionnaire d'outils

- **[mise](https://mise.jdx.dev/)** : Gestionnaire unifié d'outils et de tasks
  - Gestion des versions d'outils
  - Automatisation des tâches via mise tasks
  - Configuration via `.mise/config.toml`

## 📦 Commandes mise disponibles

### Configuration initiale

```bash
# Installer tous les outils et dépendances
mise install

# Configurer le projet (tflint, pre-commit, dépendances Go)
mise run setup
```

### Gestion de la documentation

```bash
# Démarrer le serveur de documentation
mise run doc:start

# Arrêter le serveur de documentation
mise run doc:stop

# Redémarrer le serveur de documentation
mise run doc:restart
```

### Tâches Terraform

```bash
# Préparer l'environnement Terraform (init, workspace, clés SSH)
mise run tf:prepare

# Formater tous les fichiers Terraform
mise run tf:fmt

# Analyser le code avec tflint
mise run tf:lint

# Scanner le code avec tfsec (sécurité)
mise run tf:scan

# Lancer tous les tests Terratest
mise run tf:test

# Exécuter toutes les vérifications (fmt, validate, lint, scan)
mise run tf:checkall
```

## 🚀 Workflow de développement

### 1. Installation initiale

```bash
# Cloner le projet
git clone <repository-url>
cd p5-ex1

# Installer mise (si pas déjà installé)
curl https://mise.jdx.dev/install.sh | sh

# Installer tous les outils
mise install

# Configurer le projet
mise run setup
```

### 2. Configuration AWS

```bash
# Configurer les credentials AWS
aws configure

# Vérifier la connexion
aws sts get-caller-identity
```

### 3. Configuration du backend S3

Modifier le fichier [provider.tf](provider.tf) pour configurer votre bucket S3 :

```terraform
backend "s3" {
  bucket = "votre-bucket-name"  # ⚠️ À modifier
  key    = "oc/p5/ex1/terraform.tfstate"
  region = "eu-west-3"
}
```

### 4. Configuration des variables

Modifier le fichier [terraform.tfvars](terraform.tfvars) avec vos valeurs :

```terraform
project      = "oc-p5-ex1"
environment  = "dev"
owner        = "votre-nom"
my_public_ip = "VOTRE_IP/32"  # ⚠️ À modifier avec votre IP publique
```

Pour obtenir votre IP publique :
```bash
curl -s ifconfig.me
```

### 5. Préparer et déployer

```bash
# Préparer l'environnement Terraform
mise run tf:prepare

# Vérifier la configuration
mise run tf:checkall

# Planifier le déploiement
terraform plan

# Déployer l'infrastructure
terraform apply

# Récupérer l'IP de l'instance
terraform output instance_public_ip

# Se connecter à l'instance
ssh -i .ssh/default.key ubuntu@$(terraform output -raw instance_public_ip)
```

### 6. Workflow de développement quotidien

```bash
# 1. Modifier le code Terraform

# 2. Formater le code
mise run tf:fmt

# 3. Valider la syntaxe
terraform validate

# 4. Lancer les vérifications
mise run tf:checkall

# 5. Tester les changements
terraform plan

# 6. Appliquer si tout est OK
terraform apply
```

### 7. Tests

```bash
# Lancer les tests unitaires Terratest
mise run tf:test

# Note : Les tests créent des ressources AWS temporaires
# Assurez-vous d'avoir les permissions nécessaires
```

### 8. Documentation

```bash
# Démarrer le serveur de documentation local
mise run doc:start

# Accéder à la documentation sur http://localhost:8000
# La documentation est générée depuis le dossier docs/
```

### 9. Nettoyage

```bash
# Détruire l'infrastructure
terraform destroy

# Vérifier la destruction
terraform show
```

## 📁 Structure du projet

```
.
├── main.tf                    # Configuration principale
├── variables.tf              # Définition des variables
├── outputs.tf                # Outputs Terraform
├── provider.tf               # Configuration AWS et backend
├── terraform.tfvars          # Valeurs des variables
├── .mise/                    # Configuration mise
│   ├── config.toml          # Outils et environnement
│   └── tasks/               # Tâches automatisées
├── tf-modules/              # Modules Terraform
│   ├── network/             # Module réseau (VPC, subnets)
│   └── compute/             # Module compute (EC2)
├── tests/                   # Tests Terratest
│   └── terraform_vpc_test.go
└── docs/                    # Documentation MkDocs
```

## 🔐 Sécurité

Le projet intègre plusieurs bonnes pratiques de sécurité :

- Volume EBS chiffré
- IMDSv2 forcé sur l'instance EC2
- Security Group restrictif (SSH depuis IP spécifique uniquement)
- Backend S3 avec chiffrement
- Validation du code avec tfsec
- Pre-commit hooks pour validation automatique

## 📝 Notes importantes

- **Coûts AWS** : Ce projet crée des ressources AWS qui peuvent générer des coûts (même minimes avec t3.micro)
- **Nettoyage** : Pensez à exécuter `terraform destroy` après vos tests
- **Clés SSH** : Les clés SSH sont générées automatiquement dans `.ssh/` (exclues du Git)
- **IP publique** : L'adresse IP dans `terraform.tfvars` doit être mise à jour si votre IP change

## 📚 Documentation complémentaire

Pour plus d'informations, consultez la documentation dans le dossier [docs/](docs/) :

- [Guide de démarrage rapide](docs/QUICKSTART.md)
- [Meilleures pratiques](docs/BEST_PRACTICES.md)
- [Cheat sheet](docs/CHEATSHEET.md)

## 🤝 Contribution

Ce projet est un exercice pédagogique. Pour toute suggestion ou amélioration :

1. Fork le projet
2. Créer une branche (`git checkout -b feature/amelioration`)
3. Commit les changements (`git commit -am 'Ajout fonctionnalité'`)
4. Push vers la branche (`git push origin feature/amelioration`)
5. Créer une Pull Request

## 📄 Licence

Projet OpenClassrooms - À des fins éducatives uniquement.
