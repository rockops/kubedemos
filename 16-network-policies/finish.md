# Scenario Complete: Kubernetes Network Policies

You have implemented zero-trust micro-segmentation for a 3-tier application using Kubernetes `NetworkPolicy`.

<br>

### Final Traffic Matrix

| Source -> Destination | Default Network | After `default-deny` | Final Micro-Segmented State |
|---|:---:|:---:|:---:|
| `frontend` -> `backend:80` | Allowed | Blocked | **Allowed** |
| `backend` -> `db:80` | Allowed | Blocked | **Allowed** |
| `frontend` -> `db:80` | Allowed | Blocked | **Blocked** |
| `frontend` -> CoreDNS (`53/UDP`) | Allowed | Allowed | **Allowed** (explicit Egress rule) |

<br>

### Key Takeaways

- **CNI requirement**: `NetworkPolicy` is only enforced if the cluster CNI supports it (e.g., Cilium, Calico, kube-router—**not** Flannel).
- **Default-allow -> Default-deny**: A Pod is unrestricted until at least one policy selects it for a given direction (`Ingress` or `Egress`).
- **Additive rules**: Combine a namespace-wide `default-deny` with narrow `podSelector` / `namespaceSelector` allow-rules.
- **Remember DNS on Egress**: Any `Egress` policy that restricts outbound traffic must explicitly allow UDP/TCP port `53` to `kube-system` so Service names can resolve.
