# Payment retry

Decide whether a payment attempt may be retried. The command checks the blueprint. It does not run the rules.

## Input blueprint

```json
{
  "schemaVersion": "brik64.logic-description/v1",
  "name": "Payment retry",
  "purpose": "Decide whether a payment attempt may be retried.",
  "inputs": [
    {
      "name": "attempts",
      "type": "integer",
      "required": true,
      "constraints": { "minimum": 0 }
    },
    {
      "name": "account_open",
      "type": "boolean",
      "required": true
    }
  ],
  "outputs": [
    { "name": "retry_allowed", "type": "boolean" }
  ],
  "rules": [
    {
      "id": "open-account-within-limit",
      "when": {
        "op": "all",
        "args": [
          { "op": "eq", "args": [{ "ref": "input.account_open" }, { "literal": true }] },
          { "op": "lt", "args": [{ "ref": "input.attempts" }, { "literal": 3 }] }
        ]
      },
      "then": [
        { "op": "set", "target": "output.retry_allowed", "value": { "literal": true } }
      ],
      "else": [
        { "op": "set", "target": "output.retry_allowed", "value": { "literal": false } }
      ]
    }
  ],
  "steps": [
    { "id": "evaluate-eligibility", "ruleIds": ["open-account-within-limit"] }
  ],
  "edgeCases": [
    {
      "id": "closed-account",
      "input": { "account_open": false, "attempts": 0 },
      "expected": { "retry_allowed": false }
    },
    {
      "id": "limit-reached",
      "input": { "account_open": true, "attempts": 3 },
      "expected": { "retry_allowed": false }
    }
  ]
}
```

## Command

```sh
brik64 validate payment-retry.json
```

## Output

```text
Accepted.
```

`Accepted.` means the file is well formed. The command does not compare `expected` with a computed result.
