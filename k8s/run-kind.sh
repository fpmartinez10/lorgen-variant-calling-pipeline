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

# Wait for the launcher to finish (up to 30 minutes), then show its logs.
phase=Pending
for _ in $(seq 1 360); do
  phase="$(kubectl get pod lorgen-launcher -o jsonpath='{.status.phase}')"
  if [ "$phase" = "Succeeded" ] || [ "$phase" = "Failed" ]; then break; fi
  sleep 5
done

echo "=== prepare (init container) ==="
kubectl logs pod/lorgen-launcher -c prepare || true
echo "=== nextflow launcher ==="
kubectl logs pod/lorgen-launcher -c nextflow || true
echo "Launcher phase: $phase"

if [ "$phase" = "Succeeded" ]; then
  echo "Pods in the namespace (Nextflow created one per task):"
  kubectl get pods
fi
[ "$phase" = "Succeeded" ]
