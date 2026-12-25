# Design

## Removals before the first release

The release spec requires a deprecation cycle before removal. That rule protects released versions; v0.1.0 is prepared but not tagged, so no published provider has these types. Keeping them would mean hand-written operations for endpoints the spec no longer lists, and the generator cannot build them. They are removed now and listed in a NOTES changelog entry. If Telnyx restores an operation, a later sync adds it back.

## Canonical path removed

The aliased-paths rule picked `/oauth/clients` and similar paths as canonical. Upstream dropped those and kept the aliases. The override moves to the alias path and the coverage entry (bucket, Terraform type, note) moves with it, so the type, its schema and its import id do not change.

## Constraint-only unions

`TelnyxAvatarSettings` is an object with its own properties plus a `oneOf` whose variants only say which of `background_id` and `background_color` is set. The generator treated the `oneOf` as a union and fell back to a JSON attribute, which would retype `avatar_settings` from an object to a string. With `merge_variants: true`, a union whose inline variants name only fields the object already has is dropped and the object keeps its fields. It is opt-in, because applying it everywhere turned `telnyx_pay_connector.config` from JSON into an object whose write-only field the generator rejects. `merge_variants` now also applies to actions, data sources and lists, through one helper that restores the previous setting.

## New resources

- Statements, grants, API key scopes and federated credentials have no single read; they use `read_from` on their list. `actions` is a set.
- `telnyx_iam_settings` is a singleton like `telnyx_auto_recharge_preferences`.
- Service account tokens keep `token` from the create response (`create_only`, sensitive).
- AI sandboxes are runtime compute with a timeout and their own end state. A Terraform resource would drift as soon as a sandbox ends on its own, so all sandbox operations are `out_of_scope`.

## Tests

- Codegen: `TestConstraintOnlyUnion`.
- Conformance runs every new resource against the descriptor-driven fake API.
- Examples validate with `make examples-check`.
