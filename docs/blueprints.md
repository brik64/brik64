# Logic blueprints

A logic blueprint is a description file. Schema version `brik64.logic-description/v1`. It names a purpose, inputs, outputs, rules, steps, and edge cases. Field rules are in the [command reference](cli-reference.md).

## Create

Write the JSON file yourself. This repository does not add a separate create command. Five files you can copy are in [examples](examples/ticket-route.md).

## Validate

```sh
brik64 validate description.json
```

```text
Accepted.
```

A file that is not well formed exits non-zero and prints `Rejected:` plus a field path and a message. The command reads the file on this machine. It does not send it anywhere, and it does not run the rules.

## Inspect

Read the blueprint and the command output. `Accepted.` means the shape is well formed. `Rejected:` names the field path and the message. Neither line is a result of running the rules.

## Export

<!-- TEMP -->

This repository's command reference does not include an export command. Hosted documentation names TypeScript, Rust, and Python as output targets. Do not treat an export command as present until `brik64 --help` on the installed binary lists it.
