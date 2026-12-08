# Model Evolution & CI Governance

Guard against accidental breaking changes by running three checks in sequence on every PR.

## Common Breaking Changes

Flagged by `smithy diff` (or requiring review):

- Removing a published operation, shape, or member
- Changing a member's target type
- Tightening constraints (`@length`, `@range`, `@pattern`)
- Changing an `@http` method or URI path
- Adding or removing `@required` or `@default` on existing members
- Removing an `enum` or `union` member

Adding optional output members or new `enum` members is generally compatible, provided clients tolerate unknown fields/values.

## CI Pipeline Steps

Run in order; fail the PR if any step exits non-zero:

1. **`smithy validate`** — enforces built-in rules and P10 custom validators (`DANGER`/`ERROR` fails the build).
2. **`smithy build`** — validates `@examples` and generates OpenAPI 3.1.0.
3. **`smithy diff`** — compares the PR model against the published `main` baseline:

```sh
smithy validate
smithy build
smithy diff --old baseline/model --new model
```

Fetch `baseline/model` from `origin/main` (or the last release artifact) before running `smithy diff`. Intentional breaking changes require an API version bump and explicit approval.
