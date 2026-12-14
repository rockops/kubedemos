#!/bin/bash
kubectl get networkpolicy default-deny-ingress -n shop >/dev/null 2>&1
