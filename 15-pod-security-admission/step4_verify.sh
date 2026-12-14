#!/bin/bash
[ "$(kubectl get ns ns-baseline -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/warn}' 2>/dev/null)" = "restricted" ] && \
[ "$(kubectl get ns ns-baseline -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/audit}' 2>/dev/null)" = "restricted" ] && \
[ "$(kubectl get ns ns-baseline -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)" = "baseline" ] && \
kubectl get pod warn-test -n ns-baseline >/dev/null 2>&1
