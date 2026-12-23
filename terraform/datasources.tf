# Dashboards and alert rules refer to these UIDs, so they must stay stable.
resource "grafana_data_source" "prometheus" {
  type       = "prometheus"
  name       = "prometheus"
  uid        = "prometheus"
  url        = var.prometheus_url
  is_default = true

  json_data_encoded = local.prometheus_json_data
}

resource "grafana_data_source" "prometheus_nc" {
  type = "prometheus"
  name = "prometheus-nc"
  uid  = "prometheus-nc"
  url  = var.prometheus_nc_url

  json_data_encoded = local.prometheus_json_data
}
