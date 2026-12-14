#!/usr/bin/env bats

# The README tables match the noir-ui tokens this repository generates from.

load test_helper

@test "README palette tables match palette.json" {
    local readme="$PROJECT_ROOT/README.md" section role hex n=0
    for section in Dark Light; do
        while IFS='|' read -r _ role hex _; do
            role="$(tr -d ' `' <<<"$role")"
            hex="$(tr -d ' `' <<<"$hex")"
            [ "$(pal "${section,,}" "$role")" = "$hex" ] || { echo "$section $role: README $hex"; return 1; }
            n=$((n + 1))
        done < <(sed -n "/^### $section$/,/^#/p" "$readme" | grep -E '^\| `[a-z]+\.[A-Za-z]+` \|')
    done
    [ "$n" -ge 20 ]
}

@test "README states the contrast floors the suite enforces" {
    local section
    section="$(sed -n '/^## Accessibility$/,/^## /p' "$PROJECT_ROOT/README.md")"
    grep -q '4.5:1' <<<"$section"
    grep -q '3:1' <<<"$section"
    grep -q 'tests/contrast.bats' <<<"$section"
}
