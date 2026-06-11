# Labspace · From Approval Loops to Autonomous Agents with Docker

A 90-minute hands-on workshop that pairs a guided [Labspace](https://github.com/dockersamples/labspace)
with **Docker Sandboxes** (`sbx`) — microVM isolation for AI coding agents.

You run the coding agent (**Claude Code**) inside an `sbx` sandbox **on your own
laptop**, while the Labspace IDE provides the narrative, the **Product Catalog**
source to explore, and the container-side steps (Docker Scout, Docker Hardened
Images, MCP Gateway).

> **Why a laptop, not the Labspace, for `sbx`?**
> Docker Sandboxes are microVMs that need host-level virtualization (Apple Silicon
> hypervisor, Windows Hyper-V, or Linux KVM). A Labspace workspace is a Linux
> container without nested-virtualization access, so `sbx run` runs on the
> attendee's machine. Every `sbx` command in the labs is shown with a **Copy**
> button (no Run button) for exactly that reason.

## Prerequisites for attendees

- A laptop that meets the [Docker Sandboxes requirements](https://docs.docker.com/ai/sandboxes/get-started/#prerequisites):
  macOS (Apple Silicon), Windows 11 (x86_64), or Linux Ubuntu 22.04+ (x86_64 with KVM)
- A Docker account (for `sbx login`)
- An Anthropic API key (for Claude Code), or `gh` installed and authenticated

## Publishing

This is a standalone labspace. Push this directory to its own repo
(e.g. `github.com/ajeetraina/labspace-autonomous-agents`), update
`labspace/labspace.yaml` `metadata` and `compose.override.yaml`
`PROJECT_CLONE_URL` if you fork the catalog, and publish with the
`dockersamples/publish-labspace-action`.
