# 🛠️ Outils et Configuration

Guide complet des outils utilisés dans le projet, leur configuration et leur utilisation.

## 📦 Gestionnaire d'Outils : Mise

### Qu'est-ce que Mise ?

[Mise](https://mise.jdx.dev/) est un gestionnaire d'outils unifié qui remplace :
- asdf
- nvm, pyenv, rbenv
- Makefiles pour les tâches
- Scripts shell personnalisés

### Configuration : .mise/config.toml

```toml
[env]
_.file = ".env.secrets"
_.python.venv = { path = ".venv", create = true }
TF_WORKSPACE = "dev"

[tools]
terraform = "1.14.3"
tflint = "0.60.0"
aws = "2.33.0"
tfsec = "1.28.14"
pre-commit = "4.5.1"
go = "1.25.6"
```

### Avantages de Mise

- ✅ **Versions reproducibles** : Même version d'outils pour toute l'équipe
- ✅ **Installation automatique** : `mise install` installe tout
- ✅ **Activation automatique** : PATH modifié automatiquement dans le projet
- ✅ **Tâches intégrées** : Remplace Makefile avec syntaxe plus simple
- ✅ **Multi-langages** : Support de tous les langages

## 🏗️ Terraform

### Version et Provider

```terraform
terraform {
  required_version = ">= 1.14.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
```

### Configuration du Provider AWS

```terraform
provider "aws" {
  region = "eu-west-3"
}
```

### Workspace

Le projet utilise des workspaces Terraform pour gérer les environnements :

```bash
# Workspace par défaut (configuré dans .mise/config.toml)
TF_WORKSPACE = "dev"

# Commandes
terraform workspace list
terraform workspace select dev
```

## 🔍 TFLint

### Description

TFLint est un linter pour Terraform qui vérifie :
- Syntaxe et conventions de nommage
- Erreurs de configuration AWS
- Best practices
- Variables non utilisées

### Configuration : .tflint.hcl

```hcl
plugin "terraform" {
  enabled = true
  preset  = "recommended"
}

plugin "aws" {
  enabled = true
  version = "0.37.1"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

rule "terraform_naming_convention" {
  enabled = true
  format  = "snake_case"
}

rule "terraform_required_providers" {
  enabled = true
}

rule "terraform_required_version" {
  enabled = true
}
```

### Règles Principales

| Règle | Description | Sévérité |
|-------|-------------|----------|
| `terraform_naming_convention` | snake_case obligatoire | Error |
| `terraform_unused_declarations` | Variables non utilisées | Warning |
| `terraform_deprecated_syntax` | Syntaxe dépréciée | Error |
| `aws_instance_invalid_type` | Type d'instance invalide | Error |

### Utilisation

```bash
# Initialiser (télécharge les plugins)
tflint --init

# Analyser le projet
mise run tf:lint
# ou
tflint --config .tflint.hcl

# Format JSON
tflint --format json
```

### Ignorer une Règle

```terraform
# tflint-ignore: aws_instance_invalid_type
resource "aws_instance" "example" {
  instance_type = "t2.nano"
}
```

## 🔒 TFSec

### Description

TFSec est un scanner de sécurité statique pour Terraform qui détecte :
- Security groups trop permissifs
- Ressources non chiffrées
- Logs désactivés
- Configurations IAM risquées

### Configuration : .tfsec/config.yml

```yaml
severity: MEDIUM

exclude:
  - aws-vpc-no-public-ingress-acl
  - aws-vpc-no-public-egress-acl

severity_overrides:
  aws-ec2-no-public-ip-subnet: LOW
```

### Règles par Défaut

TFSec applique automatiquement des centaines de règles. Exemples :

| Code | Description | Sévérité |
|------|-------------|----------|
| `aws-ec2-enable-at-rest-encryption` | Volume EBS non chiffré | HIGH |
| `aws-ec2-enforce-http-token-imds` | IMDSv2 non forcé | HIGH |
| `aws-vpc-no-public-egress-sgr` | Egress 0.0.0.0/0 | LOW |
| `aws-s3-enable-bucket-encryption` | Bucket S3 non chiffré | HIGH |

### Utilisation

```bash
# Scanner le projet
mise run tf:scan
# ou
tfsec . --config-file=.tfsec/config.yml

# Format JSON
tfsec . --format json

# Uniquement HIGH et CRITICAL
tfsec . --minimum-severity HIGH
```

### Ignorer une Règle

Dans le code Terraform :

```terraform
resource "aws_vpc" "main" {
  #tfsec:ignore:aws-ec2-require-vpc-flow-logs-for-all-vpcs
  cidr_block = "10.0.0.0/16"
}
```

### Checkov vs TFSec

| Critère | TFSec | Checkov |
|---------|-------|---------|
| Langage | Go | Python |
| Vitesse | Très rapide | Plus lent |
| Règles | ~700 | ~1000+ |
| Cloud | AWS, Azure, GCP | Tous + K8s |
| **Choix projet** | ✅ TFSec | ❌ |

## 🧪 Terratest

### Description

Framework de test pour infrastructure en Go. Permet de :
- Valider la syntaxe Terraform
- Vérifier les plans sans déploiement
- Tester les déploiements complets
- Vérifier les outputs

### Structure des Tests

```
tests/
├── go.mod                    # Dépendances Go
├── go.sum                    # Checksums
└── terraform_vpc_test.go     # Tests
```

### Exemple de Test

```go
package test

import (
    "testing"
    "github.com/gruntwork-io/terratest/modules/terraform"
    "github.com/stretchr/testify/assert"
)

func TestTerraformVPCCreation(t *testing.T) {
    t.Parallel()

    terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
        TerraformDir: "../",
    })

    defer terraform.Destroy(t, terraformOptions)

    terraform.InitAndPlan(t, terraformOptions)

    planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)
    
    assert.NotNil(t, planStruct)
    assert.Greater(t, len(planStruct.ResourceChangesMap), 0)
}
```

### Types de Tests

| Type | Description | Coût | Durée |
|------|-------------|------|-------|
| **Validate** | Syntaxe uniquement | Gratuit | < 1 min |
| **Plan** | Plan sans apply | Gratuit | 1-2 min |
| **Apply/Destroy** | Déploiement complet | $$$ | 10-30 min |

### Utilisation

```bash
# Lancer tous les tests
mise run tf:test

# Lancer un test spécifique
cd tests
go test -v -run TestTerraformVPCCreation

# Avec timeout
go test -v -timeout 30m
```

### Dépendances Go

```go
module github.com/fredmzl/projet5/tests

go 1.25

require (
    github.com/gruntwork-io/terratest v0.48.1
    github.com/stretchr/testify v1.10.0
)
```

## ✅ Pre-commit

### Description

Framework de hooks Git qui exécute des vérifications avant chaque commit.

### Configuration : .pre-commit-config.yaml

```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v5.0.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files

  - repo: https://github.com/antonbabenko/pre-commit-terraform
    rev: v1.99.0
    hooks:
      - id: terraform_fmt
      - id: terraform_validate
      - id: terraform_tflint
      - id: terraform_tfsec
        args:
          - --args=--soft-fail
```

### Hooks Configurés

| Hook | Description | Action |
|------|-------------|--------|
| `trailing-whitespace` | Supprime espaces en fin de ligne | Auto-fix |
| `end-of-file-fixer` | Ajoute newline en fin de fichier | Auto-fix |
| `terraform_fmt` | Formate le code Terraform | Auto-fix |
| `terraform_validate` | Valide la syntaxe | Bloquant |
| `terraform_tflint` | Analyse TFLint | Bloquant |
| `terraform_tfsec` | Scan sécurité | Non-bloquant |

### Installation

```bash
# Installer les hooks (fait par mise run setup)
pre-commit install

# Lancer manuellement
pre-commit run --all-files

# Mettre à jour les versions
pre-commit autoupdate
```

### Bypass (Urgence Uniquement)

```bash
# Commit sans lancer les hooks
git commit --no-verify -m "fix: urgence"
```

## ☁️ AWS CLI

### Configuration

```bash
# Configuration interactive
aws configure

# Configuration manuelle
aws configure set aws_access_key_id XXXXX
aws configure set aws_secret_access_key XXXXX
aws configure set region eu-west-3
aws configure set output json
```

### Fichiers de Configuration

```
~/.aws/
├── config          # Configuration profils
└── credentials     # Access keys
```

### Profils Multiples

```bash
# Configurer un profil
aws configure --profile projet5

# Utiliser un profil
export AWS_PROFILE=projet5
aws sts get-caller-identity
```

### Utilisation

```bash
# Vérifier l'identité
aws sts get-caller-identity

# Lister les instances EC2
aws ec2 describe-instances --region eu-west-3

# S3 : Lister les buckets
aws s3 ls

# S3 : Voir le state Terraform
aws s3 ls s3://oc-tf-state-bucket/oc/p5/ex1/
```

## 📚 MkDocs

### Description

Générateur de documentation statique en Markdown avec thème Material.

### Configuration : mkdocs.yml

```yaml
site_name: p5-ex1
site_description: OC Expert DevOps - Projet 5 - Exercice 1
site_author: fred

theme:
  name: material
  features:
    - navigation.tabs
    - navigation.sections
    - navigation.top
    - search.suggest
    - content.code.copy

markdown_extensions:
  - admonition
  - pymdownx.details
  - pymdownx.superfences:
      custom_fences:
        - name: mermaid
          class: mermaid
```

### Dépendances : requirements-mkdocs.txt

```
mkdocs==1.6.1
mkdocs-material==9.5.48
```

### Utilisation

```bash
# Démarrer le serveur
mise run doc:start
# Accessible sur http://localhost:8000

# Arrêter le serveur
mise run doc:stop

# Redémarrer
mise run doc:restart

# Build statique
mkdocs build
```

### Extensions Markdown

| Extension | Usage |
|-----------|-------|
| `admonition` | Blocs note/warning/tip |
| `pymdownx.superfences` | Code fences + Mermaid |
| `pymdownx.highlight` | Coloration syntaxique |
| `pymdownx.tabbed` | Onglets |
| `tables` | Tableaux Markdown |

### Exemple d'Admonition

```markdown
!!! tip "Astuce"
    Utilisez `mise tasks` pour voir toutes les commandes.

!!! warning "Attention"
    Ne commitez jamais vos credentials AWS !

!!! danger "Danger"
    `terraform destroy` est irréversible !
```

## 🐹 Go (pour Terratest)

### Version

```bash
go version
# go version go1.25.6 linux/amd64
```

### Configuration

```bash
# Variables d'environnement
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin
```

### Modules Go

```bash
# Initialiser un module
go mod init github.com/fredmzl/projet5/tests

# Télécharger les dépendances
go mod download

# Nettoyer les dépendances
go mod tidy

# Vérifier les dépendances
go mod verify
```

## 🔧 Tâches Mise Personnalisées

### Structure des Tâches

```
.mise/tasks/
├── setup                # Configuration initiale
├── doc/
│   ├── start           # Démarrer MkDocs
│   ├── stop            # Arrêter MkDocs
│   └── restart         # Redémarrer MkDocs
└── tf/
    ├── prepare         # Préparer Terraform
    ├── fmt             # Formater
    ├── lint            # TFLint
    ├── scan            # TFSec
    ├── test            # Terratest
    └── checkall        # Tout vérifier
```

### Exemple de Tâche : tf/checkall

```bash
#!/usr/bin/env bash
#MISE description="Running all tf checks: fmt, lint, scan, test"

set -e

cd "$MISE_CONFIG_ROOT" || exit 1

echo "Lauching all checks..."
mise tf:fmt
terraform validate
mise tf:lint
mise tf:scan
echo "✓ All checks completed successfully."
```

### Variables Disponibles

| Variable | Description |
|----------|-------------|
| `$MISE_CONFIG_ROOT` | Racine du projet |
| `$MISE_TASK_NAME` | Nom de la tâche courante |
| `$TF_WORKSPACE` | Workspace Terraform |

## 📊 Récapitulatif

| Outil | Version | Rôle | Commande |
|-------|---------|------|----------|
| **Mise** | Latest | Gestionnaire d'outils | `mise install` |
| **Terraform** | 1.14.3 | Infrastructure as Code | `terraform apply` |
| **TFLint** | 0.60.0 | Linting | `mise run tf:lint` |
| **TFSec** | 1.28.14 | Sécurité | `mise run tf:scan` |
| **Terratest** | 0.48.1 | Tests | `mise run tf:test` |
| **Pre-commit** | 4.5.1 | Hooks Git | `pre-commit run` |
| **AWS CLI** | 2.33.0 | AWS management | `aws ec2 describe-instances` |
| **MkDocs** | 1.6.1 | Documentation | `mise run doc:start` |
| **Go** | 1.25.6 | Tests | `go test` |

## 💡 Best Practices

### Versions

- ✅ Toujours fixer les versions dans `.mise/config.toml`
- ✅ Tester les mises à jour dans une branche séparée
- ✅ Documenter les changements de version

### Configuration

- ✅ Centraliser la config dans `.mise/` et fichiers dédiés
- ✅ Utiliser des variables d'environnement pour les secrets
- ✅ Ne jamais commiter `.env.secrets`

### Automatisation

- ✅ Utiliser `mise run tf:checkall` avant chaque commit
- ✅ Activer les pre-commit hooks
- ✅ Documenter les nouvelles tâches mise
