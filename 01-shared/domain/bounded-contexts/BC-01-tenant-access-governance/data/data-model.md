---
status: accepted
maturity: BASELINED
scope: v1
owner: data
last-reviewed: 2026-09-20
---

# BC-01 target relational model

TARGET logical ownership in shared PostgreSQL. Full import source:
[target-relational-model.sql](target-relational-model.sql).
Visual ERD: [PlantUML](database-diagram.puml) · [SVG](database-diagram.svg) · [PNG](database-diagram.png).

| Table | PK | Same-owner FK | Scope / uniqueness |
|---|---|---|---|
| `tenant` | `tenant_id` | — | global tenant key; `slug` unique |
| `workspace` | `workspace_id` | `tenant_id -> tenant` | tenant 1:1; `tenant_id, name` unique |
| `human_identity` | `human_identity_id` | — | global identity; normalized email unique |
| `company_onboarding_request` | `request_id` | tenant, requested identity | tenant-scoped; status transition |
| `workforce_membership` | `membership_id` | workspace, human identity | workspace + identity unique |
| `role_definition` | `role_id` | workspace | workspace + code unique |
| `capability_definition` | `capability_id` | — | global capability code unique |
| `membership_role` | `assignment_id` | membership/role ID FKs and same-Workspace trigger | workspace-scoped bridge; membership + role must share Workspace |
| `role_capability` | `role_capability_id` | role, capability | pair unique |
| `membership_capability_override` | `override_id` | membership, capability | pair unique; `ALLOW/DENY` check |

Aggregate roots store scope where applicable; membership-role links derive scope. SQL
has NOT NULL, status/amount checks, optimistic `version` on mutable roots and
indexes for scope/status/onboarding lookup. Deployment must apply tenant and
workspace RLS; SQL deliberately stays portable and does not invent policies.

`human_identity` and `capability_definition` are global exceptions.
`role_definition` is a Workspace-scoped Aggregate Root; no global role template
is represented in the current TARGET. No cross-BC FK is declared; future BC
references use stable IDs. `membership_role` links independently scoped Membership and Role roots by identity. The same-Workspace trigger verifies scope before writing and immutable parent Workspace identifiers keep the link valid. The Tenant is parent-derived through Workspace. `role_capability`
and `membership_capability_override` are root-owned simple children and derive
scope through their parent rather than duplicating it. Membership, role
assignment and authorization decisions are mutable; audit/event history is
append-only in Shared Technical / BC-11 projections.

AS-IS anchors: `iam.user_account`, `password_credential`, `refresh_session`,
`tenant_management.tenant`, `workspace`, membership/role/permission tables and
onboarding tables. KEEP identity/security semantics; REFINE ownership into the
target aggregates. See [AS-IS reconstruction](../../../../data/as-is-reconstruction.md).
