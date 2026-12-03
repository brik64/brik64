# Shipping hold

Hold a parcel when the recorded weight is above 30. The command checks the blueprint. It does not run the rules, and it does not contact a carrier.

## Input blueprint

```json
{
  "schemaVersion": "brik64.logic-description/v1",
  "name": "Shipping hold",
  "purpose": "Hold a parcel when the recorded weight is above 30.",
  "inputs": [
    {
      "name": "weight_kg",
      "type": "integer",
      "required": true,
      "constraints": { "minimum": 0 }
    }
  ],
  "outputs": [
    { "name": "hold", "type": "boolean" }
  ],
  "rules": [
    {
      "id": "above-limit",
      "when": {
        "op": "gt",
        "args": [{ "ref": "input.weight_kg" }, { "literal": 30 }]
      },
      "then": [
        { "op": "set", "target": "output.hold", "value": { "literal": true } }
      ],
      "else": [
        { "op": "set", "target": "output.hold", "value": { "literal": false } }
      ]
    }
  ],
  "steps": [
    { "id": "check-weight", "ruleIds": ["above-limit"] }
  ],
  "edgeCases": [
    {
      "id": "over",
      "input": { "weight_kg": 31 },
      "expected": { "hold": true }
    }
  ]
}
```

## Command

```sh
brik64 validate shipping-hold.json
```

## Output

```text
Accepted.
```

`Accepted.` means the file is well formed. The command does not weigh a parcel.
