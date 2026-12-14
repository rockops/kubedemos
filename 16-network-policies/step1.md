### 1. Deploy the 3-Tier Application

We will deploy three Pods in the `shop` namespace:
- `frontend` (`busybox:1.36`) — user-facing tier
- `backend` (`nginx:alpine` + Service `backend:80`) — API tier
- `db` (`nginx:alpine` + Service `db:80`) — database tier

Open and inspect the application manifest:

```text
/root/manifests/01-app.yaml
```{{open}}

Apply the manifest and wait for all three Pods to be Ready:

```bash
kubectl apply -f /root/manifests/01-app.yaml
kubectl wait -n shop --for=condition=Ready pod/frontend pod/backend pod/db --timeout=60s
```{{exec}}

<br>

### 2. Test Default Connectivity (Open Flat Network)

Test `frontend` -> `backend` (expected to work):

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend
```{{exec}}

Test `backend` -> `db` (expected to work):

```bash
kubectl exec -n shop backend -- wget -qO- --timeout=2 http://db
```{{exec}}

Now test `frontend` -> `db` (**should NOT be allowed in a secure architecture!**):

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://db
```{{exec}}

All three succeed—including **`frontend` -> `db`**, because Kubernetes allows all Pod-to-Pod traffic by default.
