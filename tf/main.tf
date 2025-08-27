
# resource "vault_generic_secret" "example" {
#   path = "secret/foo"

#   data_json = jsonencode(
#     {
#       "foo"   = "bar",
#       "pizza" = "cheese"
#     }
#   )
# }

resource "vault_generic_secret" "example" {
  path = "secret/data/postgres"

  data_json = jsonencode(
    {
      "POSTGRES_USER"   = "admin",
      "POSTGRES_PASSWORD" = "123456"
    }
  )
}




# # Allow azure app static passwords reading
# path "azure/creds/k8s-{{ identity.entity.aliases.${accessor}.metadata.service_account_namespace }}-{{ identity.entity.aliases.${accessor}.metadata.service_account_name }}-*" {
#   capabilities = ["read"]
# }

# # Allow k8s pod access secrets (based on namespace and service account name)
# path "kv/data/k8s/{{ identity.entity.aliases.${accessor}.metadata.service_account_namespace }}/{{ identity.entity.aliases.${accessor}.metadata.service_account_name }}/*" {
#   capabilities = ["read"]
# }

# # Allow db static passwords reading
# path "database/static-creds/k8s-{{ identity.entity.aliases.${accessor}.metadata.service_account_namespace }}-{{ identity.entity.aliases.${accessor}.metadata.service_account_name }}-*" {
#   capabilities = ["read"]
# }

# # Allow azure app static passwords reading
# path "azure/creds/k8s-{{ identity.entity.aliases.${accessor}.metadata.service_account_namespace }}-{{ identity.entity.aliases.${accessor}.metadata.service_account_name }}-*" {
#   capabilities = ["read"]
# }
