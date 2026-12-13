# Scenario Complete: Kubernetes CRDs & Operators

You have extended the Kubernetes API with a Custom Resource Definition and built a working Operator using a minimal Python reconciliation loop.

<br>

### Architecture Recap

```
WebSite CR (desired state in etcd)
        │
        ▼  Observe (GET /apis/demo.example.com/v1alpha1/...)
website-operator (reconciliation loop)
        │
        ▼  Create / Patch with ownerReferences
┌────────────────┬────────────────────┬──────────────┐
│ ConfigMap      │ Deployment         │ Service      │
│ (index.html)   │ (nginx:alpine)     │ (ClusterIP)  │
└────────────────┴────────────────────┴──────────────┘
```

<br>

### Key Takeaways

- **CRD** defines the API endpoint, OpenAPI validation schema, and `kubectl` columns—without a controller, Custom Resources are passive data.
- **Operators** continuously run an **Observe -> Diff -> Act** loop to keep cluster state aligned with the CR's `spec`.
- **Self-healing** comes naturally from reconciliation: manual drift on managed resources is automatically corrected.
- **`ownerReferences`** delegate cascade cleanup to Kubernetes' built-in garbage collector when a Custom Resource is deleted.
- Real-world Operators (like Prometheus Operator, Cert-Manager, or CloudNativePG) use this exact same pattern, typically built with Go (`controller-runtime` / Kubebuilder) and Kubernetes `watch` streams instead of polling.
