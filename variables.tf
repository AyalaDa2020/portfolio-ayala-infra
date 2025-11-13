variable "aws_region" {
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  type        = string
  default     = "portfolio-ayala"
}

variable "vpc_cidr" {
  type        = string
  default     = "10.0.0.0/16"
}

data "aws_caller_identity" "current" {}

variable "admin_cidr" {
  type        = string
  description = "ה-IP הציבורי שלך עם /32"
  default     = "46.19.85.158/32"
}

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 20.0"

  cluster_name    = "${var.project_name}-eks"
  cluster_version = "1.30"

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  enable_irsa              = true

  cluster_endpoint_public_access  = true
  cluster_endpoint_private_access = true
  cluster_endpoint_public_access_cidrs = [
  var.admin_cidr,
  "0.0.0.0/0"
]

  access_entries = {
    local_admin = {
      principal_arn = data.aws_caller_identity.current.arn
      type          = "STANDARD"
      policy_associations = {
        cluster_admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }
  
    gha_cd = {
    principal_arn = var.github_actions_role_arn
    type          = "STANDARD"
    policy_associations = {
      cluster_admin = {
        policy_arn  = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
        access_scope = { type = "cluster" }
      }
    }
  }
}

  # קבוצת נודים אחת, שרת t3a.medium אחד להתחלה (אפשר להגדיל אח"כ)
  eks_managed_node_groups = {
    default = {
      instance_types = ["t3a.medium"]
      desired_size   = 1
      min_size       = 1
      max_size       = 3
    }
  }

  tags = {
    Project = var.project_name
    Managed = "terraform"
  }
}

variable "github_actions_role_arn" {
  type        = string
  description = "OIDC role ARN used by GitHub Actions (CD)"
}
