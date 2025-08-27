## (re)create cluster

k3d cluster delete supermegacluster

k3d cluster create supermegacluster \
    -p "80:80@loadbalancer" \
    -p "443:443@loadbalancer" \
    --k3s-arg "--disable=traefik@server:0"  --agents 2 \
    --k3s-node-label "topology.kubernetes.io/zone=us-east-1a@server:0" \
    --k3s-node-label "topology.kubernetes.io/zone=us-east-1b@agent:0" \
    --k3s-node-label "topology.kubernetes.io/zone=us-east-1c@agent:1"

kubectl cluster-info


## patching - adds *.localtest.me to any service from cluster as example k8s service "abcservice" will be available with name abcservice.localtest.me

sleep 30

kubectl -n kube-system delete addon coredns

kubectl patch configmap coredns -n kube-system --patch "$(cat coredns/patch.json)"

kubectl -n kube-system rollout restart deploy coredns


## generate secrets

cd ./pki

./gen-tls.sh

cd ..

## (re)create tls certs

kubectl delete secret tls-server

kubectl delete secret tls-ca

kubectl create secret tls tls-server --cert ./pki/server1.crt --key ./pki/server1.key

kubectl create secret tls tls-ca --cert ./pki/ca.crt --key ./pki/ca.key

```
##files will be created in vault pods in future
##vault/
##└── userconfig
##....├── tls-ca
##....│   ├── tls.crt
##....│   └── tls.key
##....└── tls-server
##........├── tls.crt
##........└── tls.key
```

## install ingress
helm repo add ingress-nginx-repo https://kubernetes.github.io/ingress-nginx

helm install ingress-nginx -f  nginx/values.yaml --version '4.6.0' --set controller.image.tag=1.10.0  ingress-nginx-repo/ingress-nginx

## install vault
helm repo add hashicorp https://helm.releases.hashicorp.com

helm uninstall vault

helm upgrade --install --version '0.30.0' vault -f  values.yaml  --create-namespace    hashicorp/vault

## wait for create deployment
sleep 300

## init vault
kubectl exec --stdin=true --tty=true  vault-0 -- vault operator init > init-result.txt

cat init-result.txt

## unseal vault
cat init-result.txt | grep "Key 1" |awk '{print "kubectl exec -it vault-0 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

cat init-result.txt | grep "Key 2" |awk '{print "kubectl exec -it vault-0 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

cat init-result.txt | grep "Key 3" |awk '{print "kubectl exec -it vault-0 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh


cat init-result.txt | grep "Key 1" |awk '{print "kubectl exec -it vault-1 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

cat init-result.txt | grep "Key 2" |awk '{print "kubectl exec -it vault-1 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

cat init-result.txt | grep "Key 3" |awk '{print "kubectl exec -it vault-1 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh


cat init-result.txt | grep "Key 1" |awk '{print "kubectl exec -it vault-2 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

cat init-result.txt | grep "Key 2" |awk '{print "kubectl exec -it vault-2 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

cat init-result.txt | grep "Key 3" |awk '{print "kubectl exec -it vault-2 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh

## export values
export VAULT_TOKEN=$(cat -n init-result.txt  | grep "Initial Root Token" | cut -f 2 -d":" | cut -c2- | rev | cut -c6- | rev)
export VAULT_SKIP_VERIFY=true
export VAULT_ADDR=https://vault.localtest.me/

## check
vault  operator raft list-peers
vault status

## install external-secrets
helm repo add external-secrets https://charts.external-secrets.io

helm install --version '0.19.2' external-secrets \
   external-secrets/external-secrets \
    -n external-secrets \
    --create-namespace

vault secrets enable -path=secret kv-v2

vault kv put secret/foo my-value=s3cr3t

vault token lookup

#################333
##create external-secrets objects

sleep 300
external-secrets/secret.sh

k apply -f ./external-secrets/secretstore.yaml

k apply -f ./external-secrets/externalsecret.yaml
#################333

vault auth enable kubernetes
vault write auth/kubernetes/config \
  kubernetes_host=https://$KUBERNETES_SERVICE_HOST:$KUBERNETES_SERVICE_PORT

vault write auth/kubernetes/role/demo \
  bound_service_account_names=* \
  bound_service_account_namespaces=* \
  policies=default \
  ttl=1h

k apply -f external-secrets-gitops-example/manifests/app/external-secret-db.yml

k apply -f external-secrets-gitops-example/manifests/app/


# https://github.com/patsevanton/vault-external-secrets-operator


cd tf
terraform init
terraform apply -auto-approve
cd ..
