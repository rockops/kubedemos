### 1. Apply a Zero-Trust `default-deny-ingress` Policy

The standard starting point for Network Policies is to block **all incoming traffic** to every Pod in the namespace, then explicitly allow only legitimate paths.

Open and inspect `02-default-deny-ingress.yaml`:

```text
/root/manifests/02-default-deny-ingress.yaml
```{{open}}

Notice:
- `podSelector: {}` selects **every Pod** in the `shop` namespace.
- `policyTypes: [Ingress]` with **no `ingress:` rules** denies all incoming connections.

Apply the policy:

```bash
kubectl apply -f /root/manifests/02-default-deny-ingress.yaml
```{{exec}}

<br>

### 2. Verify All Ingress Traffic Is Now Blocked

Re-test `frontend` -> `backend`:

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend
```{{exec}}

Re-test `backend` -> `db`:

```bash
kubectl exec -n shop backend -- wget -qO- --timeout=2 http://db
```{{exec}}

Re-test `frontend` -> `db`:

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://db
```{{exec}}

All three connections now **time out**! The NetworkPolicy controller is actively dropping every incoming packet to Pods in `shop`.
