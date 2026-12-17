terraform {
  
  backend "s3" {
    bucket = "ashutoshh-tf-test-bucket"
    key = "jtb-remote/terraform.tfstate"
    encrypt = true
    # region = "ap-south-1"
    region = var.aws_region_name
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.75.0"
    }
  }
}

provider "aws" {
  # Configuration options
  region = var.aws_region_name
}