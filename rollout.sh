#!/usr/bin/env bash
set -euo pipefail
test "$(kubectl config current-context)" = "kind-cloudops-ci" || { echo 'Use only the disposable kind-cloudops-ci cluster'; exit 1; }
helm install cloudops chart --wait --timeout 180s
kubectl get pods
kubectl port-forward service/cloudops 18080:80 >/tmp/cloudops-forward.log 2>&1 &
forward=$!
trap 'kill "$forward" 2>/dev/null || true' EXIT
curl -fsS --retry 6 --retry-delay 1 --retry-all-errors http://localhost:18080/report | python3 -c 'import json,sys; assert json.load(sys.stdin)["incident"]["state"] == "investigate"'
helm upgrade cloudops chart --set readinessPath=/invalid-probe
if kubectl rollout status deployment/cloudops --timeout=20s; then
  echo 'Bad readiness probe unexpectedly rolled out'
  exit 1
fi
test "$(kubectl get deployment cloudops -o jsonpath='{.status.availableReplicas}')" -ge 2
curl -fsS http://localhost:18080/ready
helm rollback cloudops 1 --wait --timeout 120s
kubectl rollout status deployment/cloudops --timeout=60s
test "$(kubectl get deploy cloudops -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet.path}')" = /ready
helm history cloudops
