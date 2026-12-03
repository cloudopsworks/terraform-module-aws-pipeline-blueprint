##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

output "iam_roles" {
  description = "IAM roles created by the blueprint, as returned by the iam-roles-policies module."
  value       = module.blueprint.iam_roles
}

output "iam_policies" {
  description = "IAM managed policies created by the blueprint, as returned by the iam-roles-policies module."
  value       = module.blueprint.iam_policies
}

output "service_linked_roles" {
  description = "Service-linked roles created from the service_linked_roles input."
  value       = module.blueprint.service_linked_roles
}
