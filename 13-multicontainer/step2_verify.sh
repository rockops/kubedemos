#!/bin/bash
kubectl get pod sidecar-app -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  kubectl logs sidecar-app -c log-collector 2>/dev/null | grep -q "App processed a request"
