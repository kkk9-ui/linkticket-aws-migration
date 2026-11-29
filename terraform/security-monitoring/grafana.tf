provider "grafana" {
  url  = "http://192.168.1.130:3000"
  auth = var.grafana_auth
}

variable "grafana_auth" {
  description = "Grafana API token"
  type        = string
  sensitive   = true
}

resource "grafana_dashboard" "linkticket" {
  config_json = file("${path.module}/linkticket-grafana-backup.json")
}
