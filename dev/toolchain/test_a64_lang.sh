#!/bin/sh
# test_a64_lang.sh: the arm64 code generator checked against the x86-64 one.
# word builds each program in a64_lang/ for both targets, runs the arm64 binary
# under qemu-user and the x86-64 one directly, and the exit status and output
# have to match byte for byte. The other backend is the oracle, so a new
# program in a64_lang/ is a new test on both targets with no expected output to
# maintain.
set -e
here=$(cd "$(dirname "$0")" && pwd); root=$(cd "$here/../.." && pwd)
WORD=${WORD:-"$root/word"}
[ -x "$WORD" ] || { echo "FAIL: no word binary at $WORD"; exit 1; }

tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
ok=0; fail=0

QEMU=$(command -v qemu-aarch64-static || command -v qemu-aarch64 || true)
case "$(uname -m)" in aarch64|arm64) QEMU=" ";; esac
if [ -z "$QEMU" ]; then
  # Without qemu we can't run the arm64 binaries, but every program still has
  # to build for arm64.
  for f in "$here"/a64_lang/*.w; do
    if "$WORD" build -arm64 "$f" -o "$tmp/a" >"$tmp/err" 2>&1; then ok=$((ok+1))
    else echo "  FAIL (arm64 build): $(basename "$f")"; head -2 "$tmp/err"; fail=$((fail+1)); fi
  done
  echo "SKIP: no qemu-aarch64 to run the result; $ok/$((ok+fail)) programs built for arm64"
  [ "$fail" = 0 ]
  exit $?
fi

for f in "$here"/a64_lang/*.w; do
  name=$(basename "$f")
  if ! "$WORD" build -arm64 "$f" -o "$tmp/a64" >"$tmp/err" 2>&1; then
    echo "  FAIL (arm64 build): $name"; head -2 "$tmp/err"; fail=$((fail+1)); continue
  fi
  if ! "$WORD" build "$f" -o "$tmp/x86" >"$tmp/err" 2>&1; then
    echo "  FAIL (x86-64 build): $name"; head -2 "$tmp/err"; fail=$((fail+1)); continue
  fi
  chmod +x "$tmp/a64" "$tmp/x86"
  # Both read stdin from /dev/null, so a program that reads it gets the same
  # empty input on either target.
  ra=0; $QEMU "$tmp/a64" < /dev/null > "$tmp/out.a64" 2>&1 || ra=$?
  rx=0; "$tmp/x86"       < /dev/null > "$tmp/out.x86" 2>&1 || rx=$?
  if [ "$ra" != "$rx" ]; then
    echo "  FAIL: $name exited $ra on arm64, $rx on x86-64"; fail=$((fail+1)); continue
  fi
  if cmp -s "$tmp/out.a64" "$tmp/out.x86"; then ok=$((ok+1))
  else
    echo "  FAIL: $name printed different things"
    diff "$tmp/out.x86" "$tmp/out.a64" | head -8
    fail=$((fail+1))
  fi
done

# Faults have to read the same on both targets too, down to the line number.
# Every program here exits 70 with `<file>:<line>: <what>`, except the sum of
# the two largest literals, which is in range and prints. In order:
# - Two top-level returns of a value that isn't a whole number, where the
#   compiler can't see its kind. The status is `n & 255` (SPEC 8.1), so each
#   faults the way `&` does. The float's status used to come from its box
#   address, 1 on x86-64 and 13 on arm64.
# - Bounds, divide by zero, stack exhaustion, a write to a literal, overflow,
#   and the wrong kind handed to a builtin or a for-each loop.
# - A split with an empty separator and a stringify of a cycle. No wrong kind
#   reaches these, so test_kinds.sh can't hold them. arm64 printed both one
#   byte short.
# - Five allocations too large to exist. Each target once wrapped these into a
#   tiny block with a huge length (test_gaps.sh checks the message).
# - Two negative shift counts written as constants. x86-64 skipped the range
#   check on that path and let the instruction mask the count to six bits, so
#   `1 << (0 - 1)` gave 0 and `1 >> (0 - 64)` gave 1. SPEC 3.1 says a count
#   outside 0 .. 63 faults.
# - Two cycles compared with ==. arm64's rt_eq had no stack guard and crashed
#   with SIGSEGV where x86-64 faulted.
# - Writes to the read-only regions (SPEC 3.7): a map key in range, through
#   keys() and out of range, then a literal out of range. arm64 checked bounds
#   first and answered `index out of bounds` where x86-64 answered `write to a
#   literal`.
# - A text element that isn't a character (-5, then a surrogate) written as
#   JSON. Both targets used to write these out; test_json.sh holds the answer.
# - A map key holding a region, which both targets used to accept (test_gaps.sh
#   holds the answer).
# - A masked sum into a 32-bit local that overflows before the mask. Both
#   targets added in 32-bit registers and printed 0 (test_gaps.sh holds the
#   answer).
for prog in 'return number("2.5")' 'f(a)
    return a
return f("x")' 'a = text(3)
out(a[7])' 'out(1 / 0)' 'r(n)
    return r(n + 1)
out(r(1))' 's = "hi"
s[0] = 65' 'out(2305843009213693951 + 2305843009213693951)' 'm = {a: 1}
out(len(copy(m, 0, 2)))' 'f(y)
    loop v in y
        out(v)
f({a: 1})' 'id(v)
    return v
out(len(copy(id(5), 0, 2)))' 'f(a)
    i = 0
    s = 0
    loop i < len(a)
        i = i + 1
        s = s + a[i]
    return s
out(f(array(3)))' 'f(a)
    i = 0
    s = 0
    loop i <= len(a)
        s = s + a[i]
        i = i + 1
    return s
out(f(array(3)))' 'big()
    y = 2
    return y
f(a)
    return a + big() + a
out(f(2305843009213693951))' 'far()
    z = 99
    return z
f(a)
    return a[far()]
out(f(array(3)))' 'out(env(123))' 'out(round("x"))' 'out(len(array(true)))' 'out(len(text(true)))' 'a = array(1)
a[0] = 5
out(sort(a[0]))' 'a = array(1)
a[0] = 5
out(find(a[0], 5))' 'import txt
out(split("a", ""))' 'import json
a = array(1)
a[0] = a
out(stringify(a))' 'n = 2305843009213693951 + 1
out(len(text(n)))' 'n = 2305843009213693951 - 1
out(len(array(n)))' 'n = 2305843009213693951 * 2 + 1
out(len(bytes(n)))' 'n = 2305843009213693951 + 1
out(len(pad("x", n, 32)))' 'out(len(bytes(40000000000000)))' 'out(1 << (0 - 1))' 'out(1 >> (0 - 64))' 'a = array(1)
a[0] = a
b = array(1)
b[0] = b
out(a == b)' 'a = {}
a["s"] = a
b = {}
b["s"] = b
out(a == b)' 'm = {}
k = "" . "abc"
m[k] = 1
k[0] = 120' 'm = {}
k = "" . "abc"
m[k] = 1
q = keys(m)
q[0][0] = 120' 'm = {}
k = "" . "abc"
m[k] = 1
k[99] = 120' 's = "hi"
s[99] = 65' 'import json
t = text(2)
t[0] = 97
t[1] = 0 - 5
out(stringify(t))' 't = text(1)
t[0] = 55296
out({a: t})' 'x = array(1)
x[0] = "ab"
m = {}
m[x] = 1' 'f(a, b)
    y = 0
    y = (a + b) & 4294967295
    return y
m = 2305843009213693951
m = m + m + 1
out(f(m, 1))'; do
  printf '%s\n' "$prog" > "$tmp/fault.w"
  "$WORD" build -arm64 "$tmp/fault.w" -o "$tmp/a64" >/dev/null 2>&1 || true
  "$WORD" build        "$tmp/fault.w" -o "$tmp/x86" >/dev/null 2>&1 || true
  chmod +x "$tmp/a64" "$tmp/x86"
  ra=0; $QEMU "$tmp/a64" < /dev/null > "$tmp/out.a64" 2>&1 || ra=$?
  rx=0; "$tmp/x86"       < /dev/null > "$tmp/out.x86" 2>&1 || rx=$?
  if [ "$ra" = "$rx" ] && cmp -s "$tmp/out.a64" "$tmp/out.x86"; then ok=$((ok+1))
  else
    echo "  FAIL (fault): arm64 exit $ra [$(cat "$tmp/out.a64")], x86-64 exit $rx [$(cat "$tmp/out.x86")]"
    fail=$((fail+1))
  fi
done

# A fault inside a loop, on every path the x86-64 line register takes (SPEC 14).
# There a statement that calls nothing keeps its line in r9 instead of storing
# it, and each of its faults writes the line out on the way: from the in-line
# code through a stub, and on an out-of-line path that calls a helper by
# storing it before the call and loading r9 again after. arm64 stores every
# line the plain way, so it's the oracle for which line each of these names.
# In order: a bound on a store and on a load, an overflow, an operand that
# stops being a number, a bound after float arithmetic and after a map read in
# the same statement, the right side of || and of && after a comparison's
# helper, a loop test on a later pass (in line, and in its helper), a condition
# that stops being one, a literal and a map key, a byte-backed target the
# compiler can't see (the value, then the bound), a shift count, a zero
# divisor, a subscript that stops being whole, an inner loop, a for-each body,
# a return, a counter's overflow, a statement after a call, a target that
# stops being a region, a masked sum into a 32-bit local, and a comparison used
# as a value.
#
# The last seven are a computed subscript under a region that is a local, which
# x86-64 evaluates ahead of loading the region. What the subscript prints still
# comes before the region's own fault, on a load and on a store, and a fault
# inside the subscript still wins. Then the faults of the store itself: a bound
# (word-backed and byte-backed), a subscript that isn't whole, and a literal.
for prog in 'a = array(3)
i = 0
loop i < 10
    a[i] = i
    i = i + 1' 'a = array(3)
s = 0
i = 0
loop i < 10
    s = s + a[i]
    i = i + 1
out(s)' 'x = 3
i = 0
loop i < 100
    x = x * 3
    i = i + 1
out(x)' 'hide(v)
    return v
v = hide(1)
k = 0
s = 0
loop k < 3
    s = v + 1
    v = hide("str")
    k = k + 1
out(s)' 'hide(v)
    return v
a = array(2)
v = hide(1.5)
k = 0
t = 0
loop k < 3
    t = (v + 1) + a[k + 5]
    k = k + 1
out(t)' 'hide(v)
    return v
a = array(2)
m = hide({k: 1})
i = 0
t = 0
loop i < 3
    t = m["k"] + a[i + 5]
    i = i + 1
out(t)' 'hide(v)
    return v
a = array(2)
s = hide("x")
i = 0
loop i < 3
    if s == 5 || a[i + 7] == 1
        out("yes")
    i = i + 1' 'hide(v)
    return v
a = array(2)
f = hide(2.5)
i = 0
loop i < 3
    if f > 1 && a[i + 7] == 1
        out("yes")
    i = i + 1' 'a = array(3)
a[0] = 1
a[1] = 1
a[2] = 1
i = 0
n = 0
loop a[i] == 1
    n = n + 1
    i = i + 1
out(n)' 'hide(v)
    return v
lim = hide(3)
i = 0
loop i < lim
    i = i + 1
    lim = hide("x")
out(i)' 'hide(v)
    return v
x = true
k = 0
loop k < 3
    if x
        out(k)
    x = hide(0)
    k = k + 1' 's = "abc"
k = 0
loop k < 2
    s[k] = 65
    k = k + 1' 'm = {}
k = "" . "abc"
m[k] = 1
i = 0
loop i < 2
    k[i] = 120
    i = i + 1' 'hide(v)
    return v
b = hide(bytes(4))
i = 0
loop i < 2
    b[i] = "x"
    i = i + 1' 'hide(v)
    return v
b = hide(bytes(2))
i = 0
loop i < 5
    b[i] = 7
    i = i + 1' 'x = 0
k = 60
loop k < 70
    x = 1 << k
    k = k + 1
out(x)' 'x = 0
k = 0
loop k < 5
    x = 7 % (2 - k)
    k = k + 1
out(x)' 'hide(v)
    return v
a = array(4)
i = hide(1)
k = 0
loop k < 3
    a[i] = k
    i = hide(1.5)
    k = k + 1' 'a = array(3)
i = 0
loop i < 3
    j = 0
    loop j < 5
        a[i + j] = 1
        j = j + 1
    i = i + 1' 'a = array(3)
b = array(2)
n = 0
loop v in a
    b[n] = v
    n = n + 1' 'f(a)
    i = 5
    loop i < 9
        return a[i]
    return 0
out(f(array(3)))' 'i = 2305843009213693951
i = i + i
n = 0
loop n < 5
    i = i + 1
    n = n + 1
out(i)' 'a = array(2)
i = 0
loop i < 5
    out(i)
    a[i] = 1
    i = i + 1' 'hide(v)
    return v
x = hide(array(2))
i = 0
loop i < 3
    x[0] = i
    x = hide(7)
    i = i + 1' 'hide(v)
    return v
y = 0
v = hide(3)
k = 0
loop k < 3
    y = (y + v) & 4294967295
    v = hide("s")
    k = k + 1
out(y)' 'hide(v)
    return v
a = array(2)
s = hide("x")
i = 0
t = false
loop i < 3
    t = s == "x" && a[i + 3] == 0
    i = i + 1
out(t)' 'say(v)
    out("subscript " . v)
    return v
hide(v)
    return v
x = hide(7)
i = 0
loop i < 3
    out(x[say(i) + 1])
    i = i + 1' 'say(v)
    out("subscript " . v)
    return v
hide(v)
    return v
x = hide(true)
i = 0
loop i < 3
    x[say(i) * 2] = i
    i = i + 1' 'hide(v)
    return v
a = array(2)
x = hide(5)
i = 0
loop i < 3
    out(x[a[i + 4] + 1])
    i = i + 1' 'a = text(4)
i = 0
loop i < 9
    a[i * 2] = a[i] + 1
    i = i + 1' 'a = text(8)
i = 0
loop i < 5
    a[i / 2] = i
    i = i + 1' 's = "abcd"
i = 0
loop i < 2
    s[i + 1] = 66
    i = i + 1' 'b = bytes(4)
i = 0
loop i < 4
    b[i * 2] = 300 + i
    i = i + 1'; do
  printf '%s\n' "$prog" > "$tmp/fault.w"
  "$WORD" build -arm64 "$tmp/fault.w" -o "$tmp/a64" >/dev/null 2>&1 || true
  "$WORD" build        "$tmp/fault.w" -o "$tmp/x86" >/dev/null 2>&1 || true
  chmod +x "$tmp/a64" "$tmp/x86"
  ra=0; $QEMU "$tmp/a64" < /dev/null > "$tmp/out.a64" 2>&1 || ra=$?
  rx=0; "$tmp/x86"       < /dev/null > "$tmp/out.x86" 2>&1 || rx=$?
  # Each of these has to stop with a located fault, not just agree: a program
  # that ran to the end on both targets would be testing nothing.
  if [ "$ra" = "$rx" ] && [ "$rx" = 70 ] && cmp -s "$tmp/out.a64" "$tmp/out.x86"; then ok=$((ok+1))
  else
    echo "  FAIL (fault in a loop): arm64 exit $ra [$(cat "$tmp/out.a64")], x86-64 exit $rx [$(cat "$tmp/out.x86")]"
    echo "$prog" | sed 's/^/      /'
    fail=$((fail+1))
  fi
done

# A fault in a statement that has made a call, and a fault on the far side of
# one. On x86-64 each function keeps its line in its own frame and nothing is
# put back after a call (SPEC 14). arm64 keeps one line for the whole program
# and puts it back, so it's the oracle for which line each of these names. In
# order: after deeper recursion has returned, after callees that ran loops of
# their own, after two calls and an out(), on the way back up a recursion, a
# call in a loop's test that answers none on a later pass, two calls in one
# sum, a join after a call, and a store through a call's answer in a loop.
#
# Then the places a line has to be found some other way. A guard that runs
# ahead of its function's prologue, on the caller's frame: its own overflow,
# and the caller's fault once it has returned. A contract wrapper, which
# stands between a caller and a body: the same guard under one, a fault after
# a call through one, the stack running out with no contract and in a
# contract's body, a fault in a hook, and a hook that says no inside a loop.
# And the bundled net library, which stores no line and reports the program's
# statement that called in: a fault inside it, the program's own fault after
# it, a hook on one of its functions that says no, a library fault under such
# a hook, the caller's fault after a hooked call, and a hook the library
# itself reaches (hmac_sha256 calls sha256) that says no and that faults.
for prog in 'down(n, xs)
    if n == 0
        return 0
    r = down(n - 1, xs)
    if n == 3
        return xs[r + 9]
    return r
out(down(5, array(2)))' 'leaf(n)
    s = 0
    i = 0
    loop i < n
        s = s + i
        i = i + 1
    return s
mid(n)
    return leaf(n) + leaf(n + 1)
top(xs)
    return xs[mid(3)]
out(top(array(2)))' 'big()
    y = 2305843009213693951
    return y
f(a)
    t = a + 1
    out(t)
    return big() + big() + t
out(f(2))' 'note(v)
    out(v)
    return v
bad(v)
    w = v
    if w > 0
        return none
    return w
r(n)
    if n == 0
        return 0
    k = note(n) + r(n - 1)
    return k + bad(k)
out(r(3))' 'pick(i)
    if i < 2
        return 1
    return none
i = 0
loop pick(i) + 1 > 0
    out(i)
    i = i + 1
out(i)' 'id(v)
    w = v
    return w
bump(v)
    return id(v) + id(v) + 2305843009213693951 + 2305843009213693951
out(bump(1))' 'f(n)
    return n + 1
x = f(1)
y = none
out(f(x) . y[2])' 'f(i)
    j = i
    return j
a = array(3)
i = 0
loop i < 9
    a[f(i)] = i
    i = i + 1' 'g(n)
    if n < 0
        return n - 1
    return n
m = 0 - 2305843009213693951 - 2305843009213693951 - 2
out(g(m))' 'g(n)
    if n < 2
        return n + 1
    return n
f(xs)
    return g(1) + xs[7]
out(f(array(2)))' 'g(n)
    if n < 0
        return n - 1
    return n
g:before
    return n < 5
m = 0 - 2305843009213693951 - 2305843009213693951 - 2
out(g(m))' 'g(n)
    if n < 2
        return n + 1
    return n
g:after
    return result > 0
f(xs)
    return g(1) + xs[7]
out(f(array(2)))' 'deep(n)
    return deep(n + 1) + 1
out(deep(0))' 'deep(n)
    return deep(n + 1) + 1
deep:after
    return result > 0
out(deep(0))' 'half(n)
    return n / 2
half:after
    return result[0] == 1
out(half(4))' 'chk(a, b)
    return a == b
chk:before
    return kind(a) == "number"
loop chk(1, 1)
    out(chk("x", 1))' 'x = 5
y = sha256(x)
out(y)
if x == 0
    out(get("http://127.0.0.1:1/"))' 'f(a)
    b = array(2)
    h = sha256(b)
    return a[len(h)]
if false
    out(get("http://127.0.0.1:1/"))
out(f(array(3)))' 'sha256:before
    return len(msg) < 4
if false
    out(get("http://127.0.0.1:1/"))
out(len(sha256(array(2))))
out(len(sha256(array(9))))' 'sha256:before
    return true
if false
    out(get("http://127.0.0.1:1/"))
x = 7
out(len(sha256(x)))' 'sha256:after
    return len(result) == 32
f(a)
    h = sha256(array(2))
    return a[len(h)]
if false
    out(get("http://127.0.0.1:1/"))
out(f(array(3)))' 'sha256:before
    return len(msg) < 100
if false
    out(get("http://127.0.0.1:1/"))
k = array(4)
out(len(hmac_sha256(k, array(3))))
out(len(hmac_sha256(k, array(60))))' 'sha256:before
    return msg[70] == 0
if false
    out(get("http://127.0.0.1:1/"))
k = array(4)
out(len(hmac_sha256(k, array(3))))'; do
  printf '%s\n' "$prog" > "$tmp/fault.w"
  # The last program's binaries go first, so one that doesn't build can't pass
  # on what they printed.
  rm -f "$tmp/a64" "$tmp/x86"
  "$WORD" build -arm64 "$tmp/fault.w" -o "$tmp/a64" >/dev/null 2>&1 || true
  "$WORD" build        "$tmp/fault.w" -o "$tmp/x86" >/dev/null 2>&1 || true
  if [ ! -f "$tmp/a64" ] || [ ! -f "$tmp/x86" ]; then
    echo "  FAIL (fault across a call): the program did not build for both targets"
    echo "$prog" | sed 's/^/      /'
    fail=$((fail+1)); continue
  fi
  chmod +x "$tmp/a64" "$tmp/x86"
  ra=0; $QEMU "$tmp/a64" < /dev/null > "$tmp/out.a64" 2>&1 || ra=$?
  rx=0; "$tmp/x86"       < /dev/null > "$tmp/out.x86" 2>&1 || rx=$?
  if [ "$ra" = "$rx" ] && [ "$rx" = 70 ] && cmp -s "$tmp/out.a64" "$tmp/out.x86"; then ok=$((ok+1))
  else
    echo "  FAIL (fault across a call): arm64 exit $ra [$(cat "$tmp/out.a64")], x86-64 exit $rx [$(cat "$tmp/out.x86")]"
    echo "$prog" | sed 's/^/      /'
    fail=$((fail+1))
  fi
done

# The same question of generated programs, where no oracle is needed: the
# generator knows the line it put each fault on (fault_lines.sh). test_lang.sh
# runs these for the host, and this runs them on arm64.
if fl=$(WORD="$WORD" QEMU="$QEMU" sh "$here/fault_lines.sh" -arm64 6 1 2>&1); then ok=$((ok+1))
else
  echo "  FAIL (generated fault lines): $(echo "$fl" | tail -4 | tr '\n' ' ')"
  fail=$((fail+1))
fi

# net used to be 12,303 lines of hand-written x86-64, so arm64 couldn't build a
# net program. The net library is written in word now (carried in
# compiler/word.w) and bundled into a program that calls a net verb, so these
# have to build for arm64. The refusal path (a64_giveup) is still in the
# compiler for a construct arm64 can't compile, but no program reaches it now.
for prog in 'out(get("http://example.com"))' 'out(post("http://x", "y"))' 'out(head("http://x"))'; do
  printf '%s\n' "$prog" > "$tmp/un.w"
  rm -f "$tmp/a64"
  if "$WORD" build -arm64 "$tmp/un.w" -o "$tmp/a64" >"$tmp/err" 2>&1 && [ -f "$tmp/a64" ]; then
    ok=$((ok+1))
  else
    echo "  FAIL: arm64 could not build a net program: $prog -- $(head -1 "$tmp/err")"
    fail=$((fail+1))
  fi
done

# Big frames, on both targets. A scope held at most 256 names, and past that
# arm64 had three faults nobody could reach: a frame of 4096 bytes or more was
# never allocated (`sub sp, sp, x9` read register 31 as xzr), a frame slot past
# 4095 was set to its own offset instead of the word for 0, and an argument
# slot past 4095 would not assemble. Each program prints its answer, and both
# targets must print that answer.
big() { # <name> <expected output> <awk program that writes the source>
  awk "$3" > "$tmp/big.w"
  "$WORD" build -arm64 "$tmp/big.w" -o "$tmp/a64" >"$tmp/err" 2>&1 \
    && "$WORD" build "$tmp/big.w" -o "$tmp/x86" >>"$tmp/err" 2>&1 \
    || { echo "  FAIL (big frame build): $1 -- $(head -1 "$tmp/err")"; fail=$((fail+1)); return; }
  chmod +x "$tmp/a64" "$tmp/x86"
  ra=0; ga=$($QEMU "$tmp/a64" 2>&1) || ra=$?
  rx=0; gx=$("$tmp/x86" 2>&1) || rx=$?
  if [ "$ra" = 0 ] && [ "$rx" = 0 ] && [ "$ga" = "$2" ] && [ "$gx" = "$2" ]; then ok=$((ok+1))
  else echo "  FAIL (big frame): $1 arm64 [$ga] exit $ra, x86-64 [$gx] exit $rx, want [$2]"; fail=$((fail+1)); fi
}
big "300 names at the top level" 44850 'BEGIN{for(i=0;i<300;i++)print "v"i" = "i; print "t = 0"; for(i=0;i<300;i++) print "t = t + v"i; print "out(t)"}'
big "5000 locals in a function" 12497500 'BEGIN{print "f()"; for(i=0;i<5000;i++)print "    v"i" = "i; print "    t = 0"; for(i=0;i<5000;i++) print "    t = t + v"i; print "    return t"; print "out(f())"}'
big "5000 parameters" 4999 'BEGIN{printf "g("; for(i=0;i<5000;i++) printf "%sp%d", (i?", ":""), i; print ")"; print "    return p0 + p4999"; printf "out(g("; for(i=0;i<5000;i++) printf "%s%d", (i?", ":""), i; print "))"}'
big "5000 parameters through a contract hook" 4999 'BEGIN{printf "g("; for(i=0;i<5000;i++) printf "%sp%d", (i?", ":""), i; print ")"; print "    return p0 + p4999"; print "g:before"; print "    return p4999 > 0"; printf "out(g("; for(i=0;i<5000;i++) printf "%s%d", (i?", ":""), i; print "))"}'
big "a 24 KB frame, 200 calls deep" 4498700 'BEGIN{print "f(n)"; for(i=0;i<3000;i++)print "    v"i" = "i; print "    t = 0"; for(i=0;i<3000;i++) print "    t = t + v"i; print "    if n == 0"; print "        return t"; print "    return f(n - 1) + 1"; print "out(f(200))"}'

echo "a64 vs x86-64, same programs: $ok passed, $fail failed"
[ "$fail" = 0 ]
