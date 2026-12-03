# Use cases

Each case is a logic blueprint a person can read. `brik64 validate` checks the file on this machine. `Accepted.` means the file is well formed. The command does not run the rules.

## Ticket route

A support desk sends a closed ticket to archive and an open ticket to the floor.

Command: `brik64 validate ticket-route.json`

Output:

```text
Accepted.
```

Full blueprint: [Ticket route](examples/ticket-route.md).

## Payment retry

A billing desk retries a payment only when the account is open and the attempt count is still under the limit recorded in the blueprint.

Command: `brik64 validate payment-retry.json`

Output:

```text
Accepted.
```

Full blueprint: [Payment retry](examples/payment-retry.md).

## Desk access

A workplace admits staff during open hours and does not admit a guest.

Command: `brik64 validate desk-access.json`

Output:

```text
Accepted.
```

Full blueprint: [Desk access](examples/desk-access.md).

## Shipping hold

A warehouse holds a parcel when the recorded weight is above 30.

Command: `brik64 validate shipping-hold.json`

Output:

```text
Accepted.
```

Full blueprint: [Shipping hold](examples/shipping-hold.md).

## Refund window

A shop accepts the return in the blueprint when fewer than 14 days have passed and the item is unopened.

Command: `brik64 validate refund-window.json`

Output:

```text
Accepted.
```

Full blueprint: [Refund window](examples/refund-window.md).
