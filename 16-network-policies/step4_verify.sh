#!/bin/bash
kubectl get networkpolicy frontend-egress -n shop >/dev/null 2>&1 && \
  kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend 2>/dev/null | grep -q "Backend OK" && \
  ! kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://db >/dev/null 2>&1
