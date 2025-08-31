module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "jenkins-vpc"
  cidr = var.vpc_cidr

  azs = data.aws_availability_zones.azs.names

  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_dns_hostnames = true
  enable_nat_gateway   = true
  single_nat_gateway   = true

  tags = {
    "kubernetes.io/cluster/my-eks-cluster" = "shared"
  }

  public_subnet_tags = {
    "kubernetes.io/cluster/my-eks-cluster" = "shared"
    "kubernetes.io/role/elb"               = 1
  }

  private_subnet_tags = {
    "kubernetes.io/cluster/my-eks-cluster" = "shared"
    "kubernetes.io/role/internal-elb"      = 1
  }
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = "my-eks-cluster"        # Tuo nome cluster
  kubernetes_version = "1.31"                 # Versione supportata (1.33 non esiste)

  # Accesso pubblico endpoint
  endpoint_public_access = true

  # Permetti accesso amministratore automatico
  enable_cluster_creator_admin_permissions = true

  # Configurazione compute (nuovo formato v21)
  compute_config = {
    enabled    = true
    node_pools = ["general-purpose"]
  }

  # Le tue configurazioni VPC
  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnets

  # I tuoi tag
  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}