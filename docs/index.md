# 🚀 Projet 5 - Infrastructure AWS avec Terraform

Bienvenue dans la documentation complète du projet d'infrastructure AWS déployée avec Terraform et les meilleures pratiques DevOps.

## 📋 Vue d'ensemble

Ce projet déploie une infrastructure AWS production-ready comprenant :

- **VPC** avec sous-réseaux publics multi-AZ
- **Instance EC2** Ubuntu 22.04 avec sécurité renforcée
- **Modules Terraform** réutilisables (network & compute)
- **Tests automatisés** avec Terratest
- **Sécurité** avec TFSec et pre-commit hooks

## ⚡ Démarrage Rapide

```bash
# Installation complète
mise install && mise run setup

# Préparation Terraform
mise run tf:prepare

# Vérification complète
mise run tf:checkall

# Déploiement
terraform plan && terraform apply
```

## 📚 Documentation

| Section | Description |
|---------|-------------|
| [🎯 Guide de Démarrage](guide-demarrage.md) | Installation et configuration pas à pas |
| [⚡ Référence Commandes](reference-commandes.md) | Toutes les commandes disponibles |
| [🏗️ Architecture](architecture.md) | Description de l'infrastructure |
| [🛠️ Outils](outils.md) | Configuration et usage des outils |
| [🔄 Workflow](workflow.md) | Processus de développement |

## 🎯 Commandes Essentielles

```bash
# Vérifications et qualité
mise run tf:checkall   # ★ Tout vérifier (fmt + lint + scan)
mise run tf:fmt        # Formatter le code
mise run tf:lint       # Analyse avec TFLint
mise run tf:scan       # Sécurité avec TFSec
mise run tf:test       # Tests Terratest

# Documentation
mise run doc:start     # Démarrer le serveur de doc
mise tasks             # Voir toutes les tâches
```

## 🏗️ Architecture Déployée

```mermaid
graph TB
    VPC[VPC 10.0.0.0/16]
    IGW[Internet Gateway]
    RT[Route Table]
    SN1[Subnet Public 1<br/>AZ-A]
    SN2[Subnet Public 2<br/>AZ-B]
    SG[Security Group]
    EC2[EC2 Instance<br/>Ubuntu 22.04]
    
    VPC --> IGW
    VPC --> RT
    RT --> SN1
    RT --> SN2
    SN1 --> EC2
    SG --> EC2
    IGW -.-> EC2
```

## 🔒 Sécurité

- ✅ Volume EBS chiffré
- ✅ IMDSv2 forcé
- ✅ Security Group restrictif
- ✅ Backend S3 avec chiffrement
- ✅ Scan de sécurité avec TFSec
- ✅ Pre-commit hooks actifs

## 🛠️ Stack Technique

| Outil | Version | Usage |
|-------|---------|-------|
| Terraform | 1.14.3 | Infrastructure as Code |
| AWS CLI | 2.33.0 | Gestion AWS |
| TFLint | 0.60.0 | Linting Terraform |
| TFSec | 1.28.14 | Sécurité |
| Go | 1.25.6 | Tests Terratest |
| Pre-commit | 4.5.1 | Hooks Git |
| MkDocs | Latest | Documentation |
| Mise | Latest | Gestionnaire d'outils |

## 📊 Ressources Créées

- 1 VPC
- 2 Subnets publics (multi-AZ)
- 1 Internet Gateway
- 1 Route Table + associations
- 1 Security Group
- 1 Instance EC2 (t3.micro)
- 1 Key Pair SSH
- 1 Volume EBS chiffré (20 Go)
Pre-commit Hooks
      ↓
    Git Commit
```

## 🎓 Ressources

- [Terraform Documentation](https://www.terraform.io/docs)
- [TFLint](https://github.com/terraform-linters/tflint)
- [TFSec](https://aquasecurity.github.io/tfsec/)
- [Terratest](https://terratest.gruntwork.io/)
- [Mise](https://mise.jdx.dev/)

---
