contract_version = "0.16.0"
project          = "guitar-knowledge-base"

deployment "publish" {
  inputs = { directory = "site" }
}

resource "web" {
  uses        = "public-static-site"
  environment = "prod"
}
