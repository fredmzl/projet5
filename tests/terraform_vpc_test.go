package test

import (
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	"github.com/stretchr/testify/assert"
)

func TestTerraformVPCCreation(t *testing.T) {
	t.Parallel()

	// Options Terraform
	terraformOptions := terraform.WithDefaultRetryableErrors(t, &terraform.Options{
		// Chemin vers le code Terraform
		TerraformDir: "../",

		// Variables à passer
		Vars: map[string]interface{}{
			// Ajouter vos variables ici si nécessaire
		},

		// Empêcher l'apply automatique (pour tests plus rapides)
		// NoColor: true,
	})

	// Nettoyer les ressources à la fin du test
	defer terraform.Destroy(t, terraformOptions)

	// Exécuter terraform init et plan
	terraform.InitAndPlan(t, terraformOptions)

	// Vérifier que le plan ne contient pas d'erreurs
	planStruct := terraform.InitAndPlanAndShowWithStruct(t, terraformOptions)
	
	// Assertions basiques
	assert.NotNil(t, planStruct)
	
	// Vérifier qu'il y a des ressources à créer
	assert.Greater(t, len(planStruct.ResourceChangesMap), 0, "Le plan devrait créer des ressources")
}

func TestTerraformValidate(t *testing.T) {
	t.Parallel()

	terraformOptions := &terraform.Options{
		TerraformDir: "../",
	}

	// Valider la syntaxe Terraform
	terraform.Init(t, terraformOptions)
	terraform.Validate(t, terraformOptions)
}
