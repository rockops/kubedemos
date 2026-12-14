#!/bin/bash
kubectl get pod baseline-pod -n ns-baseline -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  kubectl get pod restricted-pod -n ns-restricted -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  ! kubectl get pod baseline-pod -n ns-restricted >/dev/null 2>&1
