# 🔄 Workflow de Développement

Guide complet du processus de développement avec Terraform et les bonnes pratiques DevOps.

## 🎯 Workflow Complet

```mermaid
graph TD
    A[📝 Modifier Code] --> B[🎨 Format]
    B --> C[✅ Vérifications]
    C --> D{Checks OK?}
    D -->|Non| A
    D -->|Oui| E[📋 Plan]
    E --> F{Plan OK?}
    F -->|Non| A
    F -->|Oui| G[🚀 Apply]
    G --> H[🧪 Tests]
    H --> I{Tests OK?}
    I -->|Non| J[⏮️ Rollback]
    I -->|Oui| K[💾 Commit]
    J --> A
    K --> L[📤 Push]
```

## 🚀 Workflow Standard

### 1. Préparation Initiale (Une Fois)

```bash
# Clone du projet
git clone https://github.com/fredmzl/projet5.git
cd projet5/p5-ex1

# Installation des outils
mise install

# Configuration du projet
mise run setup

# Configuration AWS
aws configure

# Préparation Terraform
mise run tf:prepare
```

### 2. Développement Quotidien

#### A. Créer une Branche

```bash
# Créer une branche de feature
git checkout -b feature/nouvelle-fonctionnalite

# Ou pour un fix
git checkout -b fix/correction-bug
```

#### B. Modifier le Code

```bash
# Éditer les fichiers Terraform
vim main.tf
vim tf-modules/compute/main.tf

# Éditer les variables si nécessaire
vim variables.tf
vim terraform.tfvars
```

#### C. Formater et Vérifier

```bash
# Formater le code
mise run tf:fmt

# Valider la syntaxe
terraform validate

# Lancer toutes les vérifications
mise run tf:checkall

# Si erreurs, corriger et recommencer
```

#### D. Planifier

```bash
# Créer un plan
terraform plan

# Sauvegarder le plan (optionnel)
terraform plan -out=tfplan

# Examiner le plan en détail
terraform show tfplan
```

#### E. Appliquer

```bash
# Appliquer les changements
terraform apply

# Ou appliquer le plan sauvegardé
terraform apply tfplan

# Vérifier les outputs
terraform output
```

#### F. Tester

```bash
# Tests manuels : se connecter à l'instance
ssh -i .ssh/default.key ubuntu@$(terraform output -raw instance_public_ip)

# Tests automatisés (optionnel)
mise run tf:test
```

#### G. Commit et Push

```bash
# Ajouter les fichiers
git add .

# Commit avec message conventionnel
git commit -m "feat: ajout de la configuration XYZ"

# Push vers GitHub
git push origin feature/nouvelle-fonctionnalite
```

### 3. Code Review et Merge

```bash
# Créer une Pull Request sur GitHub
# Attendre la review
# Merger après validation

# Revenir sur main et pull
git checkout main
git pull origin main

# Nettoyer la branche locale
git branch -d feature/nouvelle-fonctionnalite
```

## 📋 Workflows par Scénario

### Scénario 1 : Ajout d'une Nouvelle Ressource

```bash
# 1. Créer une branche
git checkout -b feature/add-s3-bucket

# 2. Ajouter la ressource dans un module ou main.tf
cat >> main.tf << EOF
resource "aws_s3_bucket" "data" {
  bucket = "\${local.name_prefix}-data"
  
  tags = local.common_tags
}
EOF

# 3. Vérifier
mise run tf:fmt
mise run tf:checkall

# 4. Planifier
terraform plan

# 5. Appliquer
terraform apply

# 6. Commit
git add main.tf
git commit -m "feat: add S3 bucket for data storage"
git push origin feature/add-s3-bucket
```

### Scénario 2 : Modifier une Ressource Existante

```bash
# 1. Branche
git checkout -b fix/increase-instance-size

# 2. Modifier le code
vim main.tf
# Changer : instance_type = "t3.small"

# 3. Vérifications
mise run tf:checkall

# 4. Plan pour voir les changements
terraform plan
# ⚠️ Vérifier l'impact (instance recreate vs update)

# 5. Si OK, appliquer
terraform apply

# 6. Vérifier que l'instance est accessible
terraform output ssh_connection
ssh -i .ssh/default.key ubuntu@IP

# 7. Commit
git add main.tf
git commit -m "fix: increase instance size to t3.small"
git push origin fix/increase-instance-size
```

### Scénario 3 : Correction d'un Problème de Sécurité

```bash
# 1. TFSec détecte un problème
mise run tf:scan
# Erreur : aws-ec2-enforce-http-token-imds

# 2. Créer une branche
git checkout -b security/enforce-imdsv2

# 3. Corriger le code
vim tf-modules/compute/main.tf
# Ajouter metadata_options avec http_tokens = "required"

# 4. Vérifier la correction
mise run tf:scan
# ✓ Plus d'erreur

# 5. Planifier et appliquer
terraform plan
terraform apply

# 6. Commit
git add tf-modules/compute/main.tf
git commit -m "security: enforce IMDSv2 on EC2 instance"
git push origin security/enforce-imdsv2
```

### Scénario 4 : Mise à Jour d'un Module

```bash
# 1. Branche
git checkout -b refactor/update-network-module

# 2. Modifier le module
vim tf-modules/network/main.tf
vim tf-modules/network/variables.tf

# 3. Vérifier l'impact dans main.tf
terraform plan

# 4. Si OK, tester
mise run tf:checkall
terraform apply

# 5. Commit
git add tf-modules/network/
git commit -m "refactor: improve network module with custom CIDR"
git push origin refactor/update-network-module
```

### Scénario 5 : Rollback d'un Déploiement

```bash
# 1. Si problème après apply
terraform apply
# Erreur ou comportement inattendu

# 2. Revenir à l'état précédent
git log --oneline
git revert HEAD

# 3. Réappliquer l'ancien état
terraform plan
terraform apply

# 4. Ou restore depuis backup S3
aws s3 cp s3://oc-tf-state-bucket/oc/p5/ex1/terraform.tfstate.backup .
terraform state push terraform.tfstate.backup
```

## 🎨 Conventional Commits

### Format

```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

### Types de Commits

| Type | Description | Exemple |
|------|-------------|---------|
| `feat` | Nouvelle fonctionnalité | `feat: add S3 bucket for logs` |
| `fix` | Correction de bug | `fix: correct security group rules` |
| `docs` | Documentation | `docs: update README with new commands` |
| `style` | Formatage | `style: format all terraform files` |
| `refactor` | Refactoring | `refactor: split compute module` |
| `test` | Tests | `test: add terratest for VPC` |
| `chore` | Maintenance | `chore: update terraform to 1.14.3` |
| `security` | Sécurité | `security: enable encryption on EBS` |
| `perf` | Performance | `perf: optimize subnet calculations` |

### Exemples

```bash
# Feature
git commit -m "feat: add CloudWatch alarms for EC2"
git commit -m "feat(network): add private subnets"

# Fix
git commit -m "fix: correct subnet CIDR overlap"
git commit -m "fix(compute): resolve SSH key permissions"

# Documentation
git commit -m "docs: add architecture diagram"

# Sécurité avec breaking change
git commit -m "security!: remove public access to instances

BREAKING CHANGE: Instances no longer have public IPs"
```

## ✅ Checklist Avant Commit

```markdown
- [ ] Code formaté (`mise run tf:fmt`)
- [ ] Validation réussie (`terraform validate`)
- [ ] TFLint passé (`mise run tf:lint`)
- [ ] TFSec passé (`mise run tf:scan`)
- [ ] Plan vérifié (`terraform plan`)
- [ ] Apply réussi (`terraform apply`)
- [ ] Outputs testés (`terraform output`)
- [ ] Documentation mise à jour
- [ ] Message de commit conventionnel
- [ ] Pre-commit hooks passés
```

## 🔄 Cycle de Vie d'une Feature

### Phase 1 : Développement

```bash
# Jour 1 : Setup
git checkout -b feature/load-balancer
mise run tf:prepare

# Jour 2-3 : Développement
vim main.tf
mise run tf:checkall
terraform plan

# Jour 4 : Tests
terraform apply
mise run tf:test
```

### Phase 2 : Review

```bash
# Jour 5 : Préparation PR
git push origin feature/load-balancer
# Créer PR sur GitHub

# Jour 6-7 : Review et corrections
# Corrections selon feedback
git add .
git commit -m "fix: address review comments"
git push origin feature/load-balancer
```

### Phase 3 : Déploiement

```bash
# Jour 8 : Merge
# Merge de la PR par reviewer
git checkout main
git pull origin main

# Jour 9 : Déploiement production
terraform workspace select prod
terraform plan
terraform apply
```

## 🎯 Bonnes Pratiques

### Git

- ✅ **Branches courtes** : Max 3-5 jours
- ✅ **Commits atomiques** : 1 commit = 1 changement logique
- ✅ **Messages clairs** : Utiliser conventional commits
- ✅ **Pull régulier** : `git pull origin main` quotidiennement
- ❌ **Pas de force push** : Jamais sur main

### Terraform

- ✅ **Plan avant apply** : Toujours vérifier le plan
- ✅ **State backup** : S3 versioning activé
- ✅ **Workspaces** : 1 workspace = 1 environnement
- ✅ **Modules** : Réutilisables et testables
- ❌ **Pas de modifications manuelles** : Tout via Terraform

### Tests

- ✅ **Tests locaux** : Avant chaque commit
- ✅ **Plan tests** : Gratuit, rapide
- ⚠️ **Apply tests** : Coûteux, occasionnellement
- ✅ **Tests manuels** : SSH, vérifier les services

### Documentation

- ✅ **README à jour** : Avec chaque changement majeur
- ✅ **Comments** : Dans le code pour logique complexe
- ✅ **Outputs** : Documenter l'utilisation
- ✅ **Variables** : Description obligatoire

## 🛡️ Gestion des Erreurs

### Erreur lors de Plan

```bash
# Erreur détectée
terraform plan
# Error: ...

# 1. Lire l'erreur complètement
# 2. Corriger le code
# 3. Vérifier la syntaxe
terraform validate

# 4. Re-planifier
terraform plan
```

### Erreur lors d'Apply

```bash
# Apply échoue
terraform apply
# Error: ...

# 1. Ne pas paniquer, Terraform est idempotent
# 2. Vérifier l'état
terraform show

# 3. Si ressource partiellement créée
terraform state list
terraform state show RESOURCE

# 4. Options
# a) Corriger et re-appliquer
terraform apply

# b) Supprimer la ressource problématique
terraform state rm RESOURCE

# c) Import si existe dans AWS
terraform import RESOURCE AWS_ID
```

### Conflit de State

```bash
# Erreur : state lock
# Error: acquiring state lock

# 1. Vérifier qui a le lock
aws s3 ls s3://bucket/.terraform.lock

# 2. Si process mort, forcer
terraform force-unlock LOCK_ID

# 3. Sinon, attendre la fin de l'autre opération
```

## 📊 Métriques et Monitoring

### Temps de Développement Typique

| Tâche | Durée |
|-------|-------|
| Format + Validate | 10 sec |
| TFLint | 30 sec |
| TFSec | 1 min |
| Terraform Plan | 1-2 min |
| Terraform Apply | 3-5 min |
| Tests Terratest | 10-30 min |

### Fréquence des Tâches

| Tâche | Fréquence |
|-------|-----------|
| `tf:checkall` | À chaque modification |
| `terraform plan` | Avant chaque apply |
| `terraform apply` | 1-5 fois/jour |
| `tf:test` | 1 fois/semaine |
| `git commit` | 3-10 fois/jour |
| `git push` | 1-3 fois/jour |

## 🎓 Formation Continue

### Ressources

- [Terraform Registry](https://registry.terraform.io/)
- [AWS Terraform Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Terratest Documentation](https://terratest.gruntwork.io/)
- [Conventional Commits](https://www.conventionalcommits.org/)

### Progression

1. **Débutant** : Suivre le workflow standard
2. **Intermédiaire** : Créer des modules réutilisables
3. **Avancé** : Optimiser le state, modules complexes
4. **Expert** : CI/CD, multi-cloud, security scanning
