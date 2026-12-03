##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#       WebSite: https://cloudops.works
#     Distributed Under Apache v2.0 License
#

## IAM users trusted by the publisher roles.
# When account_id is empty the users are looked up in the current account,
# otherwise the role trust policies point to the users in the given account (the HUB account).
#
# usernames:                                          # (Optional) IAM user names trusted by the publisher roles. Default: {}.
#   account_id: ""                                    # (Optional) AWS account ID that owns the users; empty means the current account. Default: "".
#   preview_publisher: "eks-preview-publisher"        # (Optional) User assuming the EKS preview publisher role. Default: "eks-preview-publisher".
#   terraform: "terraform-access"                     # (Optional) User assuming the Terraform, EKS, Lambda, Beanstalk, Device Farm and S3 publisher roles. Default: "terraform-access".
#   build_publisher: "build-publisher"                # (Optional) User assuming the build publisher role. Default: "build-publisher".
variable "usernames" {
  description = "(Optional) IAM user names trusted by the publisher roles. Default: {}."
  type = object({
    account_id        = optional(string, "")
    preview_publisher = optional(string, "eks-preview-publisher")
    terraform         = optional(string, "terraform-access")
    build_publisher   = optional(string, "build-publisher")
  })
  default = {}
}

## Lambda publisher role.
# Setting a bucket name creates the Lambda publisher role with access to that existing S3 bucket.
#
# lambda_bucket_name: ""                              # (Optional) Existing S3 bucket holding Lambda deployment packages; empty skips the Lambda publisher role. Default: "".
variable "lambda_bucket_name" {
  description = "(Optional) Existing S3 bucket for Lambda deployment packages; empty skips the Lambda publisher role. Default: \"\"."
  type        = string
  default     = ""
}

# apideploy_bucket_name: ""                           # (Optional) Existing S3 bucket for API Gateway deployment artifacts. Default: "".
variable "apideploy_bucket_name" {
  description = "(Optional) Existing S3 bucket for API Gateway deployment artifacts. Default: \"\"."
  type        = string
  default     = ""
}

## Elastic Beanstalk publisher role.
# The role is created only when both bucket_name and service_role_name are set.
#
# beanstalk:                                          # (Optional) Elastic Beanstalk publisher settings. Default: {}.
#   bucket_name: ""                                   # (Optional) Existing S3 bucket for Beanstalk application versions; empty skips the role. Default: "".
#   service_role_name: "aws-elasticbeanstalk-service-role" # (Optional) Existing Beanstalk service role name. Default: "aws-elasticbeanstalk-service-role".
#   additional_buckets: []                            # (Optional) Extra S3 bucket names the publisher can access. Default: [].
#   additional_pass_roles: []                         # (Optional) Extra IAM role ARNs the publisher can pass to Beanstalk. Default: [].
variable "beanstalk" {
  description = "(Optional) Elastic Beanstalk publisher settings. Default: {}."
  type = object({
    bucket_name           = optional(string, "")
    service_role_name     = optional(string, "aws-elasticbeanstalk-service-role")
    additional_buckets    = optional(list(string), [])
    additional_pass_roles = optional(list(string), [])
  })
  default = {}
}

## ArgoCD management roles.
# On the HUB with eks.enabled, a role is created for the ArgoCD service accounts (IRSA).
# On a spoke, a role is created when role_arns lists the HUB ArgoCD roles allowed to assume it.
#
# argocd:                                             # (Optional) ArgoCD role settings. Default: {}.
#   namespace: "argocd"                               # (Optional) Kubernetes namespace where ArgoCD runs. Default: "argocd".
#   cluster_name: ""                                  # (Optional) EKS cluster name hosting ArgoCD. Default: "".
#   controller_serviceaccount_name: "argocd-application-controller" # (Optional) ArgoCD application controller service account. Default: "argocd-application-controller".
#   server_serviceaccount_name: "argocd-server"       # (Optional) ArgoCD server service account. Default: "argocd-server".
#   role_arns: []                                     # (Optional) HUB ArgoCD role ARNs trusted by the spoke role. Default: [].
variable "argocd" {
  description = "(Optional) ArgoCD role settings. Default: {}."
  type = object({
    namespace                      = optional(string, "argocd")
    cluster_name                   = optional(string, "")
    controller_serviceaccount_name = optional(string, "argocd-application-controller")
    server_serviceaccount_name     = optional(string, "argocd-server")
    role_arns                      = optional(list(string), [])
  })
  default = {}
}

## DNS manager role.
# On the HUB, enabled creates the DNS manager role trusted by role_arns.
# On a spoke, role_arns grants AssumeRole to the HUB DNS manager role.
#
# dns_manager:                                        # (Optional) DNS manager settings. Default: {}.
#   enabled: false                                    # (Optional) Create the DNS manager role on the HUB. Default: false.
#   role_arns: []                                     # (Optional) Role ARNs for the DNS manager trust or AssumeRole grant. Default: [].
variable "dns_manager" {
  description = "(Optional) DNS manager settings. Default: {}."
  type = object({
    enabled   = optional(bool, false)
    role_arns = optional(list(string), [])
  })
  default = {}
}

## SSM Session Manager encryption policy.
# Setting logs_bucket_name creates a policy granting access to the logs bucket and the KMS key.
#
# ssm_session_manager:                                # (Optional) SSM Session Manager settings. Default: {}.
#   logs_bucket_name: ""                              # (Optional) Existing S3 bucket for session logs; empty skips the policy. Default: "".
#   kms_key_arn: ""                                   # (Optional) KMS key ARN used to encrypt sessions. Default: "".
variable "ssm_session_manager" {
  description = "(Optional) SSM Session Manager settings. Default: {}."
  type = object({
    logs_bucket_name = optional(string, "")
    kms_key_arn      = optional(string, "")
  })
  default = {
    logs_bucket_name = ""
    kms_key_arn      = ""
  }
}

# dms_enabled: false                                  # (Optional) Create the DMS secrets reader and data migrations roles. Default: false.
variable "dms_enabled" {
  description = "(Optional) Create the DMS (Database Migration Service) roles. Default: false."
  type        = bool
  default     = false
}

## EKS publisher role.
# enabled creates the EKS publisher role; it is also required for the HUB ArgoCD and Hoop roles.
# Each cluster in the list must exist and have an IAM OIDC provider.
#
# eks:                                                # (Optional) EKS settings. Default: {}.
#   enabled: false                                    # (Optional) Create the EKS publisher role. Default: false.
#   clusters:                                         # (Optional) EKS clusters the roles are bound to. Default: [].
#     - name: "my-cluster"                            # (Required) EKS cluster name.
#       excluded: false                               # (Optional) Exclude this cluster. Default: false.
variable "eks" {
  description = "(Optional) EKS settings. Default: {}."
  type = object({
    enabled = optional(bool, false)
    clusters = optional(list(
      object({
        name     = string
        excluded = optional(bool, false)
      })
    ), [])
  })
  default = {}
}

# s3:                                                 # (Optional) S3 static content publisher settings. Default: {}.
#   enabled: false                                    # (Optional) Intended switch for the S3 static content publisher role; currently not honored, the role is always created. Default: false.
variable "s3" {
  description = "(Optional) S3 static content publisher settings. Default: {}."
  type = object({
    enabled = optional(bool, false)
  })
  default = {}
}

## Hoop agent role.
# Created only when both eks.enabled and hoop.enabled are true.
#
# hoop:                                               # (Optional) Hoop agent settings. Default: {}.
#   enabled: false                                    # (Optional) Create the Hoop agent role. Default: false.
#   namespace: "hoopagent"                            # (Optional) Kubernetes namespace of the Hoop agent. Default: "hoopagent".
#   serviceaccount_name: "hoopagent"                  # (Optional) Hoop agent service account. Default: "hoopagent".
variable "hoop" {
  description = "(Optional) Hoop agent settings. Default: {}."
  type = object({
    enabled             = optional(bool, false)
    namespace           = optional(string, "hoopagent")
    serviceaccount_name = optional(string, "hoopagent")
  })
  default = {}
}

# secrets_manager_arns: []                            # (Optional) Secrets Manager secret ARNs readable by the database secrets policy; empty skips it. Default: [].
variable "secrets_manager_arns" {
  description = "(Optional) Secrets Manager secret ARNs for the database secrets policy. Default: []."
  type        = list(string)
  default     = []
}

# lambda_pass_role_arns: []                           # (Optional) IAM role ARNs the Lambda publisher can pass to functions. Default: [].
variable "lambda_pass_role_arns" {
  description = "(Optional) IAM role ARNs the Lambda publisher can pass. Default: []."
  type        = list(string)
  default     = []
}

# service_linked_roles: []                            # (Optional) AWS service names to create service-linked roles for, e.g. "elasticbeanstalk.amazonaws.com". Default: [].
variable "service_linked_roles" {
  description = "(Optional) AWS service names to create service-linked roles for. Default: []."
  type        = list(string)
  default     = []
}

## IAM groups for the publisher users.
# Created on the HUB only. Each group is allowed to assume the listed roles in the listed accounts.
#
# groups:                                             # (Optional) Publisher group settings. Default: {}.
#   preview_publisher:                                # (Optional) Preview publisher group. Default: name "eks-preview-publisher", no roles.
#     name: "eks-preview-publisher"                   # (Required) Group name.
#     roles:                                          # (Required) Roles the group can assume.
#       - account_id: "123456789012"                  # (Required) AWS account ID of the roles.
#         role_names: ["role1"]                       # (Required) Role names in that account.
#   terraform:                                        # (Optional) Terraform access group. Default: name "terraform-access", no roles.
#     name: "terraform-access"                        # (Required) Group name.
#     roles:                                          # (Required) Roles the group can assume.
#       - account_id: "123456789012"                  # (Required) AWS account ID of the roles.
#         role_names: ["role1"]                       # (Required) Role names in that account.
#   build_publisher:                                  # (Optional) Build publisher group. Default: name "terraform-access", no roles.
#     name: "build-publisher"                         # (Required) Group name.
#     roles:                                          # (Required) Roles the group can assume.
#       - account_id: "123456789012"                  # (Required) AWS account ID of the roles.
#         role_names: ["role1"]                       # (Required) Role names in that account.
variable "groups" {
  description = "(Optional) Publisher group settings, applied on the HUB only. Default: {}."
  type = object({
    preview_publisher = optional(object({
      name = string
      roles = list(object({
        account_id = string
        role_names = list(string)
      }))
      }), {
      name  = "eks-preview-publisher"
      roles = []
    })
    terraform = optional(object({
      name = string
      roles = list(object({
        account_id = string
        role_names = list(string)
      }))
      }), {
      name  = "terraform-access"
      roles = []
    })
    build_publisher = optional(object({
      name = string
      roles = list(object({
        account_id = string
        role_names = list(string)
      }))
      }), {
      name  = "terraform-access"
      roles = []
    })
  })
  default = {}
}

# device_farm_enabled: false                          # (Optional) Create the Device Farm publisher role. Default: false.
variable "device_farm_enabled" {
  description = "(Optional) Create the Device Farm publisher role. Default: false."
  type        = bool
  default     = false
}
