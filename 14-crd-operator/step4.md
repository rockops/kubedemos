### 1. Update the Custom Resource (Declarative Reconciliation)

Because the Operator continuously reconciles `WebSite` objects, you never need to edit the underlying `ConfigMap` or `Deployment` directly—just update `my-blog`.

Patch `my-blog` to run **3 replicas** with a new message:

```bash
kubectl patch website my-blog --type=merge -p '{"spec":{"replicas":3,"message":"Updated live via Custom Resource!"}}'
```{{exec}}

Wait a few seconds for the Operator to reconcile and roll out the change, then inspect and `curl` the website:

```bash
sleep 5
kubectl rollout status deployment/my-blog --timeout=60s
kubectl get websites,deployments
SVC_IP=$(kubectl get svc my-blog -o jsonpath='{.spec.clusterIP}')
curl -s http://$SVC_IP
```{{exec}}

<br>

### 2. Test Self-Healing (Drift Detection)

What happens if someone manually modifies the underlying `Deployment` behind the Operator's back?

Scale `deployment/my-blog` down to `1` replica manually:

```bash
kubectl scale deployment my-blog --replicas=1
kubectl get deployment my-blog
```{{exec}}

Wait ~5 seconds for the next reconciliation cycle and check again:

```bash
sleep 5
kubectl get deployment my-blog
kubectl logs deployment/website-operator --tail=5
```{{exec}}

The Operator detected the drift (`1 -> 3`) and immediately restored the `Deployment` back to `3` replicas!

<br>

### 3. Test Automatic Garbage Collection (`ownerReferences`)

Because our Operator attached `ownerReferences` pointing to `WebSite/my-blog` on every `ConfigMap`, `Deployment`, and `Service` it created, Kubernetes handles cleanup automatically.

Delete the `WebSite` Custom Resource:

```bash
kubectl delete website my-blog
```{{exec}}

Verify that the `Deployment`, `ConfigMap`, and `Service` were automatically garbage-collected:

```bash
kubectl get websites,deployments,services,configmaps
```{{exec}}

Only `website-operator` remains—everything owned by `my-blog` was cleaned up automatically by Kubernetes!
