locals {
  prometheus_json_data = jsonencode({
    httpMethod     = "POST"
    prometheusType = "Prometheus"
  })

  # Jobs on the main Prometheus that are blackbox probes (probe_success). Every
  # other job there is a scraped target (up). Keep in sync with prom-docker.
  probe_jobs = "adguard|adguard_dns|jellyfin|mealie|vaultwarden|wgdashboard|truenas|truenas_nfs"

  # Each rule alerts once per series (job and instance) when the value is below 1.
  service_rules = {
    target_down = {
      name           = "Target down"
      datasource_uid = grafana_data_source.prometheus.uid
      expr           = "up{job!~\"${local.probe_jobs}\"}"
    }
    probe_failed = {
      name           = "Probe failed"
      datasource_uid = grafana_data_source.prometheus.uid
      expr           = "probe_success{job=~\"${local.probe_jobs}\"}"
    }
    target_down_nc = {
      name           = "Target down (prometheus-nc)"
      datasource_uid = grafana_data_source.prometheus_nc.uid
      expr           = "up"
    }
  }
}
