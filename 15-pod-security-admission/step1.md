### 1. Configure PSA Profiles via Namespace Labels

Pod Security Admission is enabled per namespace using labels of the form:
```text
pod-security.kubernetes.io/<MODE>: <LEVEL>
```
Where:
- `<MODE>` is `enforce` (reject violating Pods), `warn` (display a warning to the user), or `audit` (record a violation in the audit log).
- `<LEVEL>` is `privileged`, `baseline`, or `restricted`.

Open and inspect the manifest that creates three namespaces—one for each profile:

```text
/root/manifests/01-namespaces.yaml
```{{open}}

<br>

### 2. Create the Three Namespaces

Apply the namespace manifest:

```bash
kubectl apply -f /root/manifests/01-namespaces.yaml
```{{exec}}

<br>

### 3. Verify the PSA Labels

Inspect the namespaces and their `pod-security.kubernetes.io/enforce` labels:

```bash
kubectl get namespaces -L pod-security.kubernetes.io/enforce
```{{exec}}

You should see `ns-privileged`, `ns-baseline`, and `ns-restricted` each configured with its corresponding enforcement level.
