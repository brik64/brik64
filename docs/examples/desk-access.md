# Desk access

Decide whether a person may enter a desk area. Staff are admitted during open hours. A guest is not admitted. The command checks the blueprint. It does not run the rules.

## Input blueprint

```json
{
  "schemaVersion": "brik64.logic-description/v1",
  "name": "Desk access",
  "purpose": "Decide whether a person may enter a desk area.",
  "inputs": [
    {
      "name": "role",
      "type": "enum",
      "required": true,
      "values": ["staff", "guest"]
    },
    {
      "name": "after_hours",
      "type": "boolean",
      "required": true
    }
  ],
  "outputs": [
    { "name": "admit", "type": "boolean" }
  ],
  "rules": [
    {
      "id": "staff-during-hours",
      "when": {
        "op": "all",
        "args": [
          { "op": "eq", "args": [{ "ref": "input.role" }, { "literal": "staff" }] },
          { "op": "eq", "args": [{ "ref": "input.after_hours" }, { "literal": false }] }
        ]
      },
      "then": [
        { "op": "set", "target": "output.admit", "value": { "literal": true } }
      ],
      "else": [
        { "op": "set", "target": "output.admit", "value": { "literal": false } }
      ]
    }
  ],
  "steps": [
    { "id": "decide", "ruleIds": ["staff-during-hours"] }
  ],
  "edgeCases": [
    {
      "id": "guest",
      "input": { "role": "guest", "after_hours": false },
      "expected": { "admit": false }
    }
  ]
}
```

## Command

```sh
brik64 validate desk-access.json
```

## Output

```text
Accepted.
```

`Accepted.` means the file is well formed. It does not mean a door opened.
