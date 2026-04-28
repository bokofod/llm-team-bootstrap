# LLM Team Bootstrap

Reusable bootstrap for setting up a role-based LLM development workflow in any repository.

## What This Repo Provides

- `scripts/bootstrap_llm_team.ps1`
  - One-command setup that creates:
    - root `AGENTS.md`
    - `agent_team/` role instructions
    - `docs/modules/method-contracts.md`
    - `docs/modules/method-contracts.json`
    - `docs/session-handoffs/` templates
    - `scripts/validate_method_contracts.py`
- `scripts/validate_method_contracts.py`
  - Standalone validator for method contract JSON integrity.

## Quick Start (Windows PowerShell)

From your target repo root:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts/bootstrap_llm_team.ps1" -TargetDir "."
```

If you want to overwrite existing bootstrap files:

```powershell
powershell -ExecutionPolicy Bypass -File "scripts/bootstrap_llm_team.ps1" -TargetDir "." -Force
```

## Fetch Into Another Repo

Option A (clone and copy `scripts/`):

```powershell
git clone https://github.com/bokofod/llm-team-bootstrap.git
```

Then copy `scripts/bootstrap_llm_team.ps1` into your target repo and run it.

Option B (pull only script with your preferred tooling) and run locally.

## Validation

After editing `docs/modules/method-contracts.json` in a bootstrapped repo:

```powershell
python scripts/validate_method_contracts.py
```
