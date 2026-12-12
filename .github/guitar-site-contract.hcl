# Non-production account and zone IDs for validating the public Guitar declaration.
contract_version = "0.16.0"
tooling_account  = "tooling"

environment "tooling" { kind = "tooling" }
environment "prod" {}

account "tooling" {
  environment    = environment.tooling
  aws_account_id = "111111111111"
}
account "jwall-production" {
  environment    = environment.prod
  aws_account_id = "222222222222"
}

infrastructure "site-bucket" {
  kind       = "s3-bucket"
  visibility = "private"
  on_removal = "retain"
}
infrastructure "public-static-site" {
  kind       = "static-site"
  origin     = { uses = "site-bucket" }
  on_removal = "retain"
}

pipeline "public-site" {
  workload       = "site-publish"
  project_inputs = ["directory"]
}
site "guitar-knowledge-base" {
  url = "https://guitar.jwall.engineering/"
  hosting = {
    resource       = "web"
    environment    = "prod"
    hosted_zone_id = "ZEXAMPLE123456789"
    error_page     = "404.html"
  }
}
application "publishing" {
  region                 = "us-east-1"
  supported_environments = [environment.prod]
  environments           = [account.jwall-production]
  projects = {
    guitar-knowledge-base = {
      environments = [environment.prod]
      repository   = "https://github.com/jwallace145/guitar-knowledge-base"
      deployments  = { publish = { pipeline = "public-site" } }
      site         = "guitar-knowledge-base"

      infrastructure_grants = {
        "s3-bucket" = {
          dependencies         = { "public-static-site" = ["site-bucket"] }
          environments         = [environment.prod]
          max_per_project      = 1
          allowed_names        = ["web"]
          approval_required_in = [environment.prod]
        }
        "static-site" = {
          infrastructure       = ["public-static-site"]
          environments         = [environment.prod]
          max_per_project      = 1
          allowed_names        = ["web"]
          approval_required_in = [environment.prod]
        }
      }
    }
  }
}
