### 1. The Sidecar Pattern

The **Sidecar** pattern adds a helper container to the same Pod to extend the main container's capabilities without changing its code.

Here, both containers mount the same `emptyDir` volume at `/var/log`:
- `app`: continues writing to `/var/log/app.log` unchanged.
- `log-collector` (sidecar): runs `tail -n+1 -f /var/log/app.log`, streaming the file to its own `stdout`.

Open and inspect the manifest:

```text
/root/manifests/02-sidecar-app.yaml
```{{open}}

<br>

### 2. Deploy the Sidecar Pod

Apply the manifest and wait for both containers (`2/2`) to become ready:

```bash
kubectl apply -f /root/manifests/02-sidecar-app.yaml
kubectl wait --for=condition=Ready pod/sidecar-app --timeout=60s
```{{exec}}

Check the pod status and notice `READY 2/2`:

```bash
kubectl get pod sidecar-app
```{{exec}}

<br>

### 3. Inspect Logs per Container

In a multi-container pod, you target a specific container using `-c <container-name>`.

First, check the main `app` container's logs (still empty):

```bash
kubectl logs sidecar-app -c app
```{{exec}}

Now check the `log-collector` sidecar's logs:

```bash
kubectl logs sidecar-app -c log-collector
```{{exec}}

The logs written to `/var/log/app.log` are now visible via `kubectl logs` without touching the main application!

<details><summary>Tip: What happens if you omit <code>-c</code>?</summary>

Running `kubectl logs sidecar-app` without `-c` tells you that a container name must be chosen (`[app log-collector]`), because the Pod has more than one container.

</details>
