# Grafana in a homelab

This repo is my personal configuration for using grafana
on my homelab.
Grafana is an open-source visualisation and analytics software.
The
[grafana docs](https://grafana.com/docs/grafana/latest/fundamentals/)
are pretty good and can explain a bit more about what that
means.

## Environment Variables

I've set up the environment variables to configure grafana with
SSO via Authentik.

## Terraform

Datasources, dashboards, and alerting are managed with Terraform in
[`terraform/`](terraform/README.md). The dashboard JSON in `dashboards/` is the
source of truth, so changes made in the Grafana UI are overwritten on the next
`terraform apply`.

## Dashboards

Dashboards live in `dashboards/<title>.json`, and the Crowdsec ones in
`dashboards/crowdsec/`. To change a dashboard:

1. Edit it in the Grafana UI.
2. Export it with Export > Export as JSON (leave "Export for sharing externally"
   off) and save the file over the one in `dashboards/`.
3. Commit it and run `terraform apply` in `terraform/`.

A new dashboard is a new file in `dashboards/`. Reference the datasources by UID
(`prometheus` or `prometheus-nc`) or through a datasource variable.

Imported dashboards:
- [Authentik](https://grafana.com/grafana/dashboards/14837-authentik/)
- [Traefik](https://grafana.com/grafana/dashboards/17346-traefik-official-standalone-dashboard/)
- [Prometheus](https://grafana.com/grafana/dashboards/19268-prometheus/)
- [Gitea](https://grafana.com/grafana/dashboards/13192-gitea/)
- [Crowdsec](https://github.com/crowdsecurity/grafana-dashboards)
- [Coder](https://github.com/coder/coder/tree/main/examples/monitoring/dashboards/grafana)
- [LiteLLM](https://github.com/BerriAI/litellm/tree/main/litellm/integrations/prometheus_helpers/grafana_dashboards/dashboard_all_metrics)

## Alerting

Alerts go to the `grafana-outages` topic on ntfy through the `ntfy` contact
point. A service that is down for 15 minutes fires an alert, and a resolved
notification follows. See [`terraform/README.md`](terraform/README.md) for the
rules.

## Access

This has been set up to be accessed from behind Traefik.
To access without Traefik, port `3000:3000` will need to be exposed.
