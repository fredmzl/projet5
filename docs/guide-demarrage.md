# 🎯 Guide de Démarrage

Ce guide vous accompagne pas à pas dans l'installation et le déploiement de l'infrastructure AWS.

## 📋 Prérequis

Avant de commencer, assurez-vous d'avoir :

- ✅ Un compte AWS avec les droits nécessaires
- ✅ Git installé
- ✅ Accès SSH configuré pour GitHub
- ✅ [Mise](https://mise.jdx.dev/) installé

## 🚀 Installation en 3 Étapes

### Étape 1 : Cloner et Installer

```bash
# Cloner le repository
git clone https://github.com/fredmzl/projet5.git
cd projet5/p5-ex1

# Installer tous les outils via mise
mise install

# Configuration initiale du projet
mise run setup
```

**Ce qui se passe :**
- Installation de Terraform, TFLint, TFSec, AWS CLI, Go, Pre-commit
- Initialisation de TFLint
- Installation des hooks pre-commit
- Téléchargement des dépendances Terratest

### Étape 2 : Configuration AWS

```bash
# Configurer vos credentials AWS
aws configure

# Vérifier la connexion
aws sts get-caller-identity
```

**Informations nécessaires :**
- AWS Access Key ID
- AWS Secret Access Key
- Région par défaut : `eu-west-3` (Paris)
- Format de sortie : `json`

### Étape 3 : Configuration du Projet

#### a. Backend S3 (Obligatoire)

Éditez le fichier `provider.tf` et modifiez le nom du bucket :

```terraform
backend "s3" {
  bucket = "VOTRE-BUCKET-NAME"  # ⚠️ Remplacez par votre bucket
  key    = "oc/p5/ex1/terraform.tfstate"
  region = "eu-west-3"
}
```

#### b. Variables du Projet

Éditez le fichier `terraform.tfvars` :

```terraform
project      = "oc-p5-ex1"
environment  = "dev"
owner        = "votre-nom"           # ⚠️ Votre nom
my_public_ip = "VOTRE_IP/32"        # ⚠️ Votre IP publique
```

Pour obtenir votre IP publique :
```bash
curl -s ifconfig.me
# Résultat : 203.0.113.42
# À utiliser : 203.0.113.42/32
```

## 🔧 Préparation Terraform

```bash
# Préparer l'environnement Terraform
mise run tf:prepare
```

**Cette commande effectue automatiquement :**

1. Initialisation de Terraform (`terraform init`)
2. Création/sélection du workspace `dev`
3. Génération de la paire de clés SSH (`.ssh/default.key`)

## ✅ Vérification Avant Déploiement

```bash
# Vérifier tout le code (fmt, lint, scan)
mise run tf:checkall

# Valider la configuration Terraform
terraform validate

# Créer un plan de déploiement
terraform plan
```

**Vérifications effectuées :**
- ✅ Formatage du code
- ✅ Analyse TFLint
- ✅ Scan de sécurité TFSec
- ✅ Validation Terraform

## 🚀 Déploiement

### Déploiement Complet

```bash
# Voir le plan détaillé
terraform plan

# Appliquer l'infrastructure
terraform apply
```

Terraform vous demandera confirmation. Tapez `yes` pour continuer.

### Récupérer les Informations

```bash
# Afficher tous les outputs
terraform output

# Afficher seulement l'IP publique
terraform output instance_public_ip

# Afficher la commande SSH
terraform output ssh_connection
```

## 🔐 Se Connecter à l'Instance

```bash
# Méthode 1 : Copier la commande SSH depuis les outputs
terraform output ssh_connection
# Résultat : ssh -i .ssh/default.key ubuntu@52.47.123.45

# Méthode 2 : Utiliser directement
ssh -i .ssh/default.key ubuntu@$(terraform output -raw instance_public_ip)
```

## 🧪 Tests (Optionnel)

```bash
# Lancer les tests Terratest
mise run tf:test
```

**⚠️ Attention :** Les tests créent des ressources AWS temporaires qui génèrent des coûts.

## 📊 Visualisation

### Voir l'État de l'Infrastructure

```bash
# État complet
terraform show

# Liste des ressources
terraform state list

# Détails d'une ressource
terraform state show aws_instance.web_server
```

### Console AWS

Connectez-vous à la [Console AWS](https://console.aws.amazon.com/) pour visualiser :

- **EC2** : Votre instance dans la région `eu-west-3`
- **VPC** : Le VPC et les sous-réseaux créés
- **Security Groups** : Les règles de firewall

## 🗑️ Nettoyage

### Détruire l'Infrastructure

```bash
# Créer un plan de destruction
terraform plan -destroy

# Détruire toutes les ressources
terraform destroy
```

Terraform vous demandera confirmation. Tapez `yes` pour confirmer.

### Vérifier la Destruction

```bash
# Vérifier qu'il ne reste rien
terraform show

# Vérifier l'état
terraform state list
# Résultat attendu : (vide)
```

## 🆘 Dépannage

### Erreur : Backend S3 inexistant

```bash
# Le bucket doit exister avant terraform init
aws s3 mb s3://votre-bucket-name --region eu-west-3
```

### Erreur : IP publique incorrecte

```bash
# Vérifier votre IP actuelle
curl -s ifconfig.me

# Mettre à jour terraform.tfvars
my_public_ip = "NOUVELLE_IP/32"

# Réappliquer
terraform apply
```

### Erreur : Clé SSH manquante

```bash
# Régénérer la clé
rm -rf .ssh
mise run tf:prepare
```

### Problème avec TFLint/TFSec

```bash
# Réinitialiser les outils
mise install --force
mise run setup
```

## 📝 Checklist de Démarrage

- [ ] Compte AWS configuré
- [ ] Mise installé
- [ ] Repository cloné
- [ ] `mise install` exécuté
- [ ] `mise run setup` exécuté
- [ ] Credentials AWS configurés
- [ ] Backend S3 configuré dans `provider.tf`
- [ ] Variables personnalisées dans `terraform.tfvars`
- [ ] `mise run tf:prepare` exécuté
- [ ] `mise run tf:checkall` passé avec succès
- [ ] `terraform plan` exécuté et vérifié
- [ ] `terraform apply` exécuté avec succès

## 🎓 Prochaines Étapes

Une fois l'infrastructure déployée :

1. Consulter le [Workflow de Développement](workflow.md)
2. Explorer la [Référence des Commandes](reference-commandes.md)
3. Comprendre l'[Architecture](architecture.md)
4. Découvrir les [Outils](outils.md)

## 💡 Conseils

!!! tip "Astuce"
    Créez un alias pour les commandes fréquentes :
    ```bash
    alias tfc='mise run tf:checkall'
    alias tfp='terraform plan'
    alias tfa='terraform apply'
    ```

!!! warning "Coûts AWS"
    L'instance t3.micro est éligible au free tier AWS (750h/mois pendant 12 mois).
    Au-delà, le coût est d'environ 0,0104 $/heure (~7,50 $/mois).

!!! danger "Sécurité"
    Ne commitez JAMAIS vos credentials AWS ou votre fichier `.env.secrets` !
