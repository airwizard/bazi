# Local Bazi and Ziwei chart launcher

This folder provides one Windows entry point for two independent, deterministic
chart engines:

- **Ziwei Doushu**: `Renhuai123/ziwei-doushu`, pinned to
  `177186079d08fe5bacb80b58edefe7935071e24f`. It runs its Next.js chart app.
- **Bazi / Four Pillars**: `jinchenma94/bazi-skill`, pinned to
  `de259a6e715e47899ac6cb9f5867be6ed9e3a5c3`. It runs the Python standard
  library script `scripts/pai_pan.py`.

## Requirements

- Git
- Node.js and npm (Node.js 20.19 or newer, or 22.12+) for the Ziwei app; setup/start use
  the ignored `.tools/node-v24.24.0-win-x64` runtime when present, otherwise
  they use Node.js from `PATH`
- Python 3.6 or newer for Bazi; no pip packages or model are needed

## Install

From this directory, run:

```powershell
.\setup.ps1
```

The setup shallow-fetches each exact commit into `engines/`. It runs `npm ci`
only for Ziwei. It does not fetch GitHub Releases, optional interpretation data,
or the multi-terabyte datasets.

## Start

Run the menu:

```powershell
.\start.ps1
```

Or select an engine directly:

```powershell
.\start.ps1 ziwei
.\start.ps1 bazi --solar 1990-05-15 --shichen 午 --sex 男
```

Ziwei listens only on `127.0.0.1`. Bazi arguments are passed to the upstream
`pai_pan.py`; run `.\start.ps1 bazi --help` for its options.

The Ziwei web app also includes a **八字排盘** tab at
`http://127.0.0.1:3000/bazi`. It accepts solar or lunar dates (including leap
months), either a clock time or traditional shichen, gender, and an optional
place. The form calls the local Bazi Python script directly; birth details are
not sent to Copilot or another cloud model.

## AI and data notes

Deterministic chart calculation remains local and does not require AI.
Optional Ziwei interpretation uses the official `@microsoft/copilot-sdk`
package and GitHub Copilot Auto routing; it does not call an arbitrary model
API, and it does not require the Copilot CLI binary. Auto routing supports
accounts whose plan does not expose named models, but availability and quota
still depend on the GitHub Copilot plan and any organization policy. The UI
checks local authorization without sending birth details, requires explicit
cloud consent, and reports quota or Auto-routing failures rather than
substituting another service.
The Ziwei launcher may pass the existing process `GH_TOKEN` to its loopback-only
Next.js server for SDK authentication; it is not written to `.env`, source,
browser storage, or logs. Other ambient Copilot/GitHub token variables are
cleared. If no `GH_TOKEN` is present, the SDK can use a saved GitHub/Copilot
login.

Before interpretation, the UI checks local authorization only; it does not
send birth details or claim to verify live cloud quota/model access. It then
requires an explicit checkbox and confirmation explaining that birth
information, the complete chart, and the conversation will be sent to GitHub
Copilot in the cloud. No token or credential is stored in `.env`, source,
browser storage, or logs.
The Bazi Python chart calculation remains model-free.

The Ziwei source code is covered by its upstream MIT `LICENSE`; its optional
datasets have separate terms in `DATASET-LICENSE` (CC BY 4.0). Those datasets
are not downloaded by this setup. Review and follow both upstream licenses
before redistributing code or data. The Bazi engine's upstream `LICENSE` is
also retained in its checkout.
