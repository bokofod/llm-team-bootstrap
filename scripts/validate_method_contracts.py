#!/usr/bin/env python3
"""Validate docs/modules/method-contracts.json structure."""

from __future__ import annotations

import json
import sys
from pathlib import Path


REQUIRED_TOP_LEVEL_KEYS = {
    "schema_version",
    "updated_at",
    "source_of_truth",
    "contract_schema_fields",
    "contracts",
}

REQUIRED_CONTRACT_FIELDS = [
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
    "last_reviewed",
]

ALLOWED_VERIFICATION = {"verified", "needs_runtime_verification"}


def _fail(msg: str) -> int:
    print(f"ERROR: {msg}")
    return 1


def main() -> int:
    repo_root = Path(__file__).resolve().parents[1]
    contracts_path = repo_root / "docs" / "modules" / "method-contracts.json"

    if not contracts_path.exists():
        return _fail(f"Missing file: {contracts_path}")

    try:
        data = json.loads(contracts_path.read_text(encoding="utf-8-sig"))
    except json.JSONDecodeError as exc:
        return _fail(f"Invalid JSON in {contracts_path}: {exc}")

    missing_top = sorted(REQUIRED_TOP_LEVEL_KEYS - set(data.keys()))
    if missing_top:
        return _fail(f"Missing top-level keys: {missing_top}")

    schema_fields = data.get("contract_schema_fields")
    if schema_fields != REQUIRED_CONTRACT_FIELDS:
        return _fail(
            "contract_schema_fields does not match required field order."
        )

    contracts = data.get("contracts")
    if not isinstance(contracts, list):
        return _fail("'contracts' must be a list.")

    seen_ids: set[str] = set()
    for idx, contract in enumerate(contracts, start=1):
        if not isinstance(contract, dict):
            return _fail(f"Contract #{idx} is not an object.")

        missing_fields = [f for f in REQUIRED_CONTRACT_FIELDS if f not in contract]
        if missing_fields:
            return _fail(f"Contract #{idx} missing fields: {missing_fields}")

        contract_id = contract["id"]
        if not isinstance(contract_id, str) or not contract_id.strip():
            return _fail(f"Contract #{idx} has invalid 'id'.")
        if contract_id in seen_ids:
            return _fail(f"Duplicate contract id: {contract_id}")
        seen_ids.add(contract_id)

        verification = contract["verification"]
        if verification not in ALLOWED_VERIFICATION:
            return _fail(
                f"Contract '{contract_id}' has invalid verification value: {verification}"
            )

        list_fields = [
            "inputs",
            "outputs",
            "state_reads",
            "state_writes",
            "side_effects",
            "callers",
            "callees",
        ]
        for field in list_fields:
            if not isinstance(contract[field], list):
                return _fail(
                    f"Contract '{contract_id}' field '{field}' must be a list."
                )
            if any(not isinstance(v, str) for v in contract[field]):
                return _fail(
                    f"Contract '{contract_id}' field '{field}' must only contain strings."
                )

    print(
        f"OK: validated {len(contracts)} contracts in {contracts_path.relative_to(repo_root)}"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
