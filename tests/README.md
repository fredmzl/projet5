# Tests Terratest

Ce dossier contient les tests d'infrastructure avec Terratest.

## Prérequis

- Go 1.21+
- Credentials AWS configurés

## Structure des tests

- `terraform_vpc_test.go` : Tests pour la création du VPC

## Exécution des tests

```bash
# Installer les dépendances
cd tests
go mod download

# Exécuter tous les tests
go test -v -timeout 30m

# Exécuter un test spécifique
go test -v -run TestTerraformValidate -timeout 5m

# Exécuter les tests en parallèle
go test -v -parallel 10 -timeout 60m
```

## Bonnes pratiques

1. Utiliser `t.Parallel()` pour les tests qui peuvent s'exécuter en parallèle
2. Toujours faire le cleanup avec `defer terraform.Destroy()`
3. Utiliser des timeouts appropriés (minimum 30 minutes pour les tests d'infrastructure)
4. Tester d'abord avec `terraform.InitAndPlan()` avant de faire un apply complet

## Tests recommandés

- ✅ Validation de la syntaxe (`terraform validate`)
- ✅ Vérification du plan (`terraform plan`)
- 🔄 Tests d'apply/destroy (optionnels, plus lents)
- 🔄 Tests de connectivité (ping, curl, etc.)
