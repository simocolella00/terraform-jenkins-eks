terraform {
  backend "s3" {
    bucket = "cicd-terraform-eks-simone"
    key = "eks/terraform.tfstate"
    region = "us-east-1"
  }
}