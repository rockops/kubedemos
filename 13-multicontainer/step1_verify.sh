#!/bin/bash
kubectl get pod legacy-app -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}' 2>/dev/null | grep -q "True"
