# Kubernetes Network Policies (Micro-Segmentation)

By default, Kubernetes operates a **flat, open network**: every Pod can talk to every other Pod across all namespaces. If an attacker compromises a public-facing frontend Pod, they can connect directly to your database.

**NetworkPolicies** act as Pod-level firewalls enforced by the cluster's NetworkPolicy controller (such as **kube-router** in k3s/k3d, Calico, or Cilium):
- **Default-allow** until at least one `NetworkPolicy` selects a Pod.
- Once selected, traffic for that direction (`Ingress` and/or `Egress`) switches to **default-deny**, and only explicitly allowed rules pass.
- Policies are **additive** (the union of all matching allow rules).

In this lab, you will lock down a 3-tier application (`frontend` -> `backend` -> `db`) using a zero-trust default-deny baseline, surgical allowlists, and Egress rules (including the classic DNS pitfall).

<br>

### Verify Cluster Readiness

Confirm the cluster and system pods are ready:

```bash
kubectl get nodes
kubectl get pods -n kube-system
```{{exec}}
