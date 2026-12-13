#!/bin/bash
OP_READY=$(kubectl get deployment website-operator -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
test "${OP_READY:-0}" -ge 1 && \
  ! kubectl get website my-blog >/dev/null 2>&1 && \
  ! kubectl get deployment my-blog >/dev/null 2>&1
