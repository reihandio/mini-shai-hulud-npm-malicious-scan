# 🔍 Mini Shai-Hulud — npm Malicious Package Scanner

> A shell script to detect packages compromised by the **"Mini Shai-Hulud"** supply chain attack campaign (active since April 29, 2026).

---

## 🚨 What is Mini Shai-Hulud?

**Mini Shai-Hulud** is an ongoing supply chain attack campaign targeting both **npm** and **PyPI** ecosystems. Since **April 29, 2026**, attackers have been injecting malicious payloads into legitimate packages.

### How It Works

1. A `preinstall` or import-time hook silently downloads a **platform-specific Bun runtime** from GitHub Releases
2. Executes a **~11.7 MB obfuscated JavaScript credential stealer** (`execution.js` / `router_runtime.js`)
3. Exfiltrates stolen data through attacker-created GitHub repositories tagged with the description:
   > *"A Mini Shai-Hulud has Appeared."*

### What Gets Stolen

| Category | Details |
|---|---|
| 🔑 SSH Keys | All local SSH keys |
| ☁️ Cloud Credentials | AWS, Azure, GCP, Kubernetes configs |
| 🔐 Tokens | Vault, GitHub, npm tokens |
| 🤖 AI Tool Configs | `.claude/settings.json` and similar |

### Persistence & Self-Propagation

- Persists via **`.claude/settings.json` SessionStart hooks** and **`.vscode/tasks.json`**
- Self-propagates by **republishing itself** into packages reachable via stolen npm tokens
- Encrypts exfiltrated data with **RSA-OAEP-4096 + AES-256-GCM**

### Attribution

Socket assesses with **high confidence** that this campaign is linked to **TeamPCP** — the same actor behind recent compromises of:
- Bitwarden CLI
- Checkmarx KICS / AST
- Aqua Security Trivy
- Telnyx
- LiteLLM

---

## 📦 Confirmed Compromised Packages

### npm

| Package | Compromised Version |
|---|---|
| `mbt` | 1.2.48 |
| `@cap-js/db-service` | 2.10.1 |
| `@cap-js/postgres` | 2.2.2 |
| `@cap-js/sqlite` | 2.2.2 |
| `intercom-client` | 7.0.4 |
| `@antv/g` | multiple versions |
| `@antv/g6` | multiple versions |
| `@antv/g2` | multiple versions |
| `@antv/l7` | multiple versions |
| `@antv/x6` | multiple versions |
| `@antv/s2` | multiple versions |
| `@antv/f2` | multiple versions |
| *(+ 270 more AntV ecosystem packages)* | see `scan_mini.sh` for full list |

### PyPI

| Package | Compromised Version |
|---|---|
| `lightning` | 2.6.2, 2.6.3 |

---

## 🛡️ Usage

### Option 1 — Run directly (no clone needed)

```bash
bash <(curl -s https://raw.githubusercontent.com/reihandio/mini-shai-hulud-npm-malicious-scan/main/scan_mini.sh)
```

### Option 2 — Download and run

```bash
# Download
curl -O https://raw.githubusercontent.com/reihandio/mini-shai-hulud-npm-malicious-scan/main/scan_mini.sh

# Make executable
chmod +x scan_mini.sh

# Scan current directory
bash scan_mini.sh

# Or scan a specific project
bash scan_mini.sh /path/to/your/project
```

### Option 3 — Clone the repo

```bash
git clone https://github.com/reihandio/mini-shai-hulud-npm-malicious-scan.git
cd mini-shai-hulud-npm-malicious-scan
bash scan_mini.sh /path/to/your/project
```

---

## 🔎 What the Script Checks

The script scans the following files in your project directory:

- `package.json`
- `package-lock.json`
- `yarn.lock`
- `pnpm-lock.yaml`
- `node_modules/`

> **Note:** Only Node.js / npm projects are in scope. .NET, Java, and other non-npm projects are **not affected**.

---

## 📊 Exit Codes

| Code | Meaning |
|---|---|
| `0` | ✅ No affected packages found — you're clean |
| `1` | ⚠️ One or more infected packages detected |

---

## ⚡ If Infected — Immediate Actions

1. **Remove** the affected packages from your project
2. **Reinstall** dependencies: `npm install` / `yarn` / `pnpm install`
3. **Rotate all secrets immediately:**
   - GitHub tokens
   - npm tokens
   - AWS / Azure / GCP credentials
   - Kubernetes configs
   - SSH keys
4. **Check for persistence:**
   - Inspect `.claude/settings.json` for unexpected `SessionStart` hooks
   - Inspect `.vscode/tasks.json` for suspicious tasks
5. **Audit transitive dependencies:** `npm ls <package-name>`
6. **Run:** `npm audit`
7. **Report** any CI/CD pipelines that ran with these packages — assume all secrets in scope are compromised

---

## 📚 References

- [Socket Research — Mini Shai-Hulud Campaign](https://socket.dev)
- [TeamPCP Attribution](https://socket.dev)

---

## 🤝 Contributing

Found a newly compromised package not in the list? Open an issue or submit a PR to add it to `scan_mini.sh`.

---

*Maintained by [@reihandio](https://github.com/reihandio) · Last updated: May 2026*
