#!/usr/bin/env python3
# gen_fault_lines.py: generate a word program in which any one of many
# statements can be made to fault, and say which line each one is on.
#
# A run-time fault names the line of the statement that raised it (SPEC 10.2).
# What makes that hard is everything else that ran first: a callee that stored
# lines of its own and returned, a deeper recursion, a loop that went round a
# few times, a contract hook. The hand-written cases in test_lang.sh pin those
# one at a time. This puts them next to each other, at random, and needs no
# expected output written down, because the generator knows where it put each
# fault.
#
# The program reads a number `t` from standard input. Every statement that can
# fault (a "site") has an id of its own, a multiple of 100, and takes a
# remainder by `t - id` or something within 9 of it. So with `t` set to a
# site's id that statement divides by zero and no other does, and with `t` set
# to 1 nothing faults and the program prints its sum. Every site is reached on
# every run: there's no branch on data, every loop runs a fixed number of
# times, and every function is called. Half the programs read `t` so that the
# compiler knows it's an integer, and half so that it doesn't, which decides
# whether the arithmetic around a site is checked in line or not.
#
# The shapes a site comes in:
#   - alone in a statement, before a call in it, and after one;
#   - after two calls, and between them;
#   - in the test of an `if` that has called;
#   - in a loop's body, which keeps its line in a register on x86-64 when it
#     calls nothing (SPEC 14), and in a loop's body after a call;
#   - in a loop's test, on its first pass and on a later one, with a body
#     that stores lines of its own;
#   - in a `:before` and an `:after` hook, and in the body of a function that
#     has one;
#   - in a function that recurses, on the way down and on the way back up;
#   - at the top level, between calls.
#
# Usage: gen_fault_lines.py <seed> <out.w> <out.sites>
#   out.sites gets one "<id> <line>" for each site.
import random
import sys


class Gen:
    def __init__(self, seed):
        self.r = random.Random(seed)
        self.lines = []
        self.sites = []
        self.next_id = 100
        self.nfun = self.r.randint(3, 6)
        # which functions carry a hook, and which kind
        self.hooks = {}
        for k in range(1, self.nfun + 1):
            if self.r.random() < 0.3:
                self.hooks[k] = self.r.choice(["before", "after"])
        self.rec = self.r.randint(1, self.nfun)
        # How many statements one call of each function runs, roughly, so a
        # function isn't handed more work than a test should wait for.
        self.cost = {0: 2}
        self.cur = 0
        self.mult = 1

    def emit(self, text):
        self.lines.append(text)
        return len(self.lines)

    def site(self, off=0):
        # The text of an expression that is 0 or 1 unless t is this site's id,
        # when it divides by zero. `off` moves the zero to a later evaluation.
        sid = self.next_id
        self.next_id += 100
        if off:
            return sid, "7 % (t - " + str(sid) + " + " + off + ")"
        return sid, "7 % (t - " + str(sid) + ")"

    def mark(self, sid, line):
        self.sites.append((sid, line))

    def call(self, k, depth):
        # A call to a function below this one, so the calls can't go round.
        # Function 0 is a leaf, and most calls go to it: a call to another
        # function is only made while the caller can afford what it costs.
        j = 0
        if k > 1 and self.r.random() < 0.4:
            j = self.r.randint(1, k - 1)
            if self.cur + self.cost[j] * self.mult > 4000:
                j = 0
        self.cur += self.cost[j] * self.mult
        if j == 0:
            return "f0(t)"
        return "f" + str(j) + "(t, " + depth + ")"

    def stmt(self, k, ind, depth, in_loop):
        r = self.r
        pad = "    " * ind
        kind = r.choice(["alone", "before", "after", "after", "two", "between", "if", "loop", "looptest", "latertest", "out"])
        if in_loop and kind in ("loop", "looptest", "latertest"):
            kind = "after"
        if kind == "alone":
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "s = s + " + e))
        elif kind == "before":
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "s = s + " + e + " + " + self.call(k, depth)))
        elif kind == "after":
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "s = s + " + self.call(k, depth) + " + " + e))
        elif kind == "two":
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "s = s + " + self.call(k, depth) + " + " + self.call(k, depth) + " + " + e))
        elif kind == "between":
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "s = s + " + self.call(k, depth) + " + " + e + " + " + self.call(k, depth)))
        elif kind == "if":
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "if " + self.call(k, depth) + " + " + e + " > 0 - 1000000"))
            sid2, e2 = self.site()
            self.mark(sid2, self.emit(pad + "    s = s + " + e2))
        elif kind == "loop":
            v = "i" + str(len(self.lines))
            self.emit(pad + v + " = 0")
            trips = r.randint(2, 4)
            self.emit(pad + "loop " + v + " < " + str(trips))
            n = r.randint(1, 3)
            self.mult *= trips
            for _ in range(n):
                self.stmt(k, ind + 1, depth, True)
            self.mult //= trips
            if r.random() < 0.5:
                sid, e = self.site()
                self.mark(sid, self.emit(pad + "    s = s + " + e))
            self.emit(pad + "    " + v + " = " + v + " + 1")
        elif kind == "looptest":
            v = "i" + str(len(self.lines))
            self.emit(pad + v + " = 0")
            sid, e = self.site()
            self.mark(sid, self.emit(pad + "loop " + v + " < 3 + 0 * (" + e + ")"))
            self.mult *= 3
            self.emit(pad + "    s = s + " + self.call(k, depth))
            self.mult //= 3
            self.emit(pad + "    " + v + " = " + v + " + 1")
        elif kind == "latertest":
            # The zero arrives on the test's third evaluation, after the body
            # has run twice and stored lines of its own.
            v = "i" + str(len(self.lines))
            self.emit(pad + v + " = 0")
            sid, e = self.site("2 - " + v)
            self.mult *= 4
            if r.random() < 0.5:
                self.mark(sid, self.emit(pad + "loop " + v + " < 4 + 0 * (" + e + ")"))
            else:
                self.mark(sid, self.emit(pad + "loop " + v + " < 4 + 0 * (" + self.call(k, depth) + " + " + e + ")"))
            self.emit(pad + "    s = s + " + self.call(k, depth))
            self.mult //= 4
            if r.random() < 0.5:
                self.emit(pad + "    out(s)")
            self.emit(pad + "    " + v + " = " + v + " + 1")
        else:
            self.emit(pad + "out(s)")

    def function(self, k):
        r = self.r
        name = "f" + str(k)
        self.cur = 2
        self.mult = 1
        self.emit(name + "(t, d)")
        self.emit("    s = 0")
        if k == self.rec:
            # down and back up: a site before the recursive call and one after
            self.emit("    if d > 0")
            sid, e = self.site()
            self.mark(sid, self.emit("        s = s + " + e + " + " + name + "(t, d - 1)"))
            sid, e = self.site()
            self.mark(sid, self.emit("        s = s + " + name + "(t, d - 1) % 5 + " + e))
        for _ in range(r.randint(2, 5)):
            self.stmt(k, 1, "d", False)
        sid, e = self.site()
        self.mark(sid, self.emit("    return s + " + e))
        # A function that calls itself runs its body seven times from a depth
        # of two.
        self.cost[k] = self.cur * (7 if k == self.rec else 1)
        if k in self.hooks:
            self.emit(name + ":" + self.hooks[k])
            sid, e = self.site()
            if self.hooks[k] == "before":
                self.mark(sid, self.emit("    return d + " + e + " > 0 - 1000000"))
            else:
                self.mark(sid, self.emit("    return result + " + e + " > 0 - 1000000000"))

    def program(self):
        r = self.r
        self.emit("f0(t)")
        self.emit("    u = t")
        sid, e = self.site()
        self.mark(sid, self.emit("    return u % 3 + " + e))
        for k in range(1, self.nfun + 1):
            self.function(k)
        if r.random() < 0.5:
            self.emit("t = number(in())")
        else:
            self.emit("t = number(in()) | 0")
        self.emit("s = f0(t)")
        self.cur = 0
        self.mult = 1
        for k in range(1, self.nfun + 1):
            if r.random() < 0.6:
                sid, e = self.site()
                self.mark(sid, self.emit("s = s + f" + str(k) + "(t, 2) + " + e))
            else:
                self.emit("s = s + f" + str(k) + "(t, 2)")
        for _ in range(r.randint(1, 3)):
            self.stmt(self.nfun + 1, 0, "2", False)
        self.emit("out(s)")
        return "\n".join(self.lines) + "\n"


def main():
    seed = int(sys.argv[1])
    g = Gen(seed)
    src = g.program()
    open(sys.argv[2], "w", newline="").write(src)
    open(sys.argv[3], "w", newline="").write("".join("%d %d\n" % (sid, ln) for sid, ln in g.sites))


main()
