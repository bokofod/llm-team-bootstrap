# AGENTS: Repository Instructions

## 1) First-Run Orientation (Required)
1. gent_team/AGENTS.md
2. gent_team/00_shared_rules.md
3. docs/README.md
4. docs/modules/method-contracts.md
5. docs/modules/method-contracts.json
6. docs/session-handoffs/README.md

## 2) Context Continuity (Required)
- If context usage reaches ~40-50%:
  1. write/update handoff in docs/session-handoffs/
  2. use docs/session-handoffs/HANDOFF_TEMPLATE.md
  3. continue in a new chat from that handoff

## 3) Validation Before Commit
After changing docs/modules/method-contracts.json, run:
python scripts/validate_method_contracts.py
