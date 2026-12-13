# Migration Strategy Analysis

This document contains the detailed examination of the different migration strategies analyzed during the architecture review.

## Topic 4: Migration Order & Safety (Analysis)

### Strategy Options

#### Option A: The "Functionality Cutover" (Modular Migration)
Instead of migrating "Users" or "Tenants," you migrate **Capabilities**. 

*   **The Mechanism:** You identify independent modules within the CRM (e.g., *Notifications*, *Activity Logs*, *CRM Feed*, *Contact Management*). You route traffic to the New API for specific endpoints while leaving others on the Legacy API.
*   **Rationale:** It minimizes the blast radius. If the "Notification" logic in the new system has a bug, the "Contact Management" (which users rely on for core work) remains functional on the old system.
*   **Technical Challenge:** The frontend and the routing layer must be "feature-aware." You lose the simplicity of "User A is on Version 2." Instead, "User A is on Version 2 for Notifications, but Version 1 for Contacts."

#### Option B: The "Account/Tenant Canary" (Segmented Migration)
You split the migration by your unit of tenancy (e.g., `TenantId`).

*   **The Mechanism:** Using a Load Balancer or a Routing Gateway, you inspect the header/body of a request. If `TenantId: 123` is in the "Canary Group," it routes to the New API.
*   **Rationale:** It provides a consistent source of truth for each customer and minimizes "Split-Brain" risk.
*   **Technical Challenge:** **Cross-Tenant Interaction.** If a user in a "New" tenant can interact with a user in a "Legacy" tenant (e.g., shared workspaces), you have a "Cross-Tenant" interaction, and Option 2 fails.
*   **Best for:** Standard multi-tenant B2B SaaS with clear boundaries.

#### Option C: The "Shadow Write" (Dark Launch / Comparison)
This is the gold standard for high-risk migrations.

*   **The Mechanism:** You deploy the New API. It receives 100% of the traffic (or a 10% sample). It performs all calculations and writes to the *New* Database. However, it also sends a "Shadow" update to the *Legacy* Database (or a mock of it).
*   **Rationale:** You are running the new system in production with real-world data, but the results are not "official." You run a background process that compares the New DB state with the Legacy DB state.
*   **Success Metric:** You look for a 99.99% match rate. If you see discrepancies, you fix the New System's logic *before* you ever flip the switch for the user.
*   **Technical Challenge:** It is expensive and requires high observability. You need a "Comparison Engine" that can log and alert on mismatches without slowing down the user's request.

---

### Final Decision: Option 2 (Account/Tenant Canary)

The following constraints apply to this decision:
1.  **Cross-Talk Audit:** Confirm zero shared global states/tables accessible across the New/Legacy boundary.
2.  **Weighted Sampling:** The 10% canary must be weighted by data volume/activity, not just count.
3.  **Referential Integrity:** Shared master data (e.g., Global Product Catalogs) must be accessible by both systems.
