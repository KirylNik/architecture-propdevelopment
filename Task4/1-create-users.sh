#!/bin/bash
set -e
cd "$(dirname "$0")"
mkdir -p certs

create_user() {
  local user=$1 group=$2

  openssl genrsa -out "certs/$user.key" 2048
  openssl req -new -key "certs/$user.key" -out "certs/$user.csr" -subj "/CN=$user/O=$group"

  kubectl delete csr "$user" --ignore-not-found
  kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: $user
spec:
  request: $(base64 < "certs/$user.csr" | tr -d '\n')
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 2592000
  usages:
    - client auth
YAML
  kubectl certificate approve "$user"

  until [ -n "$(kubectl get csr "$user" -o jsonpath='{.status.certificate}')" ]; do
    sleep 1
  done
  kubectl get csr "$user" -o jsonpath='{.status.certificate}' | base64 --decode > "certs/$user.crt"

  kubectl config set-credentials "$user" --client-key="certs/$user.key" --client-certificate="certs/$user.crt" --embed-certs=true
  kubectl config set-context "$user" --cluster="$CLUSTER" --user="$user"
}

CLUSTER=$(kubectl config view --minify -o jsonpath='{.clusters[0].name}')

create_user olga viewers
create_user pavel operators
create_user irina security
create_user anton sales-developers
