provider "truenas" {
  endpoint = "wss://truenas.nasenov.dev/api/current"
  username = "nasenov"
  api_key  = var.truenas_api_key
}
