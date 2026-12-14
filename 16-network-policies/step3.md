### 1. Allow Only Legitimate Tier-to-Tier Paths

NetworkPolicies are **additive**: we keep `default-deny-ingress` in place and add two narrow allow-rules:
1. `allow-frontend-to-backend`: allows Ingress on TCP port `80` to `app: backend` **only** from `app: frontend`.
2. `allow-backend-to-db`: allows Ingress on TCP port `80` to `app: db` **only** from `app: backend`.

Open and inspect `03-allow-tiers.yaml`:

```text
/root/manifests/03-allow-tiers.yaml
```{{open}}

Apply the allowlist policies:

```bash
kubectl apply -f /root/manifests/03-allow-tiers.yaml
```{{exec}}

<br>

### 2. Verify Micro-Segmentation Works

Test `frontend` -> `backend` (allowed -> **Backend OK**):

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend
```{{exec}}

Test `backend` -> `db` (allowed -> **Database OK**):

```bash
kubectl exec -n shop backend -- wget -qO- --timeout=2 http://db
```{{exec}}

Test `frontend` -> `db` (**still blocked -> timeout!**):

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://db
```{{exec}}

Even if `frontend` is compromised, lateral movement directly to `db` is blocked at the network layer.
