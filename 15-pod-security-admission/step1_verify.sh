#!/bin/bash
[ "$(kubectl get ns ns-privileged -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)" = "privileged" ] && \
[ "$(kubectl get ns ns-baseline -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)" = "baseline" ] && \
[ "$(kubectl get ns ns-restricted -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}' 2>/dev/null)" = "restricted" ]
