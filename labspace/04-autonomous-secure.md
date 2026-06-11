# Lab 4 · Autonomous Hardening

> ⏱️ ~15 minutes · *Goal: reduce software supply-chain risk — with the agent doing
> the work and Docker Hardened Images as the destination.*
>
> 🖥️ The agent prompts run **on your laptop**. The **Docker Scout** scan in Step 1
> runs **here in the labspace** so the whole room sees the same starting CVEs.

Autonomous coding is only safe if what the agent ships is safe. The Product Catalog
image starts on a fat base with a long CVE list. In this lab the agent shrinks the
attack surface and migrates to a **Docker Hardened Image (DHI)** — the supply-chain
guardrail this workshop is about.

## Step 1 · Establish the baseline (in the labspace)

Run this **in the labspace terminal on the right** so everyone sees the same
numbers. Build the image and scan it with Docker Scout:

```bash
cd catalog-service-node && docker build -t catalog-service:base . && \
  docker scout cves catalog-service:base
```

Note the count of Critical/High vulnerabilities and the image size. This is the
"before" picture — the risk a naive autonomous agent would happily ship.

## Step 2 · Let the agent harden it (on your laptop)

Back in your `sbx run claude` session, hand it the hardening goal:

```text no-run-button
Harden this app's Dockerfile to reduce vulnerabilities and attack surface:
1. Migrate the base image to a Docker Hardened Image (dhi.io/node).
2. Run as a non-root user, drop unnecessary packages, and use a multi-stage build
   so the final stage contains only what's needed to run.
3. Rebuild inside this sandbox and run `docker scout cves` on the new image.
Report the before/after CVE counts and image size.
```

The agent edits the `Dockerfile`, rebuilds in the **sandbox's own daemon**, and
scans — all in microVM isolation. If it needs to pull from `dhi.io` under a
Locked-Down policy, you'll see exactly how to allow that host in Lab 5.

## Step 3 · Why this is the supply-chain story

**Docker Hardened Images** are minimal, near-zero-CVE, non-root by default, and
come with provenance and SBOMs. Migrating to them is the single highest-leverage
supply-chain move — and it's a perfectly bounded task to delegate to an agent.

| Concern | Fat base image | Docker Hardened Image |
|---|---|---|
| CVEs | Dozens of Critical/High | Near zero, continuously patched |
| Size | Hundreds of MB | A fraction of that |
| Default user | `root` | non-root |
| Provenance | None | Signed, with SBOM |

> [!NOTE]
> DHI offers a **free tier** at the `dhi.io` registry (no Docker Hub subscription)
> and a **paid tier** mirrored into your org. The agent's Dockerfile change is the
> same either way — only the image prefix differs.

## Step 4 · Verify the agent's claim (in the labspace)

Don't take the agent's word for the CVE reduction. Have it commit the new
`Dockerfile`, pull that change here, and re-scan in the labspace to confirm the
"after" numbers independently:

```bash
cd catalog-service-node && git pull && docker build -t catalog-service:hardened . && \
  docker scout compare --to catalog-service:base catalog-service:hardened
```

`docker scout compare` shows exactly which CVEs the hardening removed. **This is
governance you can hand to a security team:** an autonomous change, with a
reproducible, third-party-verifiable before/after.

## ✅ Recap

The agent migrated the Product Catalog to a Docker Hardened Image and cut the CVE
count — autonomously, inside the sandbox — and you verified the result with Docker
Scout in a trusted environment. Velocity *and* a defensible supply-chain story.
Next: the guardrails that make this safe to roll out org-wide.
