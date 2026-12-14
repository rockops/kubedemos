### 1. Why Does `privileged: true` Exist?

Some infrastructure workloads (such as storage drivers mounting volumes, or network plugins configuring host interfaces) need low-level Linux kernel privileges that normal containers do not have.

Let's see this in action. First, deploy a normal Pod (**without** `privileged: true`) into `ns-baseline`:

```text
/root/manifests/03-pod-baseline.yaml
```{{open}}

```bash
kubectl apply -n ns-baseline -f /root/manifests/03-pod-baseline.yaml
kubectl wait -n ns-baseline --for=condition=Ready pod/baseline-pod --timeout=60s
```{{exec}}

Now try to mount a temporary filesystem (`tmpfs`) inside `baseline-pod`:

```bash
kubectl exec -n ns-baseline baseline-pod -- sh -c 'mkdir -p /tmp/mnt && mount -t tmpfs tmpfs /tmp/mnt'
```{{exec}}

**It fails with `permission denied`!** Even though the process runs as `root`, standard containers drop dangerous Linux capabilities like `CAP_SYS_ADMIN` (required for `mount`).

<br>

### 2. Fixing It with `privileged: true` — Blocked in `ns-baseline`

Open and inspect `02-pod-privileged.yaml`, which sets `securityContext.privileged: true` (and `hostPID: true`):

```text
/root/manifests/02-pod-privileged.yaml
```{{open}}

Try deploying this privileged Pod into `ns-baseline`:

```bash
kubectl apply -n ns-baseline -f /root/manifests/02-pod-privileged.yaml
```{{exec}}

**Admission is denied!** Pod Security Admission rejects it immediately for violating `baseline:latest` (`host namespaces` and `privileged`).

A privileged Pod **cannot** run in a `baseline` (or `restricted`) namespace—it can only run in a `privileged` namespace.

<br>

### 3. Deploy in `ns-privileged` and Verify `mount` Succeeds

Deploy the exact same manifest into `ns-privileged`:

```bash
kubectl apply -n ns-privileged -f /root/manifests/02-pod-privileged.yaml
kubectl wait -n ns-privileged --for=condition=Ready pod/privileged-pod --timeout=60s
```{{exec}}

Now retry mounting `tmpfs` inside `privileged-pod`:

```bash
kubectl exec -n ns-privileged privileged-pod -- sh -c 'mkdir -p /tmp/mnt && mount -t tmpfs tmpfs /tmp/mnt && df -h /tmp/mnt && umount /tmp/mnt'
```{{exec}}

**It succeeds!** Check the container's effective Linux capabilities (`CapEff`) to see why:

```bash
kubectl exec -n ns-privileged privileged-pod -- grep CapEff /proc/self/status
```{{exec}}

<details><summary>Key Difference: Privileged vs. Baseline</summary>

`privileged: true` grants the container **all** Linux kernel capabilities (`CapEff: 000001ffffffffff`) and access to host devices—making it useful for trusted system agents, but a severe container-escape risk for application workloads. The **Baseline** profile blocks `privileged: true` (as well as `hostNetwork`, `hostPID`, and `hostPath`) by default.

</details>

<br>

### 4. Live Attack Scenario: Escaping to the Host Node

Because `privileged-pod` runs with `privileged: true` and `hostPID: true`, PID `1` inside the container is the **host node's `systemd`**, and `/proc/1/root` points directly to the **entire host node filesystem**.

First, try accessing the host node's `/etc/kubernetes/admin.conf` from **`baseline-pod`** (isolated -> fails):

```bash
kubectl exec -n ns-baseline baseline-pod -- ls -l /proc/1/root/etc/kubernetes/admin.conf
```{{exec}}

Now run the exact same command from **`privileged-pod`** (danger -> direct access to the host's cluster-admin kubeconfig!):

```bash
kubectl exec -n ns-privileged privileged-pod -- ls -l /proc/1/root/etc/kubernetes/admin.conf
```{{exec}}

**Container and namespace isolation are completely broken!** From inside a single compromised privileged Pod, an attacker can:
- Steal `/etc/kubernetes/admin.conf` (instant **`cluster-admin`** over the entire Kubernetes cluster),
- Read `/etc/shadow` or plant SSH keys / cron jobs directly on the node,
- Inspect Secrets and files of **every other Pod** on the node under `/var/lib/kubelet/pods/`.

Enforcing **`baseline`** on application namespaces blocks `privileged: true` and `hostPID: true` at admission time so a compromised app stays trapped inside its container.
