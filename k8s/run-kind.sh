#!/usr/bin/env bash
# Run lorgen on a local kind cluster with the test data set.
# Needs: docker, kind, kubectl. Usage: bash k8s/run-kind.sh
set -euo pipefail

cd "$(dirname "$0")/.."
cluster="${KIND_CLUSTER:-lorgen}"

if ! kind get clusters | grep -qx "$cluster"; then
  kind create cluster --name "$cluster" --wait 120s
fi
kubectl config use-context "kind-$cluster" >/dev/null

# Start clean so re-runs do not reuse an old launcher or volume contents.
kubectl delete pod lorgen-launcher --ignore-not-found --wait=true
kubectl delete configmap lorgen-src --ignore-not-found

# Ship the working tree (not a pushed branch) into the cluster.
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
tar czf "$tmp/src.tgz" main.nf nextflow.config conf modules workflows bin
kubectl create configmap lorgen-src --from-file=src.tgz="$tmp/src.tgz"

kubectl apply -f k8s/manifests.yaml
kubectl apply -f k8s/launcher.yaml

kubectl wait --for=condition=Initialized pod/lorgen-launcher --timeout=300s || true
kubectl logs -f pod/lorgen-launcher || true

# Wait for the launcher to finish and use its exit code.
for _ in $(seq 1 60); do
  phase="$(kubectl get pod lorgen-launcher -o jsonpath='{.status.phase}')"
  [ "$phase" = "Succeeded" ] || [ "$phase" = "Failed" ] && break
  sleep 5
done
echo "Launcher phase: $phase"

if [ "$phase" = "Succeeded" ]; then
  echo "Task pods Nextflow created (kept for the log above, now finished):"
  kubectl get pods
fi
[ "$phase" = "Succeeded" ]
