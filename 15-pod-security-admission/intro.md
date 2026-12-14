# Pod Security Admission (PSA)

**Pod Security Admission (PSA)** is a built-in Kubernetes admission controller that enforces the **Pod Security Standards (PSS)** at the **Namespace** level using simple labels—no external policy engine required.

Kubernetes defines three cumulative security profiles:

| Profile | Description |
|---|---|
| **Privileged** | Unrestricted policy allowing known privilege escalations (intended for system/infrastructure workloads like CNI or storage agents). |
| **Baseline** | Minimally restrictive policy that blocks known privilege escalations (`privileged: true`, `hostNetwork`, `hostPath`, dangerous capabilities) while letting standard default Pods run. |
| **Restricted** | Heavily hardened policy following Pod hardening best practices: must run as **non-root**, drop **ALL** capabilities, disable privilege escalation, and set a **Seccomp** profile. |

In this lab, you will test Pods against all three profiles and explore how `enforce`, `warn`, and `audit` modes help migrate namespaces safely.

<br>

### Verify Cluster Readiness

Confirm the cluster is ready before starting:

```bash
kubectl get nodes
```{{exec}}
