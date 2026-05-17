# Multi-Tenant SaaS Platform

## Idempotency

Terraform resources are declarative and state-driven. If the onboarding workflow runs twice for the same tenant, Terraform detects that the PostgreSQL database, IAM roles, and Secrets Manager secrets already exist and does not recreate them.

Kubernetes resources are applied using kubectl apply, which is idempotent. Existing namespaces, RBAC objects, and ExternalSecrets are updated only if their manifests changed.

## Scaling To 50 Tenants

The workflow does not require modification for additional tenants. Add a new tenant entry to tenants.yaml and the workflow automatically provisions infrastructure for that tenant.

This can be extended using:

- Terraform for_each
- Helm templates
- Kustomize overlays
- GitOps automation

## Security Benefit Of Secret-Scoped IAM

If a pod is compromised and the IAM role is scoped to only one tenant secret, the attacker can access only that tenant's credentials.

Without secret-level scoping, an attacker with project-wide Secrets Manager permissions could enumerate and retrieve credentials for every tenant in the system.

## Why Network Policies Alone Are Not Enough

NetworkPolicies restrict network traffic but do not control IAM permissions, Kubernetes API access, or secret retrieval.

An attacker who compromises a pod may still access cloud APIs, mounted credentials, or Kubernetes secrets unless IAM, RBAC, and secret isolation are also enforced.

## Real Scenario PR Diff Would Catch

A developer accidentally changes a Kubernetes Service selector label from:

```yaml
app: payments