## MODIFIED Requirements

### Requirement: Polymorphic and free-form values
Unions whose object variants each fix `type` to one value SHALL become one nested object with the union of the variants' fields, where `type` selects the variant. Free-form objects and other unions SHALL become strings holding JSON, compared after normalisation. A JSON attribute SHALL keep its configured value when the API returns the same document with extra keys, including in objects inside arrays.

#### Scenario: Tagged union
- **WHEN** an assistant configures `tools = [{ type = "hangup", hangup = {} }]`
- **THEN** the request carries `{"type": "hangup", "hangup": {}}`

#### Scenario: JSON formatting
- **WHEN** a JSON attribute differs from the API value only in key order or whitespace
- **THEN** the plan shows no change

#### Scenario: Server defaults in JSON
- **WHEN** the API returns a JSON attribute with keys the user did not set, and the keys the user set are unchanged
- **THEN** the plan shows no change

#### Scenario: Server defaults inside a JSON array
- **WHEN** the API adds keys the user did not set to the objects of an array in a JSON attribute, such as the nodes of `conversation_flow`
- **THEN** the plan shows no change

#### Scenario: Changed JSON array
- **WHEN** an array in a JSON attribute has a changed value, or an added, removed or reordered element
- **THEN** the plan shows the change
