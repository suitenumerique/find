# Find helm chart

## Parameters

### General configuration

| Name                                       | Description                                          | Value                  |
| ------------------------------------------ | ---------------------------------------------------- | ---------------------- |
| `image.repository`                         | Repository to use to pull find's container image     | `lasuite/find-backend` |
| `image.tag`                                | find's container tag                                 | `latest`               |
| `image.pullPolicy`                         | Container image pull policy                          | `IfNotPresent`         |
| `image.credentials.username`               | Username for container registry authentication       |                        |
| `image.credentials.password`               | Password for container registry authentication       |                        |
| `image.credentials.registry`               | Registry url for which the credentials are specified |                        |
| `image.credentials.name`                   | Name of the generated secret for imagePullSecrets    |                        |
| `nameOverride`                             | Override the chart name                              | `""`                   |
| `fullnameOverride`                         | Override the full application name                   | `""`                   |
| `ingress.enabled`                          | whether to enable the Ingress or not                 | `false`                |
| `ingress.className`                        | IngressClass to use for the Ingress                  | `nil`                  |
| `ingress.host`                             | Host for the Ingress                                 | `find.example.com`     |
| `ingress.path`                             | Path to use for the Ingress                          | `/`                    |
| `ingress.hosts`                            | Additional host to configure for the Ingress         | `[]`                   |
| `ingress.tls.enabled`                      | Whether to enable TLS for the Ingress                | `true`                 |
| `ingress.tls.secretName`                   | Secret name for TLS config                           | `nil`                  |
| `ingress.tls.additional[].secretName`      | Secret name for additional TLS config                |                        |
| `ingress.tls.additional[].hosts[]`         | Hosts for additional TLS config                      |                        |
| `ingress.customBackends`                   | Add custom backends to ingress                       | `[]`                   |
| `ingressAdmin.enabled`                     | whether to enable the Ingress or not                 | `false`                |
| `ingressAdmin.className`                   | IngressClass to use for the Ingress                  | `nil`                  |
| `ingressAdmin.host`                        | Host for the Ingress                                 | `find.example.com`     |
| `ingressAdmin.path`                        | Path to use for the Ingress                          | `/admin`               |
| `ingressAdmin.hosts`                       | Additional host to configure for the Ingress         | `[]`                   |
| `ingressAdmin.tls.enabled`                 | Whether to enable TLS for the Ingress                | `true`                 |
| `ingressAdmin.tls.additional[].secretName` | Secret name for additional TLS config                |                        |
| `ingressAdmin.tls.additional[].hosts[]`    | Hosts for additional TLS config                      |                        |

### Environment ConfigMaps and Secrets


### backend

| Name                                                  | Description                                                                        | Value                                           |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------- | ----------------------------------------------- |
| `backend.command`                                     | Override the backend container command                                             | `[]`                                            |
| `backend.args`                                        | Override the backend container args                                                | `[]`                                            |
| `backend.replicas`                                    | Amount of backend replicas                                                         | `3`                                             |
| `backend.shareProcessNamespace`                       | Enable share process namespace between containers                                  | `false`                                         |
| `backend.sidecars`                                    | Add sidecars containers to backend deployment                                      | `[]`                                            |
| `backend.migrateJobAnnotations`                       | Annotations for the migrate job                                                    | `{}`                                            |
| `backend.podSecurityContext`                          | Configure backend Pod security context                                             | `nil`                                           |
| `backend.securityContext`                             | Configure backend Pod security context                                             | `nil`                                           |
| `backend.envVars`                                     | Configure backend container environment variables                                  | `undefined`                                     |
| `backend.envVars.BY_VALUE`                            | Example environment variable by setting value directly                             |                                                 |
| `backend.envVars.FROM_CONFIGMAP.configMapKeyRef.name` | Name of a ConfigMap when configuring env vars from a ConfigMap                     |                                                 |
| `backend.envVars.FROM_CONFIGMAP.configMapKeyRef.key`  | Key within a ConfigMap when configuring env vars from a ConfigMap                  |                                                 |
| `backend.envVars.FROM_SECRET.secretKeyRef.name`       | Name of a Secret when configuring env vars from a Secret                           |                                                 |
| `backend.envVars.FROM_SECRET.secretKeyRef.key`        | Key within a Secret when configuring env vars from a Secret                        |                                                 |
| `backend.podAnnotations`                              | Annotations to add to the backend Pod                                              | `{}`                                            |
| `backend.service.type`                                | backend Service type                                                               | `ClusterIP`                                     |
| `backend.service.port`                                | backend Service listening port                                                     | `80`                                            |
| `backend.service.targetPort`                          | backend container listening port                                                   | `8000`                                          |
| `backend.service.annotations`                         | Annotations to add to the backend Service                                          | `{}`                                            |
| `backend.migrate.command`                             | backend migrate command                                                            | `["python","manage.py","migrate","--no-input"]` |
| `backend.migrate.restartPolicy`                       | backend migrate job restart policy                                                 | `Never`                                         |
| `backend.probes.liveness.path`                        | Configure path for backend HTTP liveness probe                                     | `/__heartbeat__`                                |
| `backend.probes.liveness.targetPort`                  | Configure port for backend HTTP liveness probe                                     | `nil`                                           |
| `backend.probes.liveness.initialDelaySeconds`         | Configure initial delay for backend liveness probe                                 | `10`                                            |
| `backend.probes.liveness.initialDelaySeconds`         | Configure timeout for backend liveness probe                                       | `10`                                            |
| `backend.probes.startup.path`                         | Configure path for backend HTTP startup probe                                      | `nil`                                           |
| `backend.probes.startup.targetPort`                   | Configure port for backend HTTP startup probe                                      | `nil`                                           |
| `backend.probes.startup.initialDelaySeconds`          | Configure initial delay for backend startup probe                                  | `nil`                                           |
| `backend.probes.startup.initialDelaySeconds`          | Configure timeout for backend startup probe                                        | `nil`                                           |
| `backend.probes.readiness.path`                       | Configure path for backend HTTP readiness probe                                    | `/__lbheartbeat__`                              |
| `backend.probes.readiness.targetPort`                 | Configure port for backend HTTP readiness probe                                    | `nil`                                           |
| `backend.probes.readiness.initialDelaySeconds`        | Configure initial delay for backend readiness probe                                | `10`                                            |
| `backend.probes.readiness.initialDelaySeconds`        | Configure timeout for backend readiness probe                                      | `10`                                            |
| `backend.resources`                                   | Resource requirements for the backend container                                    | `{}`                                            |
| `backend.nodeSelector`                                | Node selector for the backend Pod                                                  | `{}`                                            |
| `backend.tolerations`                                 | Tolerations for the backend Pod                                                    | `[]`                                            |
| `backend.affinity`                                    | Affinity for the backend Pod                                                       | `{}`                                            |
| `backend.persistence`                                 | Additional volumes to create and mount on the backend. Used for debugging purposes | `{}`                                            |
| `backend.persistence.volume-name.size`                | Size of the additional volume                                                      |                                                 |
| `backend.persistence.volume-name.type`                | Type of the additional volume, persistentVolumeClaim or emptyDir                   |                                                 |
| `backend.persistence.volume-name.mountPath`           | Path where the volume should be mounted to                                         |                                                 |
| `backend.extraVolumeMounts`                           | Additional volumes to mount on the backend.                                        | `[]`                                            |
| `backend.extraVolumes`                                | Additional volumes to mount on the backend.                                        | `[]`                                            |
| `backend.createsuperuser.enabled`                     | Whether to enable the create superuser command                                     | `false`                                         |
| `backend.createsuperuser.command`                     | Command to run to create superuser                                                 | `["python","manage.py","createsuperuser"]`      |
| `backend.createsuperuser.restartPolicy`               | Restart policy for the createsuperuser job                                         | `Never`                                         |

## Extra Documentation

### Environment ConfigMaps and Secrets

Named groups of environment variables the backend and its jobs read through
`envFrom`, instead of every value being written in the deployment itself.
Each entry of `envConfigMaps` or `envSecrets` is created by the chart from
`data` / `stringData` under the name `<fullname>-env-<entry>` (the chart
fullname, which `fullnameOverride` replaces, truncated when long so the entry
name always shows; entry names take lower-case alphanumeric characters, '-'
and '.', 57 characters or fewer), or, when `existingConfigMap` /
`existingSecret` names a Kubernetes resource that exists already (managed
outside the release, or one made by hand), is read as it is and nothing is
created for it. `components` picks who consumes an entry, among `backend`, or
`["*"]` for all of them; the migrate and createsuperuser jobs take what
targets the backend. A ConfigMap entry without it reaches them all; a Secret
entry must list it, so a forgotten list cannot spread a secret to a future
component.

```yaml
envConfigMaps:
  config:
    data:
      DJANGO_SETTINGS_MODULE: "find.settings"
      DB_HOST: "dev-backend-postgres"
envSecrets:
  # values kept in a Secret managed outside the release: the chart creates
  # nothing and only points the pods at it
  app:
    existingSecret: find-app-secret
    components: ["backend"]
  db:
    components: ["backend"]
    stringData:
      DB_PASSWORD: "change-me"
```

The backend above reads `config`, `app` and `db` at once. When two entries
share a key the last `envFrom` reference wins (ConfigMaps first, then
Secrets, each by entry name) and `envVars` still wins over all of them.

Changing the `data` / `stringData` of a chart-created entry rolls the
backend pods that consume it, through a `checksum/environment` annotation on
their pod template (`envFrom` is only read when a container starts). The
migrate and createsuperuser job pods need no such annotation: one already
running keeps the values it started with, and the next run reads the updated
object. The content of an `existingConfigMap` / `existingSecret` is invisible
to the release: changing it does not restart anything, restart the pods
yourself.

See the commented example of each key in `values.yaml`, section *Environment
ConfigMaps and Secrets*.
