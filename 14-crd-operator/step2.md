### 1. Create a `WebSite` Custom Resource

Now that the `WebSite` API exists, let's create an instance of it called `my-blog`.

Open and inspect the Custom Resource manifest:

```text
/root/manifests/02-my-blog.yaml
```{{open}}

Apply it to the cluster:

```bash
kubectl apply -f /root/manifests/02-my-blog.yaml
```{{exec}}

<br>

### 2. Observe That *Nothing* Runs Yet

Check your new Custom Resource:

```bash
kubectl get websites
```{{exec}}

Now check if any Deployments, Pods, or Services were created:

```bash
kubectl get deployments,pods,services
```{{exec}}

**Nothing was created!**

<details><summary>Why did nothing happen?</summary>

A **CRD** only extends the Kubernetes API and stores validated YAML in `etcd`. By itself, a Custom Resource is just passive data. To turn that declaration into running workloads, you need a **Controller / Operator** watching `WebSite` objects.

</details>

<br>

### 3. Bonus: Test OpenAPI Schema Validation

Notice that the API server *does* enforce the CRD's validation rules even without an Operator. Try creating a `WebSite` with an invalid replica count (`99`, above the `maximum: 10` schema rule):

```bash
kubectl apply -f - <<EOF
apiVersion: demo.example.com/v1alpha1
kind: WebSite
metadata:
  name: invalid-site
spec:
  message: "Too many replicas"
  replicas: 99
EOF
```{{exec}}

The API server rejects it immediately before it ever reaches `etcd`.
