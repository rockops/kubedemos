### 1. The Problem: Logs Trapped Inside a File

Many legacy applications write logs to a local file (such as `/var/log/app.log`) instead of `stdout`. However, `kubectl logs` **only captures `stdout` and `stderr`** from a container.

Open and inspect the single-container pod manifest:

```text
/root/manifests/01-legacy-app.yaml
```{{open}}

Notice that the `app` container writes timestamped lines to `/var/log/app.log` every 3 seconds and prints nothing to `stdout`.

<br>

### 2. Deploy the Single-Container Pod

Apply the manifest and wait for the pod to be ready:

```bash
kubectl apply -f /root/manifests/01-legacy-app.yaml
kubectl wait --for=condition=Ready pod/legacy-app --timeout=60s
```{{exec}}

<br>

### 3. Try Reading Logs with `kubectl logs`

Attempt to view the application logs using `kubectl logs`:

```bash
kubectl logs legacy-app
```{{exec}}

**Nothing is returned!** Because the process writes to `/var/log/app.log` instead of `stdout`, `kubectl logs` cannot see anything.

<br>

### 4. Confirm the Logs Exist Inside the Container

Verify that the application is indeed writing logs by reading the file directly inside the container:

```bash
kubectl exec legacy-app -- cat /var/log/app.log
```{{exec}}

Without modifying the legacy application itself, we can solve this cleanly in the next step using the **Sidecar pattern**.
