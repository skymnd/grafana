# Git is the source of truth. Changes made in the UI are overwritten on apply.
# Dashboards in ../dashboards/ go to the General folder, ../dashboards/crowdsec/
# goes to the crowdsec folder.
resource "grafana_folder" "crowdsec" {
  title = "Crowdsec"
}

resource "grafana_dashboard" "general" {
  for_each = fileset("${path.module}/../dashboards", "*.json")

  config_json = file("${path.module}/../dashboards/${each.value}")
  overwrite   = true

  depends_on = [
    grafana_data_source.prometheus,
    grafana_data_source.prometheus_nc,
  ]
}

resource "grafana_dashboard" "crowdsec" {
  for_each = fileset("${path.module}/../dashboards/crowdsec", "*.json")

  folder      = grafana_folder.crowdsec.uid
  config_json = file("${path.module}/../dashboards/crowdsec/${each.value}")
  overwrite   = true

  depends_on = [
    grafana_data_source.prometheus,
    grafana_data_source.prometheus_nc,
  ]
}
