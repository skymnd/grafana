variable "grafana_url" {
  description = "The URL of the Grafana instance"
  type        = string
  sensitive   = true
}

variable "grafana_token" {
  description = "Service account token for Grafana (Admin role)"
  type        = string
  sensitive   = true
}

variable "prometheus_url" {
  description = "URL of the main Prometheus, as reachable from the Grafana container"
  type        = string
  sensitive   = true
}

variable "prometheus_nc_url" {
  description = "URL of the Nextcloud Prometheus, as reachable from the Grafana container"
  type        = string
  sensitive   = true
}

variable "ntfy_url" {
  description = "ntfy topic URL for alerts, e.g. https://ntfy.example.com/grafana-outages"
  type        = string
  sensitive   = true
}

variable "ntfy_token" {
  description = "ntfy access token for the grafana user (write-only on the topic)"
  type        = string
  sensitive   = true
}

variable "alert_for" {
  description = "How long a service must be down before an alert fires"
  type        = string
  default     = "15m"
}
