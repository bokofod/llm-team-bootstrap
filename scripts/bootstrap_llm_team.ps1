param(
    [string]$TargetDir = ".",
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Write-Info([string]$msg) { Write-Host "[INFO] $msg" }
function Write-WarnMsg([string]$msg) { Write-Host "[WARN] $msg" -ForegroundColor Yellow }

function Ensure-Dir([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
    }
}

function Write-TemplateFile {
    param([string]$Path, [string]$Content)
    if ((Test-Path -LiteralPath $Path) -and -not $Force) {
        Write-WarnMsg "Skipped existing file (use -Force to overwrite): $Path"
        return
    }
    Ensure-Dir (Split-Path -Parent $Path)
    Set-Content -LiteralPath $Path -Value $Content -Encoding UTF8
    Write-Info "Wrote file: $Path"
}

$repoRoot = (Resolve-Path -LiteralPath $TargetDir).Path
$repoName = Split-Path -Leaf $repoRoot
Write-Info "Bootstrapping LLM team workflow in: $repoRoot"

$files = @{}

$files["AGENTS.md"] = @"
# AGENTS: Repository Instructions

## 1) First-Run Orientation (Required)
1. `agent_team/AGENTS.md`
2. `agent_team/00_shared_rules.md`
3. `docs/README.md`
4. `docs/modules/method-contracts.md`
5. `docs/modules/method-contracts.json`
6. `docs/session-handoffs/README.md`

## 2) Context Continuity (Required)
- If context usage reaches ~40-50%:
  1. write/update handoff in `docs/session-handoffs/`
  2. use `docs/session-handoffs/HANDOFF_TEMPLATE.md`
  3. continue in a new chat from that handoff

## 3) Validation Before Commit
After changing `docs/modules/method-contracts.json`, run:
`python scripts/validate_method_contracts.py`
"@

$files["agent_team/AGENTS.md"] = @"
# Full-Stack Agent Team (Master)
Repository: `$repoName`

## Roles
- Shared rules: `agent_team/00_shared_rules.md`
- Product: `agent_team/01_product_owner.md`
- Architect: `agent_team/02_architect.md`
- Backend: `agent_team/03_backend_logic.md`
- Frontend/UI: `agent_team/04_frontend_ui.md`
- Data/Geo: `agent_team/05_data_geo.md`
- QA/Review: `agent_team/06_qa_reviewer.md`
- Docs: `agent_team/07_docs_knowledge.md`
- Release/Ops: `agent_team/08_release_ops.md`
"@

$files["agent_team/00_shared_rules.md"] = @"
# Shared Rules
- Do not hallucinate APIs/behavior; verify from files.
- Do not implement outside planned scope.
- Do not claim checks passed unless actually run.
- Keep docs and contracts synchronized with code changes.
- Mark uncertain behavior as `needs_runtime_verification`.
"@

$files["agent_team/01_product_owner.md"] = @"
# Product Owner
- Define scope, non-goals, and acceptance criteria.
- Prevent scope creep.
"@

$files["agent_team/02_architect.md"] = @"
# Architect
- Protect boundaries and compatibility.
- Require contract/doc updates for interface changes.
"@

$files["agent_team/03_backend_logic.md"] = @"
# Backend Logic Engineer
- Own deterministic logic/state behavior.
- Preserve backward compatibility unless approved.
"@

$files["agent_team/04_frontend_ui.md"] = @"
# Frontend/UI Engineer
- Own UI workflow correctness and responsiveness.
- Verify event handling paths before closing task.
"@

$files["agent_team/05_data_geo.md"] = @"
# Data and Geospatial Engineer
- Own schema-safe geospatial/data changes.
- Document runtime verification needs.
"@

$files["agent_team/06_qa_reviewer.md"] = @"
# QA Reviewer
- Enforce evidence-backed claims.
- Report severity-ordered issues and residual risks.
"@

$files["agent_team/07_docs_knowledge.md"] = @"
# Docs and Knowledge Manager
- Keep docs aligned to actual behavior.
- Maintain session handoffs for continuity.
"@

$files["agent_team/08_release_ops.md"] = @"
# Release/Ops
- Verify checks before commit/release.
- Keep release notes factual and file-backed.
"@

$files["docs/README.md"] = @"
# Developer Docs
Start with:
- `docs/modules/method-contracts.md`
- `docs/modules/method-contracts.json`
- `docs/session-handoffs/README.md`

Validation:
- `python scripts/validate_method_contracts.py`
"@

$files["docs/modules/method-contracts.md"] = @"
# Method Contracts (LLM-Maintainable)
Machine-readable companion: `docs/modules/method-contracts.json`

## Schema
- id
- signature
- intent
- inputs
- outputs
- state_reads
- state_writes
- side_effects
- callers
- callees
- verification (`verified` or `needs_runtime_verification`)
- last_reviewed (`YYYY-MM-DD`)

## Rule
After editing contract JSON:
`python scripts/validate_method_contracts.py`
"@

$files["docs/modules/method-contracts.json"] = @"
{
  "schema_version": "1.0",
  "updated_at": "2026-04-28",
  "source_of_truth": "docs/modules/method-contracts.md",
  "contract_schema_fields": [
    "id",
    "signature",
    "intent",
    "inputs",
    "outputs",
    "state_reads",
    "state_writes",
    "side_effects",
    "callers",
    "callees",
    "verification",
    "last_reviewed"
  ],
  "contracts": []
}
"@

$files["docs/session-handoffs/README.md"] = @"
# Session Handoffs
Create a handoff when context usage reaches ~40-50%.
Use `HANDOFF_TEMPLATE.md`, then continue in a new chat from that handoff.
"@

$files["docs/session-handoffs/HANDOFF_TEMPLATE.md"] = @"
# Handoff: <task title>
## Objective
## Scope and Constraints
## Status (done / in-progress / remaining)
## Files Touched
## Commands and Outcomes
## Validation
## Risks / Open Questions
## Next Steps
"@

foreach ($relativePath in $files.Keys) {
    Write-TemplateFile -Path (Join-Path $repoRoot $relativePath) -Content $files[$relativePath]
}

if (-not (Test-Path -LiteralPath (Join-Path $repoRoot "scripts/validate_method_contracts.py"))) {
    Write-WarnMsg "Missing validator script. Add scripts/validate_method_contracts.py before use."
}

try {
    Push-Location $repoRoot
    if (Get-Command python -ErrorAction SilentlyContinue) {
        if (Test-Path -LiteralPath "scripts/validate_method_contracts.py") {
            Write-Info "Running contract validator..."
            python "scripts/validate_method_contracts.py"
        }
    } else {
        Write-WarnMsg "Python not found in PATH; validation skipped."
    }
} finally {
    Pop-Location
}

Write-Host ""
Write-Info "Bootstrap complete for: $repoName"
