# Performance

How fast `word` is, measured. This page is generated: `dev/benchmarks/mkperf.sh`
renders it from the numbers `dev/benchmarks/bench.sh`, `compilespeed.sh` and
`scaling.sh` produce, and `.github/workflows/bench.yml` is set up to regenerate it
on every push to `main`. Don't edit it by hand, since the next run overwrites it.
The Measured and Revision rows say which run these numbers came from.

| | |
|---|---|
| Measured | 2026-12-16 19:57 UTC |
| Revision | `bd9b324 (dirty tree: README.md, SPEC.md, compiler/word.w, dev/toolchain/README.md, dev/toolchain/corpus.txt and 13 more)` |
| Machine | a developer machine |
| CPU | Intel(R) Core(TM) Ultra 9 275HX (1 cores) |
| Kernel | Linux 6.6.87.2-microsoft-standard-WSL2 |
| Reps | 10 per benchmark per language |

> **Trust the ratios more than the milliseconds.** These runs happen on whatever
> machine ran them, usually a shared CI runner, so absolute times move between runs
> and can't be compared across revisions. word's time next to a C program built with
> `gcc -O2`, on the same machine in the same run, is what stays comparable. That's
> the column to watch, and the one a regression shows up in.

## word vs C, at a glance

Run time, peak memory and artifact size, each as word's figure divided by C's. Lower
is better, and 1.00 means word matched a `gcc -O2` binary. Run time is the median
of the reps. n/a means there's no C figure to compare with. `mapbench` has no C
version (C's standard library has no hash map), and neither do the JSON and net
ones, which are compared with Go, Python and Node instead, since a JSON parser or
an HTTPS client written in C from scratch would be a different exercise.

| benchmark | word | C | word ÷ C | peak RSS, word ÷ C | size, word ÷ C |
|---|---|---|---|---|---|
| `hello` | 0.164 ms | 0.306 ms | **0.54×** | 0.57× | 1.28× |
| `fib` | 6.313 ms | 1.944 ms | **3.25×** | 0.50× | 1.28× |
| `sieve` | 34.641 ms | 29.738 ms | **1.16×** | 1.03× | 1.28× |
| `mandelbrot` | 9.366 ms | 8.132 ms | **1.15×** | 0.50× | 1.54× |
| `vecmath` | 2.131 ms | 1.214 ms | **1.76×** | 0.50× | 1.54× |
| `strbuild` | 1.466 ms | 0.548 ms | **2.68×** | 1.45× | 1.27× |
| `strchain` | 5.815 ms | 4.580 ms | **1.27×** | 5.05× | 1.27× |
| `slicebench` | 9.488 ms | 7.704 ms | **1.23×** | 0.50× | 1.28× |
| `sortints` | 1.125 ms | 4.387 ms | **0.26×** | 0.56× | 1.27× |
| `mapbench` | 57.859 ms | n/a | n/a | n/a | n/a |
| `jsonbench` | 22.470 ms | n/a | n/a | n/a | n/a |
| `nethttp` | 73.472 ms | n/a | n/a | n/a | n/a |
| `nethttps` | 47.081 ms | n/a | n/a | n/a | n/a |

## Every language, every benchmark

No rep is thrown away, so each row shows where the runs landed as well as the
typical one. `peak_rss_KB` is the peak across the whole set. `build_ms` is one
build of a single file (Go's is timed after a warm-up build, so it's lower than a
cold one, and Python and Node have no build). A missing row means that language
has no version of the benchmark, or its toolchain wasn't installed on the machine
that measured. Every comparison toolchain is dev-only, and none of them is needed
to build or run word.

How to read the five timing columns:

- **median** is the middle rep, and it's what the ratios above are computed from.
  Half the reps were faster and half slower, so one rep slowed by whatever else
  the machine was doing doesn't move it, and neither does taking more reps.
- **min** is the fastest rep, the best case the machine allowed. It's biased low,
  since it's the single luckiest run and it drops as the rep count rises, so it
  sits beside the median instead of replacing it. Far below the median means the
  machine was noisy and the absolute times are worth less.
- **p95** is nearest-rank over the reps. At ten reps that's the slowest run and
  nothing more. It's here to show the tail, not to estimate one.
- **stddev** is the sample standard deviation across the reps: how far they
  spread. It describes this run's noise. It isn't a significance test, and at ten
  reps nothing on this page can establish that a difference is real. A gap
  between two languages that's small next to either one's spread hasn't been
  shown.
- **first** is the first rep of the set, whose page-cache and dynamic-loader
  state differ from the rest. It isn't a true cold start, since the binary was
  built moments earlier.

### hello

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 7 | 20480 | 0.164 | 0.142 | 0.332 | 0.062 | 0.164 | 768 | ok |
| c | 145 | 15952 | 0.306 | 0.286 | 0.633 | 0.105 | 0.307 | 1344 | ok |
| cpp | 132 | 15952 | 0.314 | 0.286 | 0.571 | 0.085 | 0.316 | 1344 | ok |
| go | 50 | 2397262 | 0.552 | 0.521 | 0.763 | 0.077 | 0.641 | 1728 | ok |
| python | 0 | 26 | 6.220 | 5.940 | 17.021 | 3.394 | 17.021 | 8448 | ok |
| node | 0 | 33 | 51.501 | 47.119 | 111.765 | 19.330 | 111.765 | 53440 | ok |

### fib

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 2 | 20480 | 6.313 | 5.897 | 7.494 | 0.486 | 6.352 | 768 | ok |
| c | 101 | 15984 | 1.944 | 1.832 | 2.431 | 0.209 | 1.917 | 1536 | ok |
| cpp | 97 | 15984 | 2.024 | 1.863 | 2.251 | 0.114 | 2.128 | 1536 | ok |
| go | 51 | 2397295 | 6.957 | 6.649 | 7.062 | 0.133 | 6.965 | 1728 | ok |
| python | 0 | 122 | 141.519 | 135.507 | 144.138 | 2.394 | 141.538 | 8448 | ok |
| node | 0 | 86 | 68.776 | 65.718 | 74.334 | 2.713 | 74.334 | 58436 | ok |

### sieve

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 2 | 20480 | 34.641 | 32.764 | 37.743 | 1.406 | 37.743 | 11712 | ok |
| c | 83 | 16008 | 29.738 | 27.625 | 33.635 | 1.678 | 29.112 | 11328 | ok |
| cpp | 171 | 16400 | 29.323 | 28.699 | 32.813 | 1.338 | 29.318 | 13248 | ok |
| go | 55 | 2397334 | 29.604 | 28.188 | 30.896 | 0.738 | 29.802 | 11904 | ok |
| python | 0 | 414 | 913.694 | 886.736 | 1218.314 | 98.684 | 902.095 | 18240 | ok |
| node | 0 | 220 | 90.514 | 85.755 | 100.545 | 4.562 | 100.545 | 69184 | ok |

### mandelbrot

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 24576 | 9.366 | 8.794 | 9.802 | 0.373 | 9.348 | 768 | ok |
| c | 74 | 15960 | 8.132 | 7.952 | 9.094 | 0.388 | 7.952 | 1536 | ok |
| cpp | 81 | 15960 | 8.343 | 7.940 | 9.857 | 0.600 | 7.970 | 1536 | ok |
| go | 48 | 2397544 | 8.909 | 8.406 | 10.115 | 0.518 | 8.815 | 1728 | ok |
| python | 0 | 443 | 561.413 | 540.442 | 605.872 | 18.759 | 564.172 | 8640 | ok |
| node | 0 | 444 | 63.136 | 58.931 | 66.402 | 2.277 | 66.081 | 62276 | ok |

### vecmath

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 3 | 24576 | 2.131 | 1.902 | 2.391 | 0.166 | 2.391 | 768 | ok |
| c | 98 | 15960 | 1.214 | 1.172 | 1.628 | 0.138 | 1.250 | 1536 | ok |
| cpp | 84 | 15960 | 1.204 | 1.171 | 1.376 | 0.074 | 1.208 | 1536 | ok |
| go | 50 | 2397420 | 2.361 | 2.081 | 2.628 | 0.158 | 2.418 | 1728 | ok |
| python | 0 | 166 | 274.450 | 263.751 | 298.076 | 10.055 | 272.006 | 8640 | ok |
| node | 0 | 207 | 55.804 | 51.374 | 57.240 | 1.714 | 56.729 | 59012 | ok |

### strbuild

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 2 | 20480 | 1.466 | 1.353 | 1.901 | 0.179 | 1.507 | 3072 | ok |
| c | 95 | 16064 | 0.548 | 0.525 | 0.911 | 0.116 | 0.577 | 2112 | ok |
| cpp | 192 | 16552 | 1.260 | 1.178 | 1.742 | 0.199 | 1.742 | 4032 | ok |
| go | 50 | 2397622 | 1.700 | 1.541 | 2.160 | 0.185 | 1.827 | 3840 | ok |
| python | 0 | 148 | 26.510 | 24.938 | 32.167 | 1.960 | 32.167 | 10368 | ok |
| node | 0 | 215 | 56.314 | 53.075 | 65.102 | 3.921 | 59.697 | 65944 | ok |

### strchain

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 2 | 20480 | 5.815 | 5.395 | 7.904 | 0.747 | 7.904 | 15508 | ok |
| c | 88 | 16096 | 4.580 | 4.277 | 4.684 | 0.143 | 4.657 | 3072 | ok |
| cpp | 213 | 16832 | 6.138 | 5.798 | 7.494 | 0.508 | 6.637 | 5088 | ok |
| go | 56 | 2397846 | 6.789 | 5.804 | 8.280 | 0.742 | 8.280 | 10560 | ok |
| python | 0 | 162 | 84.144 | 77.482 | 91.364 | 5.119 | 80.918 | 22464 | ok |
| node | 0 | 224 | 77.487 | 73.747 | 86.964 | 3.819 | 86.964 | 82060 | ok |

### slicebench

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 3 | 20480 | 9.488 | 9.334 | 10.799 | 0.540 | 9.689 | 1536 | ok |
| c | 77 | 16056 | 7.704 | 7.315 | 8.420 | 0.309 | 7.818 | 3072 | ok |
| cpp | 161 | 16512 | 8.933 | 8.376 | 9.842 | 0.454 | 8.926 | 4992 | ok |
| go | 56 | 2397342 | 7.103 | 6.880 | 7.869 | 0.277 | 7.375 | 3264 | ok |
| python | 0 | 185 | 187.700 | 176.080 | 198.594 | 6.793 | 183.083 | 10176 | ok |
| node | 0 | 268 | 94.111 | 85.455 | 100.258 | 4.829 | 100.258 | 69760 | ok |

### sortints

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 3 | 20480 | 1.125 | 0.998 | 1.558 | 0.196 | 1.178 | 1152 | ok |
| c | 77 | 16088 | 4.387 | 4.117 | 4.742 | 0.206 | 4.441 | 2040 | ok |
| cpp | 206 | 17008 | 3.098 | 2.844 | 3.812 | 0.297 | 3.000 | 3840 | ok |
| go | 54 | 2423038 | 4.755 | 4.375 | 5.407 | 0.295 | 4.705 | 2304 | ok |
| python | 0 | 147 | 17.872 | 16.404 | 20.342 | 1.059 | 20.342 | 10944 | ok |
| node | 0 | 264 | 62.342 | 59.456 | 69.146 | 2.945 | 64.327 | 62004 | ok |

### mapbench

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 3 | 28672 | 57.859 | 53.868 | 71.935 | 5.026 | 71.935 | 72828 | ok |
| cpp | 269 | 18000 | 196.367 | 188.364 | 215.920 | 8.624 | 188.364 | 40272 | ok |
| go | 52 | 2397502 | 182.490 | 165.053 | 204.810 | 13.919 | 184.507 | 54144 | ok |
| python | 0 | 140 | 186.803 | 177.883 | 192.175 | 4.092 | 184.903 | 62784 | ok |
| node | 0 | 183 | 255.499 | 243.625 | 309.961 | 23.219 | 247.926 | 124948 | ok |

### jsonbench

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 32768 | 22.470 | 21.596 | 27.871 | 1.781 | 27.871 | 79492 | ok |
| go | 64 | 3132502 | 55.995 | 53.446 | 59.716 | 1.647 | 54.848 | 31488 | ok |
| python | 0 | 376 | 31.930 | 31.113 | 42.733 | 3.476 | 42.733 | 22532 | ok |
| node | 0 | 384 | 65.480 | 63.967 | 68.801 | 1.716 | 68.422 | 71560 | ok |

### nethttp

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 56 | 405504 | 73.472 | 69.275 | 87.952 | 5.856 | 82.749 | 66844 | ok |
| go | 67 | 8549497 | 38.443 | 37.130 | 40.324 | 1.129 | 38.368 | 12864 | ok |
| python | 0 | 163 | 66.910 | 59.181 | 79.738 | 6.801 | 73.768 | 22656 | ok |
| node | 0 | 435 | 144.081 | 135.342 | 162.986 | 7.724 | 162.986 | 67020 | ok |

### nethttps

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 61 | 405504 | 47.081 | 45.214 | 50.508 | 1.757 | 49.404 | 17316 | ok |
| go | 82 | 8548672 | 29.383 | 28.791 | 30.334 | 0.494 | 30.334 | 12480 | ok |
| python | 0 | 226 | 57.690 | 55.963 | 58.438 | 0.950 | 56.985 | 22080 | ok |
| node | 0 | 481 | 113.413 | 112.222 | 124.227 | 3.791 | 112.880 | 63812 | ok |

## Compile speed

The compiler's own throughput, on generated sources and on itself. word
compiles, assembles and links in one process, with its own assembler and
linker, and there's no LLVM in the path.

```
4000 chained functions per source

language      lines   build_ms   artifact_B      lines/sec
word           8001         53       278528         150962
c              4002       1178        15952           3397
c0             4002        562       454328           7121
go             4006        852      2810937           4702

== word compiling its own 48688-line toolchain (compile+assemble+link) ==
word.w        48688        233      2285568         208961
```

## Scaling guards

The shapes that mustn't go quadratic: `sort` and a join chain in time, and
`copy` in a loop, which has to stay flat in memory.
`dev/toolchain/test_sort_scaling.sh`, `test_append_scaling.sh` and
`test_slice_scaling.sh` hold the same shapes to a bound (and
`test_compile_scaling.sh` does it for the compiler), and `ci.yml` runs them,
so a regression fails those suites as well as showing up here.

```
== sort(region): time vs n (expect ~2x per doubling: n log n) ==
         n         ms     rss_KB
     50000        1.1       1152
    100000        2.2       2304
    200000        5.3       6380
    400000        7.4      10284

== s = s . "a" . "b"  (left-nested chain) vs n (expect flat) ==
         n         ms     rss_KB
      2000        0.2        576
      4000        0.4        768
      8000        0.2        576
     16000        0.3        768

== s = s . ("a" . "b")  (right-associated; misses the in-place append) ==
         n         ms     rss_KB
      2000        0.2        576
      4000        0.2        576
      8000        0.5        576
     16000        0.8       1152
    320000        8.3      29100

== t = copy(s, j, j + 64) in a loop vs n (expect flat rss) ==
         n         ms     rss_KB
    250000        2.4        576
    500000        4.9        576
   1000000       10.3        768
   2000000       18.6        768
   4000000       37.9        576
```

## The machine, and which compilers these ratios are against

"word is 1.2x C" isn't a claim until it says which C. This is what
`bench.sh` recorded about its own run, written next to `results.csv` as it
measured, so it describes the machine these numbers came from and not
whichever machine rendered the page.

```
measured    2026-12-16 19:57 UTC
revision    bd9b324 (dirty tree: README.md, SPEC.md, compiler/word.w, dev/toolchain/README.md, dev/toolchain/corpus.txt and 13 more)
machine     a developer machine
cpu         Intel(R) Core(TM) Ultra 9 275HX (1 cores)
kernel      Linux 6.6.87.2-microsoft-standard-WSL2
reps        10 per benchmark per language

gcc         gcc (Debian 15.2.0-7) 15.2.0
g++         g++ (Debian 15.2.0-7) 15.2.0
rustc       (absent, skipped)
go          go version go1.26.4 linux/amd64
python3     Python 3.13.12
node        v24.15.0
```

## Reproducing this

```sh
sh dev/benchmarks/bench.sh          # -> dev/benchmarks/results.csv (+ the table above)
sh dev/benchmarks/compilespeed.sh   # -> dev/benchmarks/compilespeed.txt
sh dev/benchmarks/scaling.sh        # -> dev/benchmarks/scaling.txt
sh dev/benchmarks/mkperf.sh         # -> docs/PERFORMANCE.md
```

`bench.sh` runs each program ten times in each language and skips any comparison
language it can't find. The whole suite takes a few minutes. `REPS=3 sh
dev/benchmarks/bench.sh fib` narrows it to one benchmark with fewer reps, though
with three reps the spread columns don't mean much. It also writes
`dev/benchmarks/environment.txt`, which is the block above.

Nothing in `dev/benchmarks/` is needed to build or run word. gcc, g++, rustc, go,
python3 and node are dev-only, like GNU `as` and `openssl` elsewhere in the tree.
