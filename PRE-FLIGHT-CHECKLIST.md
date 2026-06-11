# ✈️ Pre-Flight Checklist — Send to attendees 24–48h before

> **Do this on your own laptop *before* the workshop.** We have 90 minutes and
> none of it should be spent on installs. If you hit a blocker, reply on the
> workshop channel ahead of time.
>
> Budget: **~15 minutes.**

## 1. Check your machine is supported

Docker Sandboxes run as **microVMs** and need host virtualization. You need **one** of:

- **macOS** on **Apple Silicon** (M1 or newer)
- **Windows 11** (x86_64)
- **Linux Ubuntu 22.04+** (x86_64) with **KVM** access

> ⚠️ Intel Macs are **not** supported. If you're on an Intel Mac, pair with a
> neighbor for the laptop-side steps.

Quick checks:

```bash
# macOS — should print "arm64"
uname -m

# Linux — should print a path (KVM available)
ls -l /dev/kvm
```

## 2. Have these accounts/keys ready

- [ ] A **Docker account** (free is fine) — you'll run `sbx login`
- [ ] An **Anthropic API key** for Claude Code — from https://console.anthropic.com
      *(or)* the **GitHub CLI** (`gh`) installed and authenticated, if your org
      provides agent access that way
- [ ] **Git** installed (`git --version`)

## 3. Install `sbx`

**macOS (Apple Silicon):**

```bash
brew install docker/tap/sbx
```

**Windows 11:**

```powershell
winget install -h Docker.sbx
```

**Linux (Ubuntu 22.04+):**

```bash
curl -fsSL https://get.docker.com | sudo REPO_ONLY=1 sh
sudo apt-get install docker-sbx
sudo usermod -aG kvm $USER
newgrp kvm
```

Confirm it's on your PATH:

```bash
sbx version
```

## 4. Log in and pick a network policy

```bash
sbx login
```

When prompted for a **default network policy**, choose **Balanced**. (We'll switch
to Locked Down together during the workshop.)

## 5. Store your Anthropic key (stays in your OS keychain)

```bash
sbx secret set -g anthropic
```

*(Optional, if your tasks need GitHub):*

```bash
sbx secret set -g github -t "$(gh auth token)"
```

## 6. Smoke test — prove the whole chain works

This is the single most important step. If this works, you're ready.

```bash
git clone https://github.com/dockersamples/catalog-service-node
cd catalog-service-node
sbx run --name preflight claude
```

When Claude Code opens inside the sandbox, ask it:

```text
What does this project do? One sentence.
```

If you get a sensible answer, **you're done.** Tear down the test sandbox:

```bash
sbx stop preflight
sbx rm preflight
```

## ✅ You're ready if…

- [ ] `sbx version` prints a version
- [ ] `sbx login` succeeded and you picked **Balanced**
- [ ] `sbx secret set -g anthropic` ran without error
- [ ] `sbx run --name preflight claude` opened the agent **and it answered**
- [ ] You removed the `preflight` sandbox

## 🆘 Common pre-flight failures

| Symptom | Fix |
|---|---|
| `sbx: command not found` | Reopen your terminal; confirm Homebrew/winget bin is on PATH |
| Linux: permission denied on `/dev/kvm` | `sudo usermod -aG kvm $USER` then log out/in (or `newgrp kvm`) |
| Agent can't reach Anthropic | Re-run `sbx secret set -g anthropic`; under Balanced, `api.anthropic.com` is allowed |
| Intel Mac / no KVM | Not supported — pair with a neighbor for laptop steps; you can still do the in-labspace steps |
| Corporate VPN/proxy blocks login | Try off-VPN, or ask IT to allow `*.docker.com` |
