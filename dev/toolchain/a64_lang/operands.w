// Operands taken from where they are: a call's leaf arguments, a computed
// subscript under a region that is a local, and a literal shift or bitwise
// operator on a proved integer. Each has its own form on x86-64, so every one
// is printed and the other target has to agree.

// ---- literal shifts and bitwise operators, on integers the compiler can prove
shifts(v)
    // `|` answers an integer or faults, so x is one the compiler has proved
    x = v | 0
    s = "" . x . ":"
    s = s . " " . (x << 0)
    s = s . " " . (x << 1)
    s = s . " " . (x << 2)
    s = s . " " . (x << 3)
    s = s . " " . (x << 4)
    s = s . " " . (x << 7)
    s = s . " " . (x << 8)
    s = s . " " . (x << 9)
    s = s . " " . (x << 15)
    s = s . " " . (x << 16)
    s = s . " " . (x << 17)
    s = s . " " . (x << 23)
    s = s . " " . (x << 24)
    s = s . " " . (x << 29)
    s = s . " " . (x << 30)
    s = s . " " . (x << 31)
    s = s . " " . (x << 32)
    s = s . " " . (x << 33)
    s = s . " " . (x << 40)
    s = s . " " . (x << 47)
    s = s . " " . (x << 48)
    s = s . " " . (x << 55)
    s = s . " " . (x << 60)
    s = s . " " . (x << 61)
    s = s . " " . (x << 62)
    s = s . " " . (x << 63)
    out(s)
    s = "" . x . ":"
    s = s . " " . (x >> 0)
    s = s . " " . (x >> 1)
    s = s . " " . (x >> 2)
    s = s . " " . (x >> 3)
    s = s . " " . (x >> 4)
    s = s . " " . (x >> 7)
    s = s . " " . (x >> 8)
    s = s . " " . (x >> 9)
    s = s . " " . (x >> 15)
    s = s . " " . (x >> 16)
    s = s . " " . (x >> 17)
    s = s . " " . (x >> 23)
    s = s . " " . (x >> 24)
    s = s . " " . (x >> 29)
    s = s . " " . (x >> 30)
    s = s . " " . (x >> 31)
    s = s . " " . (x >> 32)
    s = s . " " . (x >> 33)
    s = s . " " . (x >> 40)
    s = s . " " . (x >> 47)
    s = s . " " . (x >> 48)
    s = s . " " . (x >> 55)
    s = s . " " . (x >> 60)
    s = s . " " . (x >> 61)
    s = s . " " . (x >> 62)
    s = s . " " . (x >> 63)
    out(s)
    return 0

bits(v)
    x = v | 0
    s = "" . x . " &"
    s = s . " " . (x & 0)
    s = s . " " . (x & 1)
    s = s . " " . (x & 2)
    s = s . " " . (x & 3)
    s = s . " " . (x & 7)
    s = s . " " . (x & 15)
    s = s . " " . (x & 255)
    s = s . " " . (x & 256)
    s = s . " " . (x & 65535)
    s = s . " " . (x & 16777215)
    s = s . " " . (x & 1073741822)
    s = s . " " . (x & 1073741823)
    s = s . " " . (x & 1073741824)
    s = s . " " . (x & 2147483647)
    s = s . " " . (x & 2147483648)
    s = s . " " . (x & 4294967295)
    s = s . " " . (x & 1152921504606846975)
    out(s)
    s = "" . x . " |"
    s = s . " " . (x | 0)
    s = s . " " . (x | 1)
    s = s . " " . (x | 2)
    s = s . " " . (x | 3)
    s = s . " " . (x | 7)
    s = s . " " . (x | 15)
    s = s . " " . (x | 255)
    s = s . " " . (x | 256)
    s = s . " " . (x | 65535)
    s = s . " " . (x | 16777215)
    s = s . " " . (x | 1073741822)
    s = s . " " . (x | 1073741823)
    s = s . " " . (x | 1073741824)
    s = s . " " . (x | 2147483647)
    s = s . " " . (x | 2147483648)
    s = s . " " . (x | 4294967295)
    s = s . " " . (x | 1152921504606846975)
    out(s)
    s = "" . x . " ^"
    s = s . " " . (x ^ 0)
    s = s . " " . (x ^ 1)
    s = s . " " . (x ^ 2)
    s = s . " " . (x ^ 3)
    s = s . " " . (x ^ 7)
    s = s . " " . (x ^ 15)
    s = s . " " . (x ^ 255)
    s = s . " " . (x ^ 256)
    s = s . " " . (x ^ 65535)
    s = s . " " . (x ^ 16777215)
    s = s . " " . (x ^ 1073741822)
    s = s . " " . (x ^ 1073741823)
    s = s . " " . (x ^ 1073741824)
    s = s . " " . (x ^ 2147483647)
    s = s . " " . (x ^ 2147483648)
    s = s . " " . (x ^ 4294967295)
    s = s . " " . (x ^ 1152921504606846975)
    out(s)
    return 0

vals = text(14)
vals[0] = 0
vals[1] = 1
vals[2] = 2
vals[3] = 3
vals[4] = 255
vals[5] = 65536
vals[6] = 123456789
vals[7] = 4294967295
vals[8] = 4294967296
vals[9] = 1152921504606846976
vals[10] = 2305843009213693951
vals[11] = 0 - 1
vals[12] = 0 - 123456789
vals[13] = 0 - 2305843009213693951
vals[13] = vals[13] - 1
i = 0
loop i < len(vals)
    v = vals[i] + 0
    shifts(v)
    bits(v)
    i = i + 1

// ---- a call's arguments: literals of every width, text, locals in registers
// and in slots, parameters, and whatever isn't a leaf
show8(a, b, c, d, e, f, g, h)
    out("" . a . " " . b . " " . c . " " . d . " " . e . " " . f . " " . g . " " . h)
    return a

one(a)
    return a

pass(a, b, c)
    // parameters handed on, straight from the caller's frame
    r = show8(a, b, c, c, b, a, 0, 1)
    r = show8(c, 7, b, "t", a, 0 - 3, r, a + c)
    return r

many(n)
    // more locals than there are registers to pin them in
    l0 = n
    l1 = l0 + 1
    l2 = l1 + 2
    l3 = l2 + 3
    l4 = l3 + 4
    l5 = l4 + 5
    l6 = l5 + 6
    l7 = l6 + 7
    l8 = l7 + 8
    l9 = l8 + 9
    l10 = l9 + 10
    l11 = l10 + 11
    show8(l0, l1, l2, l3, l4, l5, l6, l7)
    show8(l11, l10, l9, l8, l7, l6, l5, l4)
    show8(l0, 5, l11, "x", l3, 1073741823, l8, 1073741824)
    show8(0, 1, 127, 128, 255, 256, 65535, 65536)
    show8(2147483647, 2147483648, 4294967295, 4294967296, 1073741822, 1073741823, 1073741824, 2305843009213693951)
    show8(-1, -2, -127, -128, -129, -1073741824, -1073741825, -2147483648)
    show8(one(l1), l2, one(one(l3)), l4 + l5, l6, one(7), 8, "nine")
    f = 2.5
    show8(f, l1, f + 1, 3, true, false, null, l2)
    return l0 + l1 + l2 + l3 + l4 + l5 + l6 + l7 + l8 + l9 + l10 + l11

down(n, acc, tag)
    if n == 0
        return acc
    return down(n - 1, acc + n, tag)

out(many(3))
out(pass(4, "five", 6))
out(down(200, 0, "t"))

// ---- a computed subscript under a region that is a local
sub(w, b, m, n)
    // loads: word-backed, byte-backed and a map, by a computed subscript
    s = ""
    i = 0
    loop i < n
        s = s . w[i * 2] . "," . w[(i * 2 + 1) % len(w)] . "," . b[(i * 7) & 15] . "," . b[w[i] & 15] . " "
        i = i + 1
    out(s)
    out(m["k" . (n - 1)] . " " . m["k" . 0] . " " . m[w[1] . ""])
    // stores: a leaf value, a computed one, and a literal
    i = 0
    loop i < n
        w[i + 1] = i
        w[(i + 2) % len(w)] = w[i] + w[i + 1]
        b[(i * 3) & 15] = 200 + i
        b[(i * 5) & 15] = w[i] & 255
        w[i * 2] = 7
        b[i + 8] = 9
        m["k" . i] = i * i
        m["j" . (i + 1)] = "v" . i
        i = i + 1
    return 0

dump(w, b, m)
    s = ""
    i = 0
    loop i < len(w)
        s = s . w[i] . " "
        i = i + 1
    out(s)
    s = ""
    i = 0
    loop i < len(b)
        s = s . b[i] . " "
        i = i + 1
    out(s)
    ks = keys(m)
    s = ""
    i = 0
    loop i < len(ks)
        s = s . ks[i] . "=" . m[ks[i]] . " "
        i = i + 1
    out(s)
    return 0

ww = text(16)
bb = bytes(16)
mm = {}
i = 0
loop i < 16
    ww[i] = i * 3
    bb[i] = i * 11
    mm["k" . i] = i
    i = i + 1
mm["3"] = "three"
sub(ww, bb, mm, 6)
dump(ww, bb, mm)
// the same shapes where the compiler knows the region's kind and length
tt = text(8)
yy = bytes(8)
i = 0
loop i < 8
    tt[(i * 3) % 8] = i
    yy[(i * 5) % 8] = i + 100
    i = i + 1
s = ""
i = 0
loop i < 8
    s = s . tt[(i + 1) % 8] . ":" . yy[(i + 3) % 8] . " "
    i = i + 1
out(s)
lit = "abcdefgh"
out(lit[(len(lit) - 1) % 8] . " " . lit[len(s) % 8] . " " . "xyz"[(7 * 3) % 3])
