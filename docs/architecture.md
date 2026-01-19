# 🏗️ Architecture du Projet

Documentation complète de l'architecture de l'infrastructure AWS déployée.

## 📊 Vue d'Ensemble

### Diagramme d'Infrastructure

```mermaid
graph TB
    subgraph "AWS Cloud - Region eu-west-3"
        subgraph "VPC 10.0.0.0/16"
            IGW[Internet Gateway]
            RT[Route Table Public]
            
            subgraph "AZ eu-west-3a"
                SN1[Public Subnet 1<br/>10.0.1.0/24]
                EC2[EC2 Instance<br/>Ubuntu 22.04<br/>t3.micro]
            end
            
            subgraph "AZ eu-west-3b"
                SN2[Public Subnet 2<br/>10.0.2.0/24]
            end
            
            SG[Security Group<br/>SSH: 22]
        end
        
        S3[S3 Bucket<br/>Terraform State]
    end
    
    User[👤 Utilisateur]
    
    User -->|SSH:22| IGW
    IGW --> RT
    RT --> SN1
    RT --> SN2
    SN1 --> EC2
    SG --> EC2
    EC2 -->|Encrypted| EBS[EBS Volume<br/>20 GB gp3]
    
    TF[Terraform] -.->|State| S3
```

## 🏛️ Architecture Modulaire

### Structure des Modules

```
projet/
├── main.tf                    # Orchestration principale
├── variables.tf               # Variables globales
├── outputs.tf                 # Outputs du projet
└── tf-modules/
    ├── network/               # Module réseau
    │   ├── main.tf           # VPC, subnets, IGW, routes
    │   ├── variables.tf      # Variables du module
    │   └── outputs.tf        # VPC ID, subnet IDs
    └── compute/               # Module compute
        ├── main.tf           # EC2, SG, key pair
        ├── variables.tf      # Variables du module
        └── outputs.tf        # Instance IP, ID
```

### Flux de Données

```mermaid
graph LR
    V[variables.tf] --> M[main.tf]
    M --> N[Module Network]
    M --> C[Module Compute]
    N -->|vpc_id, subnet_id| C
    N --> O[outputs.tf]
    C --> O
```

## 🌐 Module Network

### Responsabilités

- Création du VPC
- Configuration des sous-réseaux publics multi-AZ
- Configuration de l'Internet Gateway
- Configuration des tables de routage

### Ressources Créées

| Ressource | Type | Configuration |
|-----------|------|---------------|
| VPC | `aws_vpc` | CIDR: 10.0.0.0/16 |
| Subnet Public 1 | `aws_subnet` | CIDR: 10.0.1.0/24, AZ: eu-west-3a |
| Subnet Public 2 | `aws_subnet` | CIDR: 10.0.2.0/24, AZ: eu-west-3b |
| Internet Gateway | `aws_internet_gateway` | Attaché au VPC |
| Route Table | `aws_route_table` | Route 0.0.0.0/0 → IGW |
| Route Associations | `aws_route_table_association` | 2 associations (1 par subnet) |

### Variables d'Entrée

```terraform
variable "name_prefix" {
  description = "Préfixe pour nommer les ressources"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR du VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "common_tags" {
  description = "Tags communs à appliquer"
  type        = map(string)
}
```

### Outputs

```terraform
output "vpc_id" {
  description = "ID du VPC créé"
  value       = aws_vpc.main_vpc.id
}

output "public_subnet_id_1" {
  description = "ID du subnet public 1"
  value       = aws_subnet.public[0].id
}

output "public_subnet_id_2" {
  description = "ID du subnet public 2"
  value       = aws_subnet.public[1].id
}
```

### Calcul des Subnets

```terraform
# Calcul dynamique des CIDR blocks
cidrsubnet(var.vpc_cidr, 8, count.index + 1)

# Résultat :
# count.index = 0 → 10.0.1.0/24
# count.index = 1 → 10.0.2.0/24
```

## 💻 Module Compute

### Responsabilités

- Création de la clé SSH
- Configuration du Security Group
- Déploiement de l'instance EC2
- Configuration du volume EBS

### Ressources Créées

| Ressource | Type | Configuration |
|-----------|------|---------------|
| Key Pair | `aws_key_pair` | ED25519, générée localement |
| Security Group | `aws_security_group` | Ingress SSH, Egress All |
| EC2 Instance | `aws_instance` | t3.micro, Ubuntu 22.04 |
| EBS Volume | Intégré | 20 GB gp3, chiffré |

### Security Group - Règles

#### Ingress (Entrée)

```terraform
ingress {
  description = "Allow SSH from specific IP"
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks = [var.ingress_allow_cidr]  # Votre IP uniquement
}
```

#### Egress (Sortie)

```terraform
egress {
  description = "Allow all outbound traffic"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  cidr_blocks = ["0.0.0.0/0"]
}
```

### Configuration EC2

```terraform
resource "aws_instance" "web_server" {
  ami           = var.ami_id          # Ubuntu 22.04 LTS
  instance_type = var.instance_type   # t3.micro
  
  # Réseau
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.default_sg.id]
  
  # Clé SSH
  key_name = aws_key_pair.deployer_key.key_name
  
  # Volume racine chiffré
  root_block_device {
    encrypted   = true
    volume_size = 20
    volume_type = "gp3"
  }
  
  # Sécurité : IMDSv2
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"  # Force IMDSv2
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }
}
```

### Variables d'Entrée

```terraform
variable "name_prefix" {
  description = "Préfixe pour nommer les ressources"
  type        = string
}

variable "ssh_key_file" {
  description = "Chemin vers la clé publique SSH"
  type        = string
}

variable "ami_id" {
  description = "AMI Ubuntu à utiliser"
  type        = string
}

variable "instance_type" {
  description = "Type d'instance EC2"
  type        = string
  default     = "t3.micro"
}

variable "vpc_id" {
  description = "ID du VPC"
  type        = string
}

variable "subnet_id" {
  description = "ID du subnet"
  type        = string
}

variable "ingress_allow_cidr" {
  description = "CIDR autorisé pour SSH"
  type        = string
}

variable "common_tags" {
  description = "Tags communs"
  type        = map(string)
}
```

### Outputs

```terraform
output "public_ip" {
  description = "IP publique de l'instance"
  value       = aws_instance.web_server.public_ip
}

output "instance_id" {
  description = "ID de l'instance"
  value       = aws_instance.web_server.id
}
```

## 🔄 Orchestration Principale

### main.tf - Locals

```terraform
locals {
  name_prefix = "${var.project}-${var.environment}"
  
  common_tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    ManagedBy   = "Terraform"
  }
}
```

### Data Sources

```terraform
# Récupération de l'AMI Ubuntu la plus récente
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]  # Canonical
  
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}
```

### Appel des Modules

```terraform
# Module Network
module "network" {
  source      = "./tf-modules/network"
  name_prefix = local.name_prefix
  vpc_cidr    = "10.0.0.0/16"
  common_tags = local.common_tags
}

# Module Compute
module "compute" {
  source             = "./tf-modules/compute"
  name_prefix        = local.name_prefix
  ssh_key_file       = "${path.module}/.ssh/default.key.pub"
  ami_id             = data.aws_ami.ubuntu.id
  instance_type      = "t3.micro"
  vpc_id             = module.network.vpc_id
  subnet_id          = module.network.public_subnet_id_1
  ingress_allow_cidr = var.my_public_ip
  egress_allow_cidr  = "0.0.0.0/0"
  common_tags        = local.common_tags
}
```

## 🔐 Configuration Backend

### Backend S3

```terraform
terraform {
  backend "s3" {
    bucket       = "oc-tf-state-bucket"
    key          = "oc/p5/ex1/terraform.tfstate"
    region       = "eu-west-3"
    use_lockfile = true
    encrypt      = true
  }
}
```

### Avantages du Backend S3

- ✅ **State distant** : Partageable entre équipes
- ✅ **Versioning** : Historique des changements
- ✅ **Chiffrement** : State chiffré at rest
- ✅ **Locking** : Prévient les modifications concurrentes

## 📊 Flux de Déploiement

```mermaid
sequenceDiagram
    participant U as Utilisateur
    participant T as Terraform
    participant N as Module Network
    participant C as Module Compute
    participant A as AWS
    
    U->>T: terraform apply
    T->>N: Créer Network
    N->>A: Créer VPC
    A-->>N: VPC ID
    N->>A: Créer Subnets
    A-->>N: Subnet IDs
    N->>A: Créer IGW + Routes
    N-->>T: Outputs Network
    
    T->>C: Créer Compute
    C->>A: Créer Key Pair
    C->>A: Créer Security Group
    C->>A: Créer EC2 Instance
    A-->>C: Instance ID + IP
    C-->>T: Outputs Compute
    
    T-->>U: Instance IP + SSH command
```

## 🏷️ Système de Tags

### Tags Communs

Appliqués à toutes les ressources :

```terraform
{
  Project     = "oc-p5-ex1"
  Environment = "dev"
  Owner       = "oc-student"
  ManagedBy   = "Terraform"
}
```

### Tags Spécifiques

Ajoutés par ressource via `merge()` :

```terraform
tags = merge(var.common_tags, {
  Name = "${local.name_prefix}-vpc"
  Type = "Network"
})
```

## 🔒 Considérations de Sécurité

### Network Layer

- ✅ Subnets publics uniquement pour les besoins de l'exercice
- ✅ Pas de subnets privés (architecture simplifiée)
- ✅ Security Group restrictif

### Compute Layer

- ✅ IMDSv2 forcé (metadata security)
- ✅ Volume EBS chiffré
- ✅ SSH uniquement depuis IP spécifique
- ✅ Pas d'IP publique elastic (coût réduit)

### State Management

- ✅ State chiffré dans S3
- ✅ Locking activé
- ✅ Versioning S3 recommandé

## 📈 Évolutions Possibles

### Court Terme

- Ajouter un Elastic IP pour IP fixe
- Configurer CloudWatch logs
- Ajouter des alarmes CloudWatch

### Moyen Terme

- Ajouter des subnets privés
- Implémenter un NAT Gateway
- Load Balancer pour haute disponibilité
- Auto Scaling Group

### Long Terme

- Multi-région
- Disaster Recovery
- Infrastructure as a Service complète
- CI/CD intégré

## 📐 Dimensionnement

### Capacités Actuelles

| Ressource | Capacité | Notes |
|-----------|----------|-------|
| VPC | /16 | 65 536 adresses IP |
| Subnet Public 1 | /24 | 256 adresses IP |
| Subnet Public 2 | /24 | 256 adresses IP |
| Instance | t3.micro | 2 vCPU, 1 GB RAM |
| Volume | 20 GB | gp3, 3000 IOPS |

### Limites AWS (Free Tier)

- ✅ 750h/mois d'instance t2.micro/t3.micro
- ✅ 30 GB de stockage EBS
- ✅ 2 millions de requêtes Lambda
- ❌ t3.micro peut dépasser le free tier selon la région

## 🌍 Régions et Disponibilité

### Région Actuelle

- **Région** : eu-west-3 (Paris)
- **Zones de Disponibilité** : 3 disponibles
- **Zones Utilisées** : 2 (eu-west-3a, eu-west-3b)

### Multi-AZ

L'infrastructure est déployée sur 2 AZ pour :
- ✅ Redondance
- ✅ Haute disponibilité (future)
- ✅ Meilleures pratiques AWS
