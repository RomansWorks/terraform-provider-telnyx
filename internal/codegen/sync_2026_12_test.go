// Copyright (c) 2026 Roman Baron
// SPDX-License-Identifier: Apache-2.0

package codegen

import "testing"

// A oneOf that only says which of the object's own fields to set (one of
// background_id and background_color) keeps the object's shape with
// merge_variants.
func TestConstraintOnlyUnion(t *testing.T) {
	g := fixture(t)
	g.mergeUnions = true
	s := map[string]any{
		"type": "object",
		"properties": map[string]any{
			"avatar_id":        map[string]any{"type": "string"},
			"background_id":    map[string]any{"type": []any{"string", "null"}},
			"background_color": map[string]any{"type": []any{"string", "null"}},
		},
		"oneOf": []any{
			map[string]any{"required": []any{"background_id"}, "properties": map[string]any{"background_color": map[string]any{"type": "null"}}},
			map[string]any{"required": []any{"background_color"}, "properties": map[string]any{"background_id": map[string]any{"type": "null"}}},
		},
	}
	n := g.norm(s)
	if n["x-json"] == true || len(properties(n)) != 3 {
		t.Errorf("constraint-only union became %+v", n)
	}
	// A variant with a field of its own still makes a union.
	s["oneOf"] = []any{map[string]any{"properties": map[string]any{"other": map[string]any{"type": "string"}}}, map[string]any{"properties": map[string]any{"avatar_id": map[string]any{"type": "string"}}}}
	if constraintOnly(properties(s), s["oneOf"].([]any)) { //nolint:forcetypeassert
		t.Error("a variant with a new field is not constraint-only")
	}
}
