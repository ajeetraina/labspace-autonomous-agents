# Lab 5 · Guardrails & the Golden Path

> ⏱️ ~20 minutes · *Goal: turn one developer's safe setup into a repeatable,
> governed golden path for the whole org.*
>
> 🖥️ All `sbx` commands here run **on your laptop**.

A sandbox that's safe for *you* isn't a strategy. A strategy is a **golden path**:
the same isolation, network policy, and secret handling, applied consistently to
every agent and every developer — so security gets confidence and developers get
zero extra friction.

## Step 1 · Tighten the network policy

Switch the `catalog` sandbox's posture to **Locked Down** and watch the agent lose
network — then grant back exactly what the task needs, nothing more.

Inspect the current rules:

```bash no-run-button
sbx policy ls
```

Now ask the agent (in the sandbox) to run `npm ci`. Under Locked Down it will
**fail** — the registry is blocked. That failure is the guardrail working. Allow
just the hosts the build legitimately needs:

```bash no-run-button
sbx policy allow network registry.npmjs.org
sbx policy allow network dhi.io
```

Re-run the install — it now succeeds, and *only* those hosts are reachable. An
agent that goes off-script and tries to reach a random endpoint is simply blocked.

> [!TIP]
> Default-deny + an explicit allowlist is the same principle as a hardened image:
> the agent can reach what the job needs and nothing else. This is your auditable
> network boundary.

## Step 2 · Secrets the agent can use but never see

You already stored your Anthropic key in the OS keychain in Lab 2. The point worth
internalizing: the **credential never enters the VM**. The host-side proxy injects
it into outbound API calls. So even if the agent (or a dependency it pulls) is
compromised, there's no plaintext key on disk or in the sandbox to steal.

```bash no-run-button
sbx secret set -g anthropic     # in keychain, injected by the proxy at request time
```

That's the difference between "the agent has my key" and "the agent can *use* my
key, under policy, without holding it."

## Step 3 · Clone mode — protect the source itself

For untrusted or fully-autonomous runs, don't even give the agent write access to
your working copy. **Clone mode** keeps a private Git clone *inside* the microVM and
mounts your host repo **read-only**:

```bash no-run-button
sbx rm catalog
sbx run --clone --name catalog claude
```

The agent works on its private clone; you review and merge its branch deliberately.
Your real working tree can't be corrupted by a runaway agent.

## Step 4 · Make it a golden path

Everything so far — microVM isolation, a default network policy, keychain secrets,
clone mode, the Product Catalog repo — *is* the golden path. To roll it out:

1. **Standardize the entry command.** Every developer starts agents the same way:

    ```bash no-run-button
    sbx run --clone --name catalog claude
    ```

2. **Standardize the policy.** Set the org default to **Balanced** or **Locked
   Down**, with a known allowlist (`registry.npmjs.org`, `dhi.io`, your internal
   registry).

3. **Centralize governance.** Org admins can centrally manage sandbox network and
   filesystem policies from the **Docker Admin Console**, so the guardrails aren't
   left to each developer to remember.

4. **Document the contract.** "Agents run in `sbx`. Network is default-deny. Secrets
   live in the keychain. Source is cloned, not mutated. Images ship from DHI." That
   one paragraph is your AI-development security posture.

```mermaid
graph LR
    Dev[Any developer] --> G[Golden path:<br/>sbx run --clone claude]
    G --> Pol[Default-deny network<br/>+ allowlist]
    G --> Sec[Keychain secrets<br/>via proxy]
    G --> Clone[Read-only source<br/>private clone]
    Pol & Sec & Clone --> Out[Reviewable branch<br/>DHI-based image]
```

> [!IMPORTANT]
> The golden path means a new developer — or a new *agent* — inherits your entire
> security posture by running one command. That's how you scale autonomy without
> scaling risk.

## ✅ Recap

You tightened the network to default-deny with a minimal allowlist, confirmed
secrets stay out of the VM, isolated the source with clone mode, and assembled it
all into a repeatable golden path with central governance. Next: running *several*
agents at once, each with the right permissions.
