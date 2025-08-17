

# create cluster
k3d cluster delete supermegacluster
k3d cluster create supermegacluster \
    -p "80:80@loadbalancer" \
    -p "443:443@loadbalancer" \
    --k3s-arg "--disable=traefik@server:0"  --agents 2 \
    --k3s-node-label "topology.kubernetes.io/zone=us-east-1a@server:0" \
    --k3s-node-label "topology.kubernetes.io/zone=us-east-1b@agent:0" \
    --k3s-node-label "topology.kubernetes.io/zone=us-east-1c@agent:1"
kubectl cluster-info


# patching - adds *.localtest.me to any service from cluster as example k8s service "abcservice" will be available with name abcservice.localtest.me
sleep 30
kubectl -n kube-system delete addon coredns
kubectl patch configmap coredns -n kube-system --patch "$(cat coredns/patch.json)"
kubectl -n kube-system rollout restart deploy coredns


# generate secrets

cd ./pki
./gen-tls.sh
cd ..


kubectl create secret tls tls-server --cert ./pki/server1.crt --key ./pki/server1.key
kubectl create secret tls tls-ca --cert ./pki/ca.crt --key ./pki/ca.key

vault/
└── userconfig
    ├── tls-ca
    │   ├── tls.crt
    │   └── tls.key
    └── tls-server
        ├── tls.crt
        └── tls.key

helm repo add ingress-nginx-repo https://kubernetes.github.io/ingress-nginx

helm install ingress-nginx -f  nginx/values.yaml --version '4.6.0' --set controller.image.tag=1.10.0  ingress-nginx-repo/ingress-nginx

helm repo add hashicorp https://helm.releases.hashicorp.com

helm uninstall vault
helm upgrade --install vault -f  values.yaml  --create-namespace    hashicorp/vault


rm -f init-result.txt
kubectl exec --stdin=true --tty=true  vault-0 -- vault operator init > init-result.txt

cat init-result.txt | grep "Key 1" |awk '{print "kubectl exec -it vault-0 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh
cat init-result.txt | grep "Key 2" |awk '{print "kubectl exec -it vault-0 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh
cat init-result.txt | grep "Key 3" |awk '{print "kubectl exec -it vault-0 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh


cat init-result.txt | grep "Key 1" |awk '{print "kubectl exec -it vault-1 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh
cat init-result.txt | grep "Key 2" |awk '{print "kubectl exec -it vault-1 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh
cat init-result.txt | grep "Key 3" |awk '{print "kubectl exec -it vault-1 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh


cat init-result.txt | grep "Key 1" |awk '{print "kubectl exec -it vault-2 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh
cat init-result.txt | grep "Key 2" |awk '{print "kubectl exec -it vault-2 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh
cat init-result.txt | grep "Key 3" |awk '{print "kubectl exec -it vault-2 -- vault operator unseal "$4}' | sed -r "s/\x1B\[[0-9;]*[a-zA-Z]//g" | sh


VAULT_SKIP_VERIFY=true VAULT_ADDR=https://vault.localtest.me/ VAULT_TOKEN=$(cat init-result.txt  | grep "Initial Root Token" | cut -f 2 -d":" | tr -d '[:space:]')$ vault  operator raft list-peers
