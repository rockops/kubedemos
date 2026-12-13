#!/bin/bash
OP_READY=$(kubectl get deployment website-operator -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
APP_READY=$(kubectl get deployment my-blog -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
test "${OP_READY:-0}" -ge 1 && \
  test "${APP_READY:-0}" -ge 2 && \
  kubectl get service my-blog >/dev/null 2>&1
