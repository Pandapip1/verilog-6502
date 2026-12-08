#!/bin/sh
#
# Run every test/*_test.v against cpu.v and ALU.v with Icarus Verilog.
# A test passes when it prints DONE and no FAIL line.
#
cd "$(dirname "$0")" || exit 1
tmp=$(mktemp -d) || exit 1
trap 'rm -rf "$tmp"' EXIT
status=0
for t in *_test.v; do
    if iverilog -g2005 -o "$tmp/sim" "$t" ../cpu.v ../ALU.v &&
       vvp -n "$tmp/sim" > "$tmp/log"; then
        cat "$tmp/log"
        if grep -q '^DONE' "$tmp/log" && ! grep -q '^FAIL' "$tmp/log"; then
            echo "ok   $t"
            continue
        fi
    fi
    echo "FAIL $t"
    status=1
done
exit $status
