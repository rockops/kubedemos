#!/bin/bash
kubectl get pod baseline-pod -n ns-baseline -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  kubectl get pod privileged-pod -n ns-privileged -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True" && \
  ! kubectl get pod privileged-pod -n ns-baseline >/dev/null 2>&1
