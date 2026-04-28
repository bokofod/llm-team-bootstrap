# Method Contracts (LLM-Maintainable)
Machine-readable companion: docs/modules/method-contracts.json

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
- verification (erified or 
eeds_runtime_verification)
- last_reviewed (YYYY-MM-DD)

## Rule
After editing contract JSON:
python scripts/validate_method_contracts.py
