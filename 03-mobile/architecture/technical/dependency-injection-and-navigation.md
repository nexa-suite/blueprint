---
status: accepted
maturity: BASELINED
scope: v1
owner: architecture
last-reviewed: 2026-09-20
---

# Mobile composition, DI and navigation

Each client has one explicit composition root. It assembles API adapters,
repository implementations, secure-session/context support, feature routes and
platform adapters without making the client an authority for tenant or business
state.

- Operations Flutter assembles access, session and feature adapters in its
  application and workspace composition. Each feature renders ViewModel state
  with scoped navigation. The retired Kotlin client historically used Hilt and Navigation 3
  `1.1.x`; its Compose screens use ViewModels and UDF.
- Buyer uses `provider` for composition/state and `go_router` for route
  composition. Views/Widgets call ViewModels and immutable Commands rather
  than repositories or platform adapters directly.
- Navigation must preserve authorized context, surface unavailable/stale state,
  and never manufacture permissions from a deep link or cached route argument.

Framework composition is construction guidance, not proof that either client,
route graph or dependency graph has been implemented.
