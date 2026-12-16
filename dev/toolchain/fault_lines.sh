#!/bin/sh
# fault_lines.sh: a fault names the line of the statement that raised it,
# whatever ran before it. Checked on generated programs.
#
# gen_fault_lines.py writes a program in which any one of a few dozen
# statements can be made to fault, by the number the program reads, and lists
# the line each of them is on. Each program is run once for every such
# statement and has to stop with exit status 70 and a message that starts
# `p.w:<that line>: `. It's run once more with a number that faults nowhere,
# and has to finish. The statements sit before and after calls, between two of
# them, in loops and loop tests, in contract hooks and in a function that calls
# itself, so what this holds is the part of SPEC 10.2 that a call makes hard:
# the callee stored lines of its own, and the caller's fault still names the
# caller. The generator knows where it put each fault, so there's no expected
# output to keep.
#
# It isn't a suite of its own. test_lang.sh runs it for the host, which is how
# it runs natively on Windows too, and test_a64_lang.sh runs it for arm64
# under qemu.
#
#     sh dev/toolchain/fault_lines.sh [-arm64] [programs] [first seed]
#
# 12 programs by default, about 350 faults. For a soak, give it a few thousand.
# WORD names the compiler, and QEMU the emulator -arm64 runs the result under.
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../.." && pwd)
. "$here/hostpath.sh"
WORD=${WORD:-"$root/word"}
arch=""
if [ "$1" = "-arm64" ]; then arch="-arm64"; shift; fi
N=${1:-12}; first=${2:-1}
[ -x "$WORD" ] || { echo "fault lines: FAIL (no word binary at $WORD)"; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "fault lines: FAIL (no python3 to generate the programs)"; exit 1; }
run=""
if [ -n "$arch" ]; then
  run=${QEMU:-$(command -v qemu-aarch64-static || command -v qemu-aarch64 || true)}
  case "$(uname -m)" in aarch64|arm64) run=" ";; esac
  [ -n "$run" ] || { echo "fault lines: FAIL (no qemu-aarch64 to run an arm64 build)"; exit 1; }
fi
tmp=$(hostpath "$(mktemp -d)"); trap 'rm -rf "$tmp"' EXIT
gen=$(hostpath "$here/gen_fault_lines.py")
TO=""; command -v timeout >/dev/null 2>&1 && TO="timeout 60"

progs=0; sites=0; fail=0
seed=$first
while [ "$seed" -lt $((first + N)) ]; do
  python3 "$gen" "$seed" "$tmp/p.w" "$tmp/p.sites"
  rm -f "$tmp/p"
  if ! "$WORD" build $arch "$tmp/p.w" -o "$tmp/p" > "$tmp/err" 2>&1; then
    echo "  FAIL seed $seed: the program did not build: $(head -1 "$tmp/err")"
    fail=$((fail+1)); seed=$((seed+1)); continue
  fi
  chmod +x "$tmp/p"
  # A number no site answers to: the program finishes.
  echo 1 | $TO $run "$tmp/p" > "$tmp/out" 2>&1; rc=$?
  if [ "$rc" != 0 ]; then
    echo "  FAIL seed $seed: with nothing to fault it exited $rc: $(tail -1 "$tmp/out")"
    fail=$((fail+1))
  fi
  # Each site in turn. The read is from a file, not a pipe, so the counters
  # are still this shell's when the loop ends.
  while read -r id line; do
    echo "$id" | $TO $run "$tmp/p" > "$tmp/out" 2>&1; rc=$?
    last=$(tail -1 "$tmp/out" | tr -d '\r')
    case "$last" in "p.w:$line: "*) hit=1;; *) hit=0;; esac
    if [ "$rc" = 70 ] && [ "$hit" = 1 ]; then sites=$((sites+1))
    else
      echo "  FAIL seed $seed: the statement on line $line (site $id) faulted as [$last], exit $rc"
      fail=$((fail+1))
    fi
  done < "$tmp/p.sites"
  progs=$((progs+1))
  seed=$((seed+1))
done
what="x86-64"; [ -n "$arch" ] && what="arm64"
echo "fault lines ($what): $progs programs, $sites faults on their own lines, $fail failed"
[ "$fail" = 0 ]
