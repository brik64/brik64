# Ticket route

Choose a desk from a ticket status. The command checks the blueprint. It does not run the rules.

## Input blueprint

```json
{
  "schemaVersion": "brik64.logic-description/v1",
  "name": "Ticket route",
  "purpose": "Choose a desk from a ticket status.",
  "inputs": [
    {
      "name": "status",
      "type": "enum",
      "required": true,
      "values": ["open", "closed"]
    }
  ],
  "outputs": [
    { "name": "desk", "type": "string" }
  ],
  "rules": [
    {
      "id": "closed-desk",
      "when": {
        "op": "eq",
        "args": [{ "ref": "input.status" }, { "literal": "closed" }]
      },
      "then": [
        { "op": "set", "target": "output.desk", "value": { "literal": "archive" } }
      ],
      "else": [
        { "op": "set", "target": "output.desk", "value": { "literal": "floor" } }
      ]
    }
  ],
  "steps": [
    { "id": "route", "ruleIds": ["closed-desk"] }
  ],
  "edgeCases": [
    {
      "id": "closed",
      "input": { "status": "closed" },
      "expected": { "desk": "archive" }
    }
  ]
}
```

## Command

```sh
brik64 validate ticket-route.json
```

## Output

```text
Accepted.
```

`Accepted.` means the file is well formed. Compile and export are not part of this command. <!-- TEMP -->
