#!/bin/bash
kubectl get pod remote-api -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  kubectl get pod ambassador-app -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  kubectl exec ambassador-app -c app -- wget -qO- http://localhost:8080 2>/dev/null | grep -q "Hello from remote-api backend"
