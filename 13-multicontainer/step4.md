### 1. The Ambassador Pattern

The **Ambassador** pattern places a **local proxy container** inside the Pod to handle outbound network connections on behalf of the main application.

Because all containers in a Pod share the same network namespace:
- The `app` container simply sends requests to `http://localhost:8080`. It does not need to know the real backend hostname, port, routing rules, or TLS configuration.
- The `proxy` (ambassador) container runs a lightweight NGINX reverse proxy listening on `localhost:8080` and forwards traffic to the remote `remote-api` Service.

Open and inspect the manifest:

```text
/root/manifests/04-ambassador-app.yaml
```{{open}}

<br>

### 2. Deploy the Backend Service and Ambassador Pod

Apply the manifest (which creates the `remote-api` backend, its `Service`, the NGINX `ConfigMap`, and the `ambassador-app` Pod):

```bash
kubectl apply -f /root/manifests/04-ambassador-app.yaml
kubectl wait --for=condition=Ready pod/remote-api pod/ambassador-app --timeout=60s
```{{exec}}

<br>

### 3. Verify Localhost Proxying in Action

Call `http://localhost:8080` from inside the `app` container:

```bash
kubectl exec ambassador-app -c app -- wget -qO- http://localhost:8080
```{{exec}}

Even though `app` only contacted `localhost:8080`, the response comes from the separate `remote-api` Pod!

You can also inspect the `app` container's periodic calls and the `proxy` container's access logs:

```bash
kubectl logs ambassador-app -c app --tail=6
```{{exec}}

```bash
kubectl logs ambassador-app -c proxy --tail=5
```{{exec}}

<details><summary>Why is this useful in real clusters?</summary>

If the backend moves to a different hostname, switches from HTTP to HTTPS/mTLS, or needs connection pooling or authentication headers, you only update the **ambassador** container configuration—the main `app` container continues talking to `localhost:8080` with zero code changes.

</details>
