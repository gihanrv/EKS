locals {
  state_bucket = get_env("TG_STATE_BUCKET")
  state_region = get_env("TG_STATE_REGION", "us-east-1")
}

remote_state {
  backend = "s3"

  config = {
    bucket       = local.state_bucket
    key          = "${path_relative_to_include()}/terraform.tfstate"
    region       = local.state_region
    encrypt      = true
    use_lockfile = true
  }
}
