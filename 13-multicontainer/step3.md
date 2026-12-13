### 1. The Adapter Pattern

The **Adapter** pattern transforms or standardizes the output of the main container so external systems (such as log aggregators or monitoring tools) receive a consistent format.

In this example:
- `app` writes raw, unstructured plain-text lines to `/var/log/app.log`.
- `log-adapter` reads `/var/log/app.log` from the shared `emptyDir` volume and transforms every line into **structured JSON** on `stdout`.

Open and inspect the manifest:

```text
/root/manifests/03-adapter-app.yaml
```{{open}}

<br>

### 2. Deploy the Adapter Pod

Apply the manifest and wait for both containers to be ready:

```bash
kubectl apply -f /root/manifests/03-adapter-app.yaml
kubectl wait --for=condition=Ready pod/adapter-app --timeout=60s
```{{exec}}

<br>

### 3. Compare Raw Logs vs. Adapted JSON Logs

First, inspect the raw plain-text file written by `app`:

```bash
kubectl exec adapter-app -c app -- tail -n 5 /var/log/app.log
```{{exec}}

Now view the standardized JSON output produced by the `log-adapter` container:

```bash
kubectl logs adapter-app -c log-adapter --tail=5
```{{exec}}

Each plain-text line is now emitted as clean JSON:
```json
{"timestamp":"...","level":"INFO","message":"User login succeeded (req #1)"}
```

The main application stays unchanged while downstream log pipelines receive a uniform JSON schema.
