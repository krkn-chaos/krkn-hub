#!/usr/bin/env bash
# Lightweight unit test: krknctl-input.json validators accept legal Kubernetes
# node names and labels, and still reject malformed values.
# No cluster or container required. Requires jq.
set -eo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT"

errors=0

# check <accept|reject> <scenario> <field> <value>
check() {
  local expected="$1" file="$2/krknctl-input.json" field="$3" value="$4" actual
  actual="$(jq -r --arg field "$field" --arg value "$value" '
    .[] | select(.name == $field) | .validator as $re
    | if ($value | test($re)) then "accept" else "reject" end' "$file")"
  if [ "$actual" != "$expected" ]; then
    echo "FAIL: $file: $field: expected $expected for '$value', got '$actual'" >&2
    errors=$((errors + 1))
  fi
}

check accept node-scenarios node-name "worker-1"
check accept node-scenarios node-name "node-name-1,node-name2"
check accept node-scenarios node-name "ip-10-0-1-2.ec2.internal"
check reject node-scenarios node-name "worker-1,"
check reject node-scenarios node-name "worker 1"
check reject node-scenarios node-name "worker-1/"

for field in pod-selector exclude-selector; do
  check accept application-outages "$field" "{app: foo}"
  check accept application-outages "$field" "{app.kubernetes.io/name: foo}"
  check accept application-outages "$field" "{version: v1.2}"
  check reject application-outages "$field" "app=foo"
  check reject application-outages "$field" "{app: foo/bar}"
done

for field in label-selector exclude-selector; do
  check accept container-scenarios "$field" "k8s-app=etcd"
  check accept container-scenarios "$field" "tier="
  check reject container-scenarios "$field" "tier"
done

for scenario in syn-flood http-load; do
  check accept "$scenario" node-selectors "zone=a;zone=b"
  check accept "$scenario" node-selectors "node-role.kubernetes.io/worker="
  check accept "$scenario" node-selectors "node-role.kubernetes.io/worker=;zone=a"
  check reject "$scenario" node-selectors "zone=a;"
  check reject "$scenario" node-selectors "zone"
  check reject "$scenario" node-selectors "/worker=x"
  check reject "$scenario" node-selectors "worker/=x"
  check reject "$scenario" node-selectors "foo//bar=x"
done

if [ "$errors" -gt 0 ]; then
  echo "FAIL: $errors validator check(s) failed" >&2
  exit 1
fi

echo "PASS: krknctl-input.json validators"
