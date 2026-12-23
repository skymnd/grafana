# grafana_contact_point is deprecated (removed with Grafana 14), but its
# replacement grafana_apps_notifications_receiver_v1beta1 needs Grafana 13.4+.
# Switch once Grafana is upgraded; see README.md.
resource "grafana_contact_point" "ntfy" {
  name = "ntfy"

  webhook {
    url                       = "${var.ntfy_url}?template=grafana"
    authorization_scheme      = "Bearer"
    authorization_credentials = var.ntfy_token
  }
}

# The notification policy is a singleton: this replaces the default policy.
resource "grafana_notification_policy" "default" {
  contact_point   = grafana_contact_point.ntfy.name
  group_by        = ["alertname", "instance"]
  repeat_interval = "4h"
}

resource "grafana_folder" "alerts" {
  title = "alerts"
}

resource "grafana_rule_group" "services" {
  name             = "Services"
  folder_uid       = grafana_folder.alerts.uid
  interval_seconds = 60

  dynamic "rule" {
    for_each = local.service_rules

    content {
      name           = rule.value.name
      condition      = "C"
      for            = var.alert_for
      no_data_state  = "OK"
      exec_err_state = "Alerting"

      labels = {
        severity = "critical"
      }

      annotations = {
        summary = "{{ $labels.job }} {{ $labels.instance }} is down"
      }

      data {
        ref_id         = "A"
        datasource_uid = rule.value.datasource_uid

        relative_time_range {
          from = 600
          to   = 0
        }

        model = jsonencode({
          refId         = "A"
          expr          = rule.value.expr
          instant       = true
          intervalMs    = 1000
          maxDataPoints = 43200
        })
      }

      data {
        ref_id         = "B"
        datasource_uid = "__expr__"

        relative_time_range {
          from = 600
          to   = 0
        }

        model = jsonencode({
          refId      = "B"
          type       = "reduce"
          expression = "A"
          reducer    = "last"
        })
      }

      data {
        ref_id         = "C"
        datasource_uid = "__expr__"

        relative_time_range {
          from = 600
          to   = 0
        }

        model = jsonencode({
          refId      = "C"
          type       = "threshold"
          expression = "B"
          conditions = [{
            evaluator = {
              type   = "lt"
              params = [1]
            }
          }]
        })
      }
    }
  }
}
