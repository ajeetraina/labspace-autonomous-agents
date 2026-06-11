# Lab 2 · Enter the Sandbox (`sbx`)

> ⏱️ ~15 minutes · *Goal: install `sbx` and run Claude Code in a microVM.*
>
> 🖥️ **Run the `sbx` commands in this lab on your own laptop**, not in the labspace
> terminal. Each block has a Copy button but no Run button — that's intentional
> (see the Introduction for why).

## 🧱 What a sandbox actually is

A Docker Sandbox is **not** a container — it's a **microVM** with four isolated
components:

| Component | What it isolates |
|---|---|
| **Dedicated Linux kernel** | The agent's syscalls never reach your host kernel |
| **Independent Docker daemon** | The agent can `docker build`/`run` *inside* the VM — your host Docker socket is never mounted |
| **Isolated filesystem** | Your workspace is mounted via passthrough for instant sync; the *rest* of your host is invisible |
| **Network proxy** | All outbound traffic routes through a host-side proxy that enforces policy and injects credentials |

```mermaid
graph TD
    subgraph Host[Your laptop]
        P[Network proxy<br/>+ secrets in OS keychain]
        subgraph VM[microVM sandbox]
            K[Own Linux kernel]
            D[Own Docker daemon]
            A[Claude Code<br/>running autonomously]
            FS[Workspace mount only]
        end
    end
    A -->|outbound| P -->|policy-checked| Internet
```

That's why YOLO mode is safe *here*: the worst the agent can do is trash a
disposable VM that holds only a copy of one repo.

## Step 1 · Install `sbx`

`sbx` is a **standalone CLI — it does not require Docker Desktop.** Pick your
platform:

```bash no-run-button
# macOS (Apple Silicon)
brew install docker/tap/sbx
```

```powershell no-run-button
# Windows 11 (x86_64)
winget install -h Docker.sbx
```

```bash no-run-button
# Linux (Ubuntu 22.04+, needs KVM)
curl -fsSL https://get.docker.com | sudo REPO_ONLY=1 sh
sudo apt-get install docker-sbx
sudo usermod -aG kvm $USER
newgrp kvm
```

## Step 2 · Log in and choose a default network policy

```bash no-run-button
sbx login
```

This opens your browser for Docker login, then asks you to pick a **default network
policy** for your sandboxes:

| Policy | Behavior | Use when |
|---|---|---|
| **Open** | All traffic allowed | Quick demos, fully trusted tasks |
| **Balanced** | Default deny, common dev sites allowed | A sensible day-to-day default |
| **Locked Down** | Everything blocked unless you allow it | Untrusted code, max governance |

> [!TIP]
> Choose **Balanced** for this workshop. You'll tighten it to **Locked Down** in
> Lab 5 to see governance in action.

## Step 3 · Give the agent its credentials (safely)

Claude Code needs an Anthropic key. With `sbx`, secrets live in your **OS
keychain** — never in plain text on disk and never inside the VM. The host-side
proxy injects them into outbound requests automatically.

```bash no-run-button
sbx secret set -g anthropic
```

If your task needs GitHub access, add a token the same way:

```bash no-run-button
sbx secret set -g github -t "$(gh auth token)"
```

## Step 4 · Get the Product Catalog onto your laptop

In a terminal **on your laptop**, clone the same repo you've been exploring on the
right:

```bash no-run-button
git clone https://github.com/dockersamples/catalog-service-node
cd catalog-service-node
```

## Step 5 · Launch Claude Code in a sandbox

```bash no-run-button
sbx run --name catalog claude
```

That's the whole trick. Claude Code is now running **inside a microVM**, with your
`catalog-service-node` folder mounted in. Ask it something harmless to confirm it
can see the code:

```text no-run-button
Summarize this project's architecture and list the services it depends on.
```

Because the agent is sandboxed, you can let it run **without per-command
approvals** — there's no host to damage and no network it can reach outside policy.

## Step 6 · See your sandboxes

In a **second laptop terminal**:

```bash no-run-button
sbx ls
```

You'll see the `catalog` sandbox running. You can stop or delete it any time:

```bash no-run-button
sbx stop catalog
sbx rm catalog
```

> [!NOTE]
> Deleting a sandbox throws away the microVM, but your workspace edits were synced
> back to the mounted folder — so the agent's work survives, the disposable
> environment doesn't.

## ✅ Recap

You installed `sbx`, logged in with a network policy, stored your API key in the
keychain, and launched Claude Code inside a microVM pointed at the Product Catalog.
The agent can now act autonomously inside a blast-radius-of-one environment. Next,
you'll put it to work: an autonomous build-and-test loop.
