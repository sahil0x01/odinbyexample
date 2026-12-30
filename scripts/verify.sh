#!/usr/bin/env bash
#
# verify.sh — the only thing that writes output.txt.
#
# For every example under examples/<chapter>/<slug>/:
#   1. odin build <slug>.odin -file -vet     (must succeed against the pinned release)
#   2. run the command in the md's `run:` field and capture stdout
#   3. compare it with output.txt; fail on drift
#
# Options:
# Examples that are meant to end by panicking declare `exit: <code>` in
# their front matter; everything else must exit 0.
#
#   --refresh       rewrite output.txt instead of failing on drift
#   --display       also run examples marked `display: true` (they open a window)
#   --only=<slug>   verify a single example
#
# Examples marked `nondeterministic: true` must still build and run, but their
# output.txt is only rewritten with --refresh, because it contains timings,
# timestamps, or addresses that change on every run.

set -u

cd "$(dirname "$0")/.."

pinned=$(cat odin-version.txt)
installed=$(odin version | awk '{print $3}' | cut -d: -f1)
if [ "$pinned" != "$installed" ]; then
	echo "error: odin-version.txt pins $pinned but the installed compiler is $installed"
	exit 1
fi

refresh=0
display=0
only=""
for arg in "$@"; do
	case "$arg" in
		--refresh) refresh=1 ;;
		--display) display=1 ;;
		--only=*) only="${arg#--only=}" ;;
		*) echo "unknown option: $arg"; exit 2 ;;
	esac
done

status=0
built=0
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fm_value() { # fm_value <file> <key>
	sed -n "s/^$2: *//p" "$1" | head -n 1
}

for dir in examples/*/*/; do
	dir="${dir%/}"
	slug="$(basename "$dir")"
	slug="${slug#*-}"
	src="$dir/$slug.odin"
	md="$dir/$slug.md"
	out="$dir/output.txt"

	if [ -n "$only" ] && [ "$only" != "$slug" ]; then
		continue
	fi
	if [ ! -f "$src" ] || [ ! -f "$md" ]; then
		echo "==> $slug: missing $slug.odin or $slug.md"
		status=1
		continue
	fi

	run="$(fm_value "$md" run)"
	nondeterministic="$(fm_value "$md" nondeterministic)"
	needs_display="$(fm_value "$md" display)"

	echo "==> $slug"

	if ! (cd "$dir" && odin build "$slug.odin" -file -vet -out:"$tmp/$slug"); then
		echo "    BUILD FAILED"
		status=1
		continue
	fi
	built=$((built + 1))

	if [ "$needs_display" = "true" ] && [ "$display" != 1 ]; then
		echo "    run skipped (needs a display; pass --display)"
		continue
	fi

	exit_expected="$(fm_value "$md" exit)"
	[ -n "$exit_expected" ] || exit_expected=0

	(cd "$dir" && eval "$run") >"$tmp/$slug.out" 2>"$tmp/$slug.err"
	rc=$?
	if [ "$rc" != "$exit_expected" ]; then
		echo "    RUN FAILED (exit $rc, expected $exit_expected)"
		sed 's/^/    /' "$tmp/$slug.err"
		status=1
		continue
	fi

	if [ ! -f "$out" ]; then
		echo "    wrote output.txt (new)"
		cp "$tmp/$slug.out" "$out"
		continue
	fi

	if cmp -s "$tmp/$slug.out" "$out"; then
		echo "    ok"
		continue
	fi

	if [ "$refresh" = 1 ] || [ "$nondeterministic" = "true" ]; then
		cp "$tmp/$slug.out" "$out"
		echo "    output.txt refreshed"
		continue
	fi

	echo "    OUTPUT DRIFT:"
	diff -u "$out" "$tmp/$slug.out" | sed 's/^/    /'
	status=1
done

if [ "$status" = 0 ]; then
	echo "verified $built examples against Odin $pinned"
else
	echo "FAILED"
fi
exit $status
