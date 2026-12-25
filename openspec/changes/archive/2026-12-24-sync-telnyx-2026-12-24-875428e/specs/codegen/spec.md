## MODIFIED Requirements

### Requirement: Merged union variants
An override with `merge_variants: true` SHALL merge a union whose variants are objects with fields of the same types into one object: enums joined unless a variant takes any value, and a field Required only when every variant requires it. Without the key, such unions SHALL stay JSON attributes.

#### Scenario: One body per provider
- **WHEN** `POST /voice_clones` takes one object per provider and the override sets `merge_variants: true`
- **THEN** `name`, `language`, `gender` and `voice_provider` are attributes, and `voice_provider` accepts every provider's values

## ADDED Requirements

### Requirement: Constraint-only unions
With `merge_variants: true`, a union whose variants only name fields the enclosing object already has SHALL keep the object's own fields and add no shape. The key SHALL apply to resources, data sources, lists and actions alike.

#### Scenario: Union that picks one field
- **WHEN** `avatar_settings` of an AI assistant has `background_id` and `background_color` and a oneOf that requires one of them, and the override sets `merge_variants: true`
- **THEN** `avatar_settings` is an object attribute with both fields, not a JSON string
