#!/bin/bash
kubectl get pod adapter-app -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  kubectl logs adapter-app -c log-adapter 2>/dev/null | grep -q '"timestamp":'
