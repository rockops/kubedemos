### 1. What a `Baseline` Pod Can Still Do

Even though `baseline-pod` cannot run as `privileged: true`, it still has weak defaults. Inspect its identity, filesystem access, and kernel security flags inside `ns-baseline`:

```bash
kubectl exec -n ns-baseline baseline-pod -- id
kubectl exec -n ns-baseline baseline-pod -- sh -c 'touch /etc/hacked && ls -l /etc/hacked'
kubectl exec -n ns-baseline baseline-pod -- grep -E 'CapEff|NoNewPrivs|Seccomp' /proc/1/status
```{{exec}}

Look at what is still exposed under **Baseline**:
- **Runs as `uid=0 (root)`**: an attacker who compromises the app can modify system files like `/etc`.
- **`NoNewPrivs: 0`**: child processes can escalate privileges (e.g., via `setuid` binaries).
- **`Seccomp: 0`**: no syscall filtering is active.
- **Non-zero `CapEff`**: the container still keeps ~14 default Linux capabilities (such as `CAP_NET_RAW`, `CAP_CHOWN`, `CAP_SETUID`).

<br>

### 2. Try Deploying `baseline-pod` in `ns-restricted` (Rejected!)

Attempt to deploy `03-pod-baseline.yaml` into `ns-restricted`:

```bash
kubectl apply -n ns-restricted -f /root/manifests/03-pod-baseline.yaml
```{{exec}}

**Admission is denied!** PSA explicitly rejects all four missing hardening flags:
1. `runAsNonRoot != true`
2. `allowPrivilegeEscalation != false`
3. `unrestricted capabilities` (must drop `ALL`)
4. `seccompProfile` (must be `RuntimeDefault` or `Localhost`)

<br>

### 3. Fix It with Restricted Security Flags

Open and inspect `04-pod-restricted.yaml`, which sets all four hardening flags:

```text
/root/manifests/04-pod-restricted.yaml
```{{open}}

Deploy it into `ns-restricted`:

```bash
kubectl apply -n ns-restricted -f /root/manifests/04-pod-restricted.yaml
kubectl wait -n ns-restricted --for=condition=Ready pod/restricted-pod --timeout=60s
```{{exec}}

<br>

### 4. Verify the Hardening Flags in Action

Re-run the exact same checks inside `restricted-pod`:

```bash
kubectl exec -n ns-restricted restricted-pod -- id
kubectl exec -n ns-restricted restricted-pod -- touch /etc/hacked
```{{exec}}

The container runs as **`uid=1000`** (non-root) and **`touch /etc/hacked` fails with `Permission denied`!**

Now inspect its kernel security flags:

```bash
kubectl exec -n ns-restricted restricted-pod -- grep -E 'CapEff|NoNewPrivs|Seccomp' /proc/1/status
```{{exec}}

Compare the kernel enforcement with `baseline-pod`:
- **`NoNewPrivs: 1`** — privilege escalation disabled (`allowPrivilegeEscalation: false`)
- **`Seccomp: 2`** — Seccomp syscall filter active (`seccompProfile.type: RuntimeDefault`)
- **`CapEff: 0000000000000000`** — zero Linux capabilities (`capabilities.drop: ["ALL"]`)

List all three running Pods across the three namespaces:

```bash
kubectl get pods -A -l profile
```{{exec}}
