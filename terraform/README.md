# Grafana Terraform Configuration

This directory contains Terraform configuration for managing Grafana
as code. It uses the
[grafana/grafana](https://registry.terraform.io/providers/grafana/grafana/latest)
Terraform provider.

## What it manages

- **Datasources** - `prometheus` (default) and `prometheus-nc` (the Nextcloud
  Prometheus), with UIDs equal to their names. Dashboards and alert rules refer
  to these UIDs.
- **Dashboards** - every JSON file in `../dashboards/` (General folder) and
  `../dashboards/crowdsec/` (`crowdsec` folder). Git is the source of truth, and
  `overwrite = true` replaces whatever is in Grafana.
- **Alerting** - an `ntfy` webhook contact point, the default notification
  policy, and the `Services` alert rule group in the `alerts` folder.

### Alert rules

Each rule fires per series (`job` and `instance`) when the value is below 1 for
`alert_for` (default 15 minutes).

| Rule | Datasource | Query |
| ---- | ---------- | ----- |
| Target down | `prometheus` | `up` for every job that is not a blackbox probe |
| Probe failed | `prometheus` | `probe_success` for the blackbox jobs |
| Target down (prometheus-nc) | `prometheus-nc` | `up` |

The blackbox job list is `probe_jobs` in `locals.tf`. Add a new probe job there
and in `prom-docker/prometheus.yml`. If a datasource is unreachable the rule
goes to Alerting, so an unreachable Prometheus also notifies. Grafana cannot
alert on itself being down.

Alerts are grouped by `alertname` and `instance`, repeat every 4 hours, and send
a resolved notification.

## Getting started

1. Copy the example tfvars file and fill in your values:

   ```sh
   cp terraform.tfvars.example terraform.tfvars
   ```

2. Initialise Terraform with the backend config:

   ```sh
   terraform init -backend-config=backend.conf
   ```

3. Review and apply:

   ```sh
   terraform plan
   terraform apply
   ```

## File structure

| File                       | Purpose                                           |
| -------------------------- | ------------------------------------------------- |
| `versions.tf`              | Terraform and provider versions, S3 backend       |
| `provider.tf`              | Grafana provider configuration                    |
| `variables.tf`             | Input variable definitions                        |
| `datasources.tf`           | Prometheus datasources                            |
| `dashboards.tf`            | `crowdsec` folder and dashboards from JSON        |
| `alerting.tf`              | Contact point, notification policy, alert rules   |
| `locals.tf`                | Alert rule definitions and the probe job list     |
| `backend.conf`             | S3 backend configuration (not committed)          |
| `terraform.tfvars.example` | Example variable values                           |

## Notes

`grafana_contact_point` and `grafana_notification_policy` are deprecated in the
provider because the legacy provisioning API they use is removed in Grafana 14.
Their replacements, `grafana_apps_notifications_receiver_v1beta1` and
`grafana_apps_notifications_routingtree_v1beta1`, need Grafana 13.4.0 or later
(earlier versions reject the request with "metadata.name should be empty").
Switch to them after upgrading Grafana to 13.4 and before upgrading to 14.
