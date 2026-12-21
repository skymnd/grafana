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

## Dashboards

Dashboards are edited in the Grafana UI and live in the `grafana_storage`
volume. Git holds a backup with history in `dashboards/<folder>/<title>.json`.
Dashboards are not provisioned from these files, so importing them is manual.

Imported dashboards:
- [Authentik](https://grafana.com/grafana/dashboards/14837-authentik/)
- [Traefik](https://grafana.com/grafana/dashboards/17346-traefik-official-standalone-dashboard/)
- [Prometheus](https://grafana.com/grafana/dashboards/19268-prometheus/)
- [Gitea](https://grafana.com/grafana/dashboards/13192-gitea/)
- [Crowdsec](https://github.com/crowdsecurity/grafana-dashboards)
- [Coder](https://github.com/coder/coder/tree/main/examples/monitoring/dashboards/grafana)

### Exporting

The `Export Grafana dashboards` workflow runs weekly (Saturday 23:00) and can be
started manually. It runs `scripts/export-dashboards.sh` and commits any change
under `dashboards/` to the default branch as `grafana-bot`. Dashboards that were
deleted in Grafana are removed from the repo.

To run it by hand (needs `curl` and `jq`):

```sh
GRAFANA_URL=https://grafana.domain.tld GRAFANA_TOKEN=<token> ./scripts/export-dashboards.sh
```

Setup:
1. In Grafana, go to Administration > Users and access > Service accounts.
   Create an account with the `Viewer` role and add a token.
2. In Gitea, create a `grafana-bot` user and give it Write access to the Code
   section of this repo (for example through a team that includes the repo). If
   the default branch is protected, add the bot to the push allowlist.
3. Create an access token for `grafana-bot` with the `write:repository` scope.
4. In the Gitea repo settings, add the secrets `GRAFANA_URL`, `GRAFANA_TOKEN`
   and `PUSH_TOKEN` (the token from step 3). All three are required. The
   Actions runner must be able to reach `GRAFANA_URL`.

### Restoring

In Grafana, go to Dashboards > New > Import and upload the JSON file.
The `uid` is kept, so the dashboard keeps its URL. Imported dashboards may ask
you to pick a data source.

### Future

If data sources and alerts move to Terraform, give the data sources explicit
UIDs so restored dashboards keep working. If git should become the source of
truth, dashboards can be loaded with Grafana file provisioning instead.

## Access

This has been set up to be accessed from behind Traefik.
To access without Traefik, port `3000:3000` will need to be exposed.
