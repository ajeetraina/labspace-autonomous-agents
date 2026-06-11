# Introduction

👋 Welcome to **From Approval Loops to Autonomous Agents with Docker**.

You've invested in the best models, coding agents, and AI tooling. Now comes the
hard part: unlocking **autonomous development** without creating security
headaches, governance gaps, or endless approval loops.

Developers want agents that can plan, code, test, and ship. Security teams want
guardrails, visibility, and confidence in what's being produced. Too often, teams
trade **velocity for control**. This workshop shows you how to have both — by
giving agents the *right environment* to operate safely at scale.

## 🎯 What you'll learn

- Run coding agents in **isolated environments** built for autonomous work
- Create a **golden path** for AI-assisted development across your org
- Reduce **software supply chain risk** with secure, hardened containers
- Manage **multiple agents** with the right permissions and guardrails
- Scale AI-powered development **without slowing developers down**

The goal isn't to lock agents down — it's to let them run safely. Docker provides
a **vendor-neutral foundation** that works with any model, agent framework, IDE,
or infrastructure stack.

## 🧰 The tools

- **The Product Catalog service** — a realistic Node.js app (PostgreSQL, S3, Kafka,
  an external inventory service). It's the codebase your agent will build, test,
  and harden. You'll explore it in the IDE on the right.
- **Docker Sandboxes (`sbx`)** — a standalone CLI that runs coding agents inside
  **microVMs**: each sandbox gets its own Linux kernel, its own Docker daemon, an
  isolated filesystem, and a network proxy that enforces policy. This is where the
  agent runs autonomously.
- **Claude Code** — the coding agent we'll feature (`sbx` also supports Codex CLI,
  Gemini CLI, Copilot CLI, OpenCode, Kiro, and Docker Agent — same workflow).

## 🖥️ How this workshop runs — read this first

> [!IMPORTANT]
> Docker Sandboxes are **microVMs** and need host-level virtualization (Apple
> Silicon hypervisor, Windows Hyper-V, or Linux KVM). A Labspace runs inside a
> Linux **container**, which can't provide that. So:
>
> - You run every **`sbx ...`** command in a terminal **on your own laptop**.
>   Those blocks have a **Copy** button but no Run button.
> - You use the **Labspace IDE on the right** to explore the Product Catalog
>   source (so you understand what the agent changes) and to run the
>   **container-side** steps — Docker Scout, Docker Hardened Images, the MCP
>   Gateway — which *do* run here.

This split mirrors how Docker Sandboxes workshops run in the real world: the agent
lives in a microVM on the developer's machine; the platform pieces are shared.

## ✅ Prerequisites (on your laptop)

1. A machine meeting the [Sandboxes requirements](https://docs.docker.com/ai/sandboxes/get-started/#prerequisites):
   macOS (Apple Silicon), Windows 11 (x86_64), or Linux Ubuntu 22.04+ (x86_64 + KVM)
2. A **Docker account** (for `sbx login`)
3. An **Anthropic API key** for Claude Code, *or* the `gh` CLI authenticated

Everything on the **right-hand side** is already running — there's nothing to
install for the in-labspace steps.

Let's get started! 🚀
