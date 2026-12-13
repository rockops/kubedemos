### 1. Define a New Resource Type (`WebSite`)

A **CustomResourceDefinition (CRD)** registers a new API endpoint on the Kubernetes API server, complete with OpenAPI v3 schema validation and custom `kubectl get` columns.

Open and inspect the `WebSite` CRD manifest:

```text
/root/manifests/01-website-crd.yaml
```{{open}}

Key highlights in this CRD:
- **Group / Version / Kind**: `demo.example.com/v1alpha1`, `kind: WebSite` (with short name `web`)
- **Schema validation**: requires `spec.message` (string) and `spec.replicas` (integer between `1` and `10`)
- **`additionalPrinterColumns`**: displays `REPLICAS`, `MESSAGE`, and `STATUS` when running `kubectl get websites`

<br>

### 2. Install the CRD in the Cluster

Apply the CRD manifest:

```bash
kubectl apply -f /root/manifests/01-website-crd.yaml
```{{exec}}

<br>

### 3. Verify Kubernetes Recognizes `WebSite`

Confirm the CRD is registered as a first-class API resource:

```bash
kubectl api-resources | grep website
```{{exec}}

List existing `WebSite` resources (using the short name `web`):

```bash
kubectl get web
```{{exec}}

Kubernetes now natively understands `WebSite` objects—even though none exist yet.
