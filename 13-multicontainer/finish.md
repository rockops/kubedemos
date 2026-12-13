# Scenario Complete: Multi-Container Pod Patterns

You have implemented and verified all three classic Kubernetes multi-container Pod patterns using shared volumes and shared Pod networking.

<br>

### Pattern Summary

| Pattern | Shared Primitive | Role of Helper Container | Example in This Lab |
|---|---|---|---|
| **Sidecar** | `emptyDir` volume | Extends/enhances the main container | `log-collector` tails `/var/log/app.log` to `stdout` |
| **Adapter** | `emptyDir` volume | Standardizes/transforms output format | `log-adapter` converts plain-text logs to JSON |
| **Ambassador** | Pod network (`localhost`) | Proxies outbound network connections | `proxy` forwards `localhost:8080` to `remote-api` |

<br>

### Key Takeaways

- Containers in a Pod share **storage volumes** (`emptyDir`) and a **single network namespace** (`localhost` + one Pod IP).
- `kubectl logs` only reads `stdout`/`stderr`; for multi-container Pods, specify the target container with `-c <container-name>`.
- Multi-container patterns keep the main application simple and focused by delegating cross-cutting concerns (logging, formatting, proxying) to dedicated helper containers.
