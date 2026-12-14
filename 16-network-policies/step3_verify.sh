#!/bin/bash
kubectl get networkpolicy allow-frontend-to-backend -n shop >/dev/null 2>&1 && \
  kubectl get networkpolicy allow-backend-to-db -n shop >/dev/null 2>&1 && \
  kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://backend 2>/dev/null | grep -q "Backend OK" && \
  kubectl exec -n shop backend -- wget -qO- --timeout=2 http://db 2>/dev/null | grep -q "Database OK" && \
  ! kubectl exec -n shop frontend -- wget -qO- --timeout=2 http://db >/dev/null 2>&1
