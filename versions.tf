terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  # נתחיל לוקאלי כדי לא לסבך; נעבור ל-S3 backend בשלב הבא
  backend "local" {}
}
