# Conclusion

🎉 You've completed **From Approval Loops to Autonomous Agents with Docker**!

You started with an impossible choice — babysit every command or let an agent run
wild on your host — and ended with a fleet of autonomous agents running safely, at
team scale, on the Product Catalog service.

## ✅ What you accomplished

- **Lab 1** — Named the dilemma: approval loops kill velocity, skipping them is
  reckless. The fix is the *environment*, not a tighter leash.
- **Lab 2** — Installed `sbx` and ran Claude Code inside a **microVM** with its own
  kernel, Docker daemon, isolated filesystem, and network proxy.
- **Lab 3** — Let the agent fix a bug, write a test, and build — all in the
  sandbox's **own Docker daemon**, never touching your host.
- **Lab 4** — Had the agent harden the supply chain by migrating to a **Docker
  Hardened Image**, and verified the CVE reduction with **Docker Scout**.
- **Lab 5** — Locked down the network, kept secrets out of the VM, isolated the
  source with **clone mode**, and assembled a repeatable **golden path**.
- **Lab 6** — Ran a **fleet** of agents in parallel with per-agent permissions and a
  governed tool surface via the **MCP Gateway**.

## 🔁 The bigger picture

The whole workshop turns on one move: **stop reviewing commands, start reviewing
outcomes.** That's only safe when the environment makes "YOLO mode" boring — a
disposable microVM, default-deny networking, secrets the agent can use but never
hold, and source it can read but not corrupt. Get the environment right and
autonomy stops being a security tradeoff.

And it's **vendor-neutral by design.** You featured Claude Code, but the exact same
`sbx run` workflow drives Codex CLI, Gemini CLI, Copilot CLI, OpenCode, Kiro, and
Docker Agent. Any model, any agent, any IDE — one governed foundation.

## 🚀 Next steps

- Set your **org's default network policy** and allowlist in the Docker Admin Console
- Make `sbx run --clone claude` the **standard entry point** for AI dev on your team
- Wire the agent's sandboxed builds into **CI** so the artifact crosses into trust
  only after review
- Adopt **Docker Hardened Images** as the default base for every service
- Expand the **MCP Gateway** tool catalog to give your fleet new, auditable
  capabilities
- Explore the companion [Docker Developer Productivity labspace](https://github.com/ajeetraina/labspace-developer-productivity)
  for the full inner-loop story this workshop builds on

You left with practical patterns and hands-on experience for increasing developer
velocity while keeping AI-powered development **secure, governed, and
production-ready**.

Thanks for building along! 🐳
