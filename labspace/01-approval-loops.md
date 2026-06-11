# Lab 1 · The Approval-Loop Problem

> ⏱️ ~10 minutes · *Goal: feel the pain that Sandboxes solve.*

Before you reach for a tool, it helps to feel the problem in your hands. This lab
has no setup — it's about understanding *why* autonomous agents are hard to trust,
and meeting the codebase the rest of the workshop runs on.

## 🤔 Two bad options

When you hand a coding agent a real task — "fix this bug, run the tests, rebuild
the image" — you're forced to choose:

| Option | What happens | The cost |
|---|---|---|
| **Approve every step** | The agent stops at every shell command and waits for you to click *Allow* | You're now a human rate-limiter. Velocity dies. This is the *approval loop*. |
| **Skip all approvals** (`--dangerously-skip-permissions`) | The agent runs freely on your host | It can read your SSH keys, push to remote, `rm -rf`, exfiltrate secrets, or pull a poisoned dependency — **on your machine, with your credentials**. |

Neither is acceptable at scale. Security teams (rightly) refuse the second; the
first means your expensive agents idle while a human babysits them.

```mermaid
graph LR
    A[Coding agent] -->|every command| B{Human approval?}
    B -->|approve| C[Runs on host<br/>your keys, your network]
    B -->|wait...| D[Velocity dies]
    C -->|or skip approvals| E[💥 unbounded blast radius]
```

> [!CAUTION]
> Running an agent in YOLO mode (`--dangerously-skip-permissions`) directly on your
> laptop gives it your full identity: your credentials, your network, your
> filesystem. The blast radius is your whole machine. **Don't do this on a host you
> care about.** The rest of this workshop is the safe alternative.

## 🧭 The reframe: change the environment, not the leash

The approval loop tries to make the agent *safe by asking permission*. Sandboxes
make it *safe by construction* — give the agent a disposable microVM where "YOLO
mode" is fine, because there's nothing valuable to destroy and nowhere dangerous to
reach. You stop reviewing **commands** and start reviewing **outcomes** (the diff).

That's the shift this workshop is about: **from approval loops → to autonomous
agents.**

## 🛍️ Meet the codebase

The agent's job for the rest of the workshop is to work on the **Product Catalog**
service — a realistic Node.js API backed by PostgreSQL, S3 (LocalStack), an
external inventory service (WireMock), and Kafka.

It's already cloned into the IDE on the right. Take a look around:

```bash
ls -la
```

Open a couple of files to get oriented — these are what the agent will touch:

- :fileLink[the product service]{path="catalog-service-node/src/services/ProductService.js"}
- :fileLink[the Dockerfile]{path="catalog-service-node/Dockerfile"}
- :fileLink[the package manifest]{path="catalog-service-node/package.json"}

```bash
cat catalog-service-node/Dockerfile
```

> [!NOTE]
> You're exploring this code **in the labspace** so you can recognize the changes
> the agent proposes. When you run the agent in Lab 3, it works on a clone of this
> exact repo **on your laptop**, inside a sandbox.

## ✅ Recap

You named the dilemma — approve-everything kills velocity, skip-everything is
reckless — and saw that the fix is the *environment*, not a tighter leash. Next,
you'll install `sbx` and give the agent a microVM to run wild in, safely.
