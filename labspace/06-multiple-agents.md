# Lab 6 · Multiple Agents at Scale

> ⏱️ ~15 minutes · *Goal: run several agents in parallel, each isolated and
> scoped — and give them a governed tool surface via the MCP Gateway.*
>
> 🖥️ `sbx` commands run **on your laptop**; the MCP Gateway demo runs **in the
> labspace**.

Real teams don't run one agent — they run a fleet: one fixing a bug, one writing
tests, one reviewing dependencies. The whole point of microVM isolation is that
each can run **autonomously and in parallel** without stepping on the others or on
you.

## Step 1 · Fan out, with different permissions per agent

Each sandbox is independent, so you can give each agent exactly the access its job
needs. Start three, scoped differently:

```bash no-run-button
# A coder with normal dev-site access, working on a private clone
sbx run --clone --name fixer claude

# A test-writer, same isolation
sbx run --clone --name tester claude

# A dependency reviewer — give this one the tightest policy
sbx run --clone --name auditor claude
```

Check the fleet:

```bash no-run-button
sbx ls
```

Three microVMs, three kernels, three Docker daemons, three network boundaries.
Lock the `auditor` down hard — it only needs to read code, never reach the network:

```bash no-run-button
# (run while the auditor's policy is active)
sbx policy ls
```

> [!TIP]
> **Least privilege per agent** is trivial here because isolation is the default.
> The blast radius of any one agent is its own VM — so "what if the test-writer goes
> rogue?" has a boring answer: it can't reach the coder, your host, or the network
> beyond its allowlist.

## Step 2 · Give agents a governed tool surface (MCP Gateway)

Agents become far more useful when they can call **tools** — query a database,
fetch a page, hit an internal API. The **Model Context Protocol (MCP)** is the
standard for that, and the **Docker MCP Gateway** exposes those tools over a
single, controlled endpoint instead of letting every agent wire up bespoke,
unaudited integrations.

This part runs **in the labspace.** Confirm the gateway tooling is available:

```bash
docker mcp --help
```

List the catalog of MCP servers you can offer agents:

```bash
docker mcp catalog ls
```

> [!NOTE]
> The MCP Gateway is the *tool-side* analog of the network policy. The network
> policy governs **where the agent can connect**; the MCP Gateway governs **which
> tools the agent can call** — one auditable place to grant, scope, and revoke
> capabilities across your whole fleet.

## Step 3 · The pattern — agents as governed microservices

Put the two halves together and you have a scalable model:

```mermaid
graph TD
    subgraph Fleet[Agent fleet — each in its own microVM]
        F[fixer] 
        T[tester]
        A[auditor]
    end
    F & T & A -->|tools| MCP[MCP Gateway<br/>scoped, audited]
    F & T & A -->|outbound| NP[Network policy<br/>default-deny]
    MCP --> Tools[(DBs · APIs · web)]
```

- **Isolation** comes from the microVM (per-agent kernel, daemon, filesystem).
- **Network governance** comes from the policy (default-deny + allowlist).
- **Capability governance** comes from the MCP Gateway (which tools, scoped).
- **Identity governance** comes from keychain secrets injected by the proxy.

Each agent is a modular, isolated, governed unit — *agents as the new
microservices*. You can scale to dozens without scaling the risk, because every
guardrail is applied by the platform, not by hoping each agent behaves.

## ✅ Recap

You ran a fleet of agents in parallel, each in its own microVM with its own
permissions, and saw how the MCP Gateway gives them a single governed tool surface.
Combined with network policy and keychain secrets, that's autonomy at team scale —
with visibility and control intact.
