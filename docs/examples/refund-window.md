# Refund window

A return is inside the window when fewer than 14 days have passed and the item is unopened. The command checks the blueprint. It does not run the rules, and it does not move money.

## Input blueprint

```json
{
  "schemaVersion": "brik64.logic-description/v1",
  "name": "Refund window",
  "purpose": "Decide whether a return is inside the stated window.",
  "inputs": [
    {
      "name": "days_since_delivery",
      "type": "integer",
      "required": true,
      "constraints": { "minimum": 0 }
    },
    {
      "name": "opened",
      "type": "boolean",
      "required": true
    }
  ],
  "outputs": [
    { "name": "refund", "type": "boolean" }
  ],
  "rules": [
    {
      "id": "inside-window",
      "when": {
        "op": "all",
        "args": [
          { "op": "lt", "args": [{ "ref": "input.days_since_delivery" }, { "literal": 14 }] },
          { "op": "eq", "args": [{ "ref": "input.opened" }, { "literal": false }] }
        ]
      },
      "then": [
        { "op": "set", "target": "output.refund", "value": { "literal": true } }
      ],
      "else": [
        { "op": "set", "target": "output.refund", "value": { "literal": false } }
      ]
    }
  ],
  "steps": [
    { "id": "decide", "ruleIds": ["inside-window"] }
  ],
  "edgeCases": [
    {
      "id": "opened-item",
      "input": { "days_since_delivery": 2, "opened": true },
      "expected": { "refund": false }
    }
  ]
}
```

## Command

```sh
brik64 validate refund-window.json
```

## Output

```text
Accepted.
```

`Accepted.` means the file is well formed. It does not send a refund.
