# Command reference

The command is `brik64`. This page describes what a person runs and the description file the person writes. It does not include the command source.

`validate`, `login`, `logout`, and `mcp configure` do not contact a host.

## Commands

| Command | Exit | What you see |
| --- | --- | --- |
| `brik64 --help` | 0 | Usage text. |
| `brik64` | non-zero | Usage text. |
| `brik64 validate <file>` | 0 when the file is well formed | `Accepted.` |
| `brik64 validate <file>` | non-zero when it is not | `Rejected:` plus a field path and a message. |
| `brik64 login --token <token>` | 0 | `Credential stored on this machine.` |
| `brik64 login` with one line on standard input | 0 | `Credential stored on this machine.` |
| `brik64 login` with a blank token | non-zero | A message that a token is required. |
| `brik64 logout` | 0 | `Credential removed.` or `No credential was stored.` |
| `brik64 mcp configure [--out <file>]` | 0 | `Wrote <file>`. The default path is `mcp.json`. |
| `brik64 mcp configure` when the file exists | non-zero | A message to pass `--force`. |
| Anything else | non-zero | `Unknown command.` and the usage text. |

`login` does not print the token. Pass `--token` or pipe one line on standard input.

## What validate checks

`validate` checks that the description is well formed.

- It reads the file on this machine and does not send it anywhere.
- It does not run the rules.
- It does not compare an edge case `expected` object with a computed result.
- A missing file, a file that is not JSON, an unknown field, or a reference that does not name a declared input or output is rejected.

## Description fields

Schema version: `brik64.logic-description/v1`.

| Field | Role |
| --- | --- |
| `schemaVersion` | Must be `brik64.logic-description/v1`. |
| `name` | A non-empty name. |
| `purpose` | A non-empty purpose a person can read. |
| `inputs` | Array of input fields. |
| `outputs` | Array of output fields. |
| `rules` | Array of rules. |
| `steps` | Array of steps. Each step lists rule ids. |
| `edgeCases` | Array of edge cases. Each one records `input` and `expected`. |

Input fields use `name`, `type`, `required`, `constraints`, and `values`. Output fields use `name`, `type`, and `values`. `values` is only for type `enum`. `required` and `constraints` are only for inputs.

Field types: `boolean`, `integer`, `decimal`, `string`, `enum`.

Constraints: `minimum`, `maximum`, `minLength`, `maxLength`. Each one is a number.

A field name starts with a letter or `_` and then uses letters, digits, or `_`.

## Rules, steps, and edge cases

A rule has `id`, `when`, `then`, and an optional `else`. `then` and `else` are arrays of actions. `when` is an expression.

A step has `id` and `ruleIds`. Every rule id in the step must be a rule in the same file.

An edge case has `id`, `input`, and `expected`. The keys inside `input` must be declared inputs. The keys inside `expected` must be declared outputs.

## Expressions

An expression is one of:

- `{ "ref": "input.name" }` or `{ "ref": "output.name" }`
- `{ "literal": <boolean, number, string, or null> }`
- `{ "op": "<operator>", "args": [ ... ] }`

| Operator | Arguments |
| --- | --- |
| `all`, `any` | One or more expressions. |
| `not`, `is_present` | One expression. |
| `eq`, `neq`, `lt`, `lte`, `gt`, `gte`, `in` | Two expressions. |
| `add`, `subtract`, `multiply`, `divide` | Two expressions. |

## Actions

| Action | Fields |
| --- | --- |
| `set` | `target` is an output reference. `value` is an expression. |
| `emit` | `target` is an output reference. |
| `reject` | Optional `message` string. |

## Example: ticket route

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

## Example: payment retry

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

Save either object as a `.json` file and run `brik64 validate` on that path.

More end-to-end files are in [examples](examples/ticket-route.md).

## Compile, export, and receipts

<!-- TEMP -->

This page lists the commands in this showcase. A compile command, an export command, and a hash-receipt file are not in the list. Hosted documentation names TypeScript, Rust, and Python as output targets. Paid plans add hash-signed evidence receipts, a verifiable hash for each compiled artifact. The receipt file layout is not in this repository. Do not treat a compile command as present until `brik64 --help` on the installed binary lists it.
