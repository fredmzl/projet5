terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket       = "oc-tf-state-bucket" # REPLACE WITH YOUR BUCKET NAME
    key          = "oc/p5/ex1/terraform.tfstate"
    region       = "eu-west-3"
    use_lockfile = true
    encrypt      = true
  }

  required_version = ">= 1.14.0"
}

provider "aws" {
  region = "eu-west-3"
}