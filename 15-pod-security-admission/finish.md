# Scenario Complete: Pod Security Admission (PSA)

You have tested all three Kubernetes Pod Security Standards (**Privileged**, **Baseline**, and **Restricted**) and practiced safe rollout strategies using `warn`, `audit`, and `--dry-run=server`.

<br>

### Profile Comparison Matrix

| Pod Configuration | `ns-privileged` | `ns-baseline` | `ns-restricted` |
|---|:---:|:---:|:---:|
| `privileged-pod` (`privileged: true`) | Allowed | Blocked | Blocked |
| `baseline-pod` (default root, no seccomp) | Allowed | Allowed | Blocked |
| `restricted-pod` (non-root, drop `ALL`, seccomp, no escalation) | Allowed | Allowed | Allowed |

<br>

### Key Takeaways

- **Privileged** imposes no restrictions—reserve it strictly for trusted system namespaces (e.g., `kube-system`).
- **Baseline** blocks known privilege-escalation vectors (`privileged`, `hostNetwork`, `hostPath`) with minimal friction for standard workloads.
- **Restricted** enforces defense-in-depth (`runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`, `seccompProfile.type: RuntimeDefault`).
- Combine `enforce=baseline` with `warn=restricted` and `audit=restricted`, and test transitions with `kubectl label --dry-run=server`, to harden production namespaces without downtime.
