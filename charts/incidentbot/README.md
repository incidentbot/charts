# Incident Bot Helm Chart

A Helm chart for deploying Incident Bot to Kubernetes.

For additional information, check out the [documentation](https://docs.incidentbot.io/installation/#helm).

This version runs Incident Bot v3. For v2, stay on chart 3.0.3 and pin `image.tag`.

## Quick start

Create a `Secret` with your tokens, as described in the [bot's README](https://github.com/incidentbot/incidentbot#readme):

```sh
kubectl create secret generic incidentbot \
  --from-literal=SLACK_APP_TOKEN=... \
  --from-literal=SLACK_BOT_TOKEN=... \
  --from-literal=POSTGRES_PASSWORD=... \
  --from-literal=SECRET_KEY="$(openssl rand -hex 32)"
```

```yaml
# values.yaml
envFromSecret:
  enabled: true
  secretName: incidentbot
envVars:
  POSTGRES_HOST: postgres.example.com
  POSTGRES_DB: incident_bot
  POSTGRES_USER: incident_bot
  OWNER_USER_IDS: U0123456789 # optional: your Slack user ID
```

```sh
helm install incidentbot incidentbot/incidentbot --version 4.0.0-rc.1 -f values.yaml
```

If the pod does not start, its log says what is wrong and how to fix it. Once it runs, this checks everything:

```sh
kubectl exec deploy/incidentbot -- python -m incidentbot check
```

To let people use the API or connect AI clients, turn on `service` and `ingress`, and set `PUBLIC_URL`, `SLACK_CLIENT_ID`, `SLACK_CLIENT_SECRET` and `TRUSTED_PROXIES`. See [API and MCP](https://github.com/incidentbot/incidentbot/blob/main/docs/api-and-mcp.md).

## Upgrading from chart 3.x

Read [Upgrading to v3](https://github.com/incidentbot/incidentbot/blob/main/docs/upgrading-to-v3.md) first. It covers the backup, the Slack app and who can see incidents. In your values:

1. Convert `configMap.data` with `convert-config`. The chart refuses a v2 config.
2. Remove `API_KEY`, `SLACK_USER_TOKEN`, `appMode` and `init`. They do nothing any more.
3. Remove `image.tag: latest`, or any other v2 tag.

The old pod now stops before the new one starts, because two versions must not run on one database. Expect a short interruption.

To go back, scale the bot to zero, downgrade the database as the guide says, then run `helm rollback`.

## Configuration

| Parameter                         | Description                                                                                                              | Default                           |
| --------------------------------- | ------------------------------------------------------------------------------------------------------------------------ | --------------------------------- |
| `affinity`                        | Affinity configuration for the `Deployment`.                                                                             | `{}`                              |
| `args`                            | A list of `args` to supply to the main process container.                                                                | `[]`                              |
| `command`                         | A `command` to supply to the main process container.                                                                     | `[]`                              |
| `configMap.create`                | Whether to create a `ConfigMap` with the application's config.                                                           | `false`                           |
| `configMap.data`                  | The config, as `yaml`. The pod restarts when it changes.                                                                 | `{}`                              |
| `database.enabled`                | Whether to run a Postgres next to the bot, for trying it out. **Its data is gone when its pod restarts.**                | `false`                           |
| `database.user`                   | The username to use if creating the built-in database. Passed as the `POSTGRES_USER` env to the database `Pod`.          | `incident_bot`                    |
| `database.password`               | The password for the built-in database.                                                                                  | `null`                            |
| `deploymentAnnotations`           | Annotations to apply to the `Deployment`.                                                                                | `{}`                              |
| `envFromSecret.enabled`           | Whether to take environment variables from a `Secret`.                                                                   | `false`                           |
| `envFromSecret.secretName`        | The name of the `Secret` to use if setting `envFromSecret.enabled` to `true`.                                            | `null`                            |
| `envVars`                         | Variables in the format `KEY: value` to supply to the main process containers.                                           | `{}`                              |
| `extraContainers`                 | A list of raw `yaml` specifying any additional containers to create alongside the main one.                              | `[]`                              |
| `extraPodLabels`                  | A list of raw `yaml` specifying any additional labels to add to the `pod`.                                               | `{}`                              |
| `healthCheck.enabled`             | Whether to add startup, liveness and readiness probes.                                                                   | `true`                            |
| `healthCheck.path`                | Path of the startup and liveness probes.                                                                                 | `/health`                         |
| `healthCheck.readinessPath`       | Path of the readiness probe. It also fails when the database cannot be reached.                                          | `/ready`                          |
| `healthCheck.startupSeconds`      | How long the first start may take, with database migrations.                                                             | `300`                             |
| `healthCheck.scheme`              | The health check scheme.                                                                                                 | `HTTP`                            |
| `healthCheck.initialDelaySeconds` |                                                                                                                          | `10`                              |
| `healthCheck.periodSeconds`       |                                                                                                                          | `30`                              |
| `healthCheck.timeoutSeconds`      |                                                                                                                          | `1`                               |
| `image.repository`                | Image repository to pull from.                                                                                           | `ghcr.io/incidentbot/incidentbot` |
| `image.pullPolicy`                |                                                                                                                          | `IfNotPresent`                    |
| `image.tag`                       | The image tag. Needs v3 or newer. Defaults to the chart's `appVersion`.                                                  | `''`                              |
| `imagePullSecrets`                | A list of pull secrets to apply to the `Deployment`.                                                                     | `[]`                              |
| `ingress.enabled`                 | Whether to create an `Ingress`, for the API, MCP and Matrix widgets. Slack does not need it. Requires `service.enabled`. | `false`                           |
| `ingress.className`               | `Ingress` class name.                                                                                                    | `''`                              |
| `ingress.annotations`             |                                                                                                                          | `{}`                              |
| `ingress.hosts`                   | Host configuration for `Ingress`.                                                                                        | See `values.yaml`                 |
| `ingress.tls`                     | TLS configuration for `Ingress`.                                                                                         | `[]`                              |
| `nodeSelector`                    |                                                                                                                          | `{}`                              |
| `podAnnotations`                  | Annotations to apply directly to the `Pod` spawned by the `Deployment`.                                                  | `{}`                              |
| `podSecurityContext`              | Security context for the `Pod`.                                                                                          | `{}`                              |
| `resources.limits.cpu`            |                                                                                                                          | `500m`                            |
| `resources.limits.memory`         |                                                                                                                          | `512M`                            |
| `resources.requests.cpu`          |                                                                                                                          | `250m`                            |
| `resources.requests.memory`       |                                                                                                                          | `128M`                            |
| `securityContext`                 | Security context for the main process container.                                                                         | `{}`                              |
| `service.enabled`                 | Whether to create the `Service`.                                                                                         | `false`                           |
| `service.type`                    |                                                                                                                          | `ClusterIP`                       |
| `service.port`                    | Port of the `Service`. The bot itself always listens on 3000.                                                            | `3000`                            |
| `serviceAccount.create`           |                                                                                                                          | `true`                            |
| `serviceAccount.annotations`      |                                                                                                                          | `{}`                              |
| `serviceAccount.name`             |                                                                                                                          | `''`                              |
| `tolerations`                     |                                                                                                                          | `[]`                              |
