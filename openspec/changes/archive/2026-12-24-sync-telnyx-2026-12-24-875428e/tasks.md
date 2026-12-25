# Tasks

## 1. Sync

- [x] 1.1 Check out `sync/telnyx-api` (pin `875428e`) and write the API diff against the PR #35 merge
- [x] 1.2 Move overrides from removed canonical paths to their remaining aliases; carry coverage entries over
- [x] 1.3 Remove the four actions and two updates whose operations are gone; update the 0.1.0 changelog section
- [x] 1.4 `telnyx_network_default_gateway`: read the single object

## 2. Changed operations

- [x] 2.1 Compare generated docs with main for removed or retyped attributes
- [x] 2.2 Codegen: constraint-only unions under `merge_variants`, for every derive path, with a test; keep `avatar_settings` an object

## 3. New operations

- [x] 3.1 IAM overrides (9 resources, 3 data sources, 9 actions) and coverage
- [x] 3.2 `telnyx_dns_server`, `telnyx_stt_integration` and their lookups and actions
- [x] 3.3 Classify AI sandboxes and runtime operations `out_of_scope`
- [x] 3.4 Examples for the new resources

## 4. Check

- [x] 4.1 Changelog entries
- [x] 4.2 `make check` passes
- [x] 4.3 Acceptance tests: not run, `TELNYX_API_KEY` is not set
