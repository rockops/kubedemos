### 1. Restrict Outbound Traffic (`Egress`) — And Hit the Classic DNS Gotcha

So far we restricted **Ingress** (incoming traffic). Now let's restrict **Egress** (outbound traffic) from `frontend` so it can *only* talk to `backend:80`.

Open and inspect `04-frontend-egress-broken.yaml`:

```text
/root/manifests/04-frontend-egress-broken.yaml
```{{open}}

Apply it:

```bash
kubectl apply -f /root/manifests/04-frontend-egress-broken.yaml
```{{exec}}

Now test `frontend` -> `backend`:

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend
```{{exec}}

**It fails!** Even though `backend:80` is explicitly allowed, `wget` cannot resolve the hostname `backend` (or times out on DNS).

<details><summary>Why did DNS break?</summary>

Once an `Egress` policy selects `frontend`, **all** outbound traffic is denied unless explicitly allowed—including DNS queries to **CoreDNS** in the `kube-system` namespace on port `53` (UDP/TCP)!

</details>

<br>

### 2. Fix It by Allowing CoreDNS (`kube-system`, Port 53)

Open and inspect `05-frontend-egress-fixed.yaml`, which adds an Egress rule using `namespaceSelector` for `kube-system` on UDP/TCP port `53`:

```text
/root/manifests/05-frontend-egress-fixed.yaml
```{{open}}

Apply the fixed Egress policy:

```bash
kubectl apply -f /root/manifests/05-frontend-egress-fixed.yaml
```{{exec}}

<br>

### 3. Verify `frontend` Can Reach `backend` (and Nothing Else)

Test `frontend` -> `backend` (**Backend OK**):

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend
```{{exec}}

Test `frontend` -> `db` (**still blocked -> timeout**):

```bash
kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://db
```{{exec}}

Inspect all active NetworkPolicies in `shop`:

```bash
kubectl get networkpolicies -n shop
```{{exec}}
