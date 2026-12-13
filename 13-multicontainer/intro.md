# Multi-Container Pod Patterns

A Kubernetes **Pod** can run more than one container. All containers inside the same Pod share:
- **The same network namespace** (same IP address, communicating over `localhost`)
- **The same storage volumes** (e.g., an `emptyDir` volume mounted into multiple containers)
- **The same lifecycle** (scheduled and co-located on the exact same node)

This architecture enables three classic **multi-container design patterns**:

1. **Sidecar** — Extends or enhances the main container without modifying it (e.g., streaming application log files to `stdout`).
2. **Adapter** — Standardizes or transforms the main container's output into a uniform format (e.g., converting plain-text logs into structured **JSON**).
3. **Ambassador** — Acts as a local `localhost` proxy for outbound connections, hiding remote service details from the main container.

<br>

### Verify Cluster Readiness

Confirm the cluster is ready before starting:

```bash
kubectl get nodes
```{{exec}}
