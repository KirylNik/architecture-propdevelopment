#!/bin/bash
set -e

bind_cluster_role() {
  kubectl create clusterrolebinding "$2-$1" --clusterrole="$1" --group="$2" --dry-run=client -o yaml | kubectl apply -f -
}

bind_cluster_role cluster-viewer viewers
bind_cluster_role cluster-viewer operators
bind_cluster_role cluster-operator operators
bind_cluster_role security-admin security

for ns in sales housing finance data; do
  kubectl create rolebinding operators --clusterrole=workload-operator --group=operators -n "$ns" --dry-run=client -o yaml | kubectl apply -f -
  kubectl create rolebinding "$ns-developers" --role=developer --group="$ns-developers" -n "$ns" --dry-run=client -o yaml | kubectl apply -f -
done
