kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: vault-token
type: Opaque
data:
  token: $(echo -n "$VAULT_TOKEN" | base64 -w0)
EOF
