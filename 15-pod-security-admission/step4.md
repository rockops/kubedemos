### 1. Safe Rollout with `warn` and `audit` Modes

Switching an existing production namespace directly from `baseline` to `enforce=restricted` can break deployments immediately. Instead, Kubernetes lets you **combine modes** on the same namespace:
- `enforce=baseline` — continues blocking dangerous privileged Pods
- `warn=restricted` — prints a warning to `kubectl` users whenever a Pod violates `restricted`
- `audit=restricted` — records the violation in the API server audit log

Add `warn=restricted` and `audit=restricted` to `ns-baseline`:

```bash
kubectl label namespace ns-baseline \
  pod-security.kubernetes.io/warn=restricted \
  pod-security.kubernetes.io/audit=restricted
```{{exec}}

Inspect the namespace labels:

```bash
kubectl get ns ns-baseline --show-labels
```{{exec}}

<br>

### 2. Trigger a Warning Without Blocking the Pod

Deploy a non-restricted Pod into `ns-baseline`:

```bash
kubectl run warn-test -n ns-baseline --image=busybox:1.36 --image-pull-policy=IfNotPresent -- sleep 3600
```{{exec}}

Notice two things:
1. The Pod **is created** (because `enforce` is still `baseline`).
2. `kubectl` prints a **`Warning: would violate PodSecurity "restricted:latest"...`** message listing every field that needs hardening before moving to `enforce=restricted`.

<br>

### 3. Dry-Run Check Before Tightening Enforcement

Before ever applying `enforce=restricted` to a namespace that already has running Pods, use `--dry-run=server` to check existing workloads for violations:

```bash
kubectl label --dry-run=server --overwrite namespace ns-baseline \
  pod-security.kubernetes.io/enforce=restricted
```{{exec}}

PSA immediately inspects every existing Pod in `ns-baseline` (`baseline-pod` and `warn-test`) and warns you about each one that would violate `restricted`—without modifying the namespace!
