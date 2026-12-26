#!/bin/sh
set -eu
helm lint chart --strict
helm template cloudops chart > /tmp/base.yaml
helm template cloudops chart --set autoscaling.enabled=true --set ingress.enabled=true > /tmp/edge.yaml
test "$(grep -c '^kind:' /tmp/base.yaml)" -eq 3
test "$(grep -c '^kind:' /tmp/edge.yaml)" -eq 5
grep -q '^kind: Ingress' /tmp/edge.yaml
grep -q '^kind: HorizontalPodAutoscaler' /tmp/edge.yaml
if grep -q '^  replicas:' /tmp/edge.yaml; then exit 1; fi
if helm template cloudops chart --set autoscaling.enabled=true --set autoscaling.min=9 >/dev/null 2>&1; then exit 1; fi
