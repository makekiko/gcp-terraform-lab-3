terraform {
  backend "gcs" {
    bucket = "tf-state-lab3-kovalchuk-mykhailo-08"
    prefix = "env/dev/var-08"
  }
}