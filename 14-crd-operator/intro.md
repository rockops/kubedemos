# Kubernetes CRDs & Operators

Kubernetes is designed to be extensible. Instead of being limited to built-in objects like `Pod`, `Deployment`, and `Service`, you can teach Kubernetes **your own custom resource types** and automate their lifecycle:

- **CRD (CustomResourceDefinition)** — Extends the Kubernetes API with a new resource type and validation schema (e.g., `kind: WebSite`).
- **CR (Custom Resource)** — An instance of that custom type stored in `etcd` (e.g., `my-blog`).
- **Operator (Controller)** — A control loop running in the cluster that continuously watches your Custom Resources and reconciles real Kubernetes resources (`ConfigMap`, `Deployment`, `Service`) to match the desired state.

In this scenario, you will build and run a minimal **`WebSite` Operator** in pure Python (standard library only, no external frameworks) and watch it perform **reconciliation**, **self-healing**, and **automatic garbage collection**.

<br>

### Verify Cluster Readiness

Confirm the cluster is ready before starting:

```bash
kubectl get nodes
```{{exec}}
