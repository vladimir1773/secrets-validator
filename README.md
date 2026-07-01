# kubeseal-decryptor

A tiny Helm chart for rendering Bitnami `SealedSecret` resources from grouped
`kubeseal` values.

Each top-level values bucket becomes one SealedSecret. Add any number of keys to
a bucket; the chart keeps them together in one Kubernetes Secret.

## Values

```yaml
opaque:
  DB_PASSWORD: Ag...
  API_KEY: Ag...

tls:
  tls.crt: Ag...
  tls.key: Ag...

dockerconfigjson:
  .dockerconfigjson: Ag...

basicAuth:
  username: Ag...
  password: Ag...

sshAuth:
  ssh-privatekey: Ag...
```

Empty buckets render nothing.

Supported buckets:

| Bucket | Kubernetes Secret type |
| --- | --- |
| `opaque` | `Opaque` |
| `tls` | `kubernetes.io/tls` |
| `dockerconfigjson` | `kubernetes.io/dockerconfigjson` |
| `basicAuth` | `kubernetes.io/basic-auth` |
| `sshAuth` | `kubernetes.io/ssh-auth` |

## Scope

```yaml
scope: cluster-wide # strict | namespace-wide | cluster-wide
```

By default, values are expected to be sealed with `cluster-wide` scope. With `strict`, seal each value for the rendered Secret name and namespace. The rendered name is `<release>-kubeseal-decryptor-<bucket-suffix>` and is normalized to a lowercase DNS-style Kubernetes resource name.

For `namespace-wide` and `cluster-wide`, the scope annotation is rendered on both the SealedSecret metadata and `spec.template.metadata.annotations` to match kubeseal-generated manifests.
