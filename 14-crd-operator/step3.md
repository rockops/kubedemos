### 1. Inspect the Minimal Python Operator

An **Operator** is simply a Pod with RBAC permissions running an infinite **reconciliation loop**:
1. **Observe** all `WebSite` Custom Resources via the Kubernetes API.
2. **Diff** desired state (`spec.message`, `spec.replicas`) against actual cluster resources (`ConfigMap`, `Deployment`, `Service`).
3. **Act** to create or patch resources so actual state matches desired state, setting `ownerReferences` on every child resource.

Open and inspect the Operator manifest (RBAC + Python script + Deployment):

```text
/root/manifests/03-operator.yaml
```{{open}}

<br>

### 2. Deploy the Operator

Apply the manifest and wait for the Operator Pod to start:

```bash
kubectl apply -f /root/manifests/03-operator.yaml
kubectl rollout status deployment/website-operator --timeout=60s
```{{exec}}

<br>

### 3. Watch the Operator Reconcile `my-blog`

Within a few seconds, the Operator discovers `my-blog` and creates its `ConfigMap`, `Deployment` (2 replicas), and `Service`.

Check the Operator logs:

```bash
kubectl logs deployment/website-operator
```{{exec}}

Check the `WebSite` status and all resources created by the Operator:

```bash
kubectl get websites,deployments,pods,services
```{{exec}}

Notice that `STATUS` on `my-blog` is now `Ready`, and 2 `my-blog` NGINX pods are running!

<br>

### 4. Test the Managed Website

Wait for `my-blog` to finish rolling out, then send an HTTP request to its Service:

```bash
kubectl rollout status deployment/my-blog --timeout=60s
SVC_IP=$(kubectl get svc my-blog -o jsonpath='{.spec.clusterIP}')
curl -s http://$SVC_IP
```{{exec}}

You should see `Hello from my custom Kubernetes Operator!` served directly from the NGINX pods managed by your Operator.
