# Performance

How fast `word` is, measured. This page is generated: `dev/benchmarks/mkperf.sh`
renders it from the numbers `dev/benchmarks/bench.sh`, `compilespeed.sh` and
`scaling.sh` produce, and `.github/workflows/bench.yml` is set up to regenerate it
on every push to `main`. Don't edit it by hand, since the next run overwrites it.
The Measured and Revision rows say which run these numbers came from.

| | |
|---|---|
| Measured | 2026-12-16 20:51 UTC |
| Revision | `bc99a65` |
| Machine | GitHub Actions `Linux/X64` (a shared runner) |
| CPU | Intel(R) Xeon(R) 6973P-C (4 cores) |
| Kernel | Linux 7.0.0-1020-azure |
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
| `hello` | 0.258 ms | 0.466 ms | **0.55×** | 0.27× | 1.28× |
| `fib` | 8.282 ms | 2.998 ms | **2.76×** | 0.25× | 1.28× |
| `sieve` | 51.141 ms | 42.633 ms | **1.20×** | 1.04× | 1.28× |
| `mandelbrot` | 11.364 ms | 9.848 ms | **1.15×** | 0.25× | 1.54× |
| `vecmath` | 3.400 ms | 1.143 ms | **2.97×** | 0.25× | 1.54× |
| `strbuild` | 1.632 ms | 0.750 ms | **2.18×** | 1.49× | 1.28× |
| `strchain` | 8.474 ms | 6.669 ms | **1.27×** | 4.88× | 1.26× |
| `slicebench` | 19.018 ms | 11.860 ms | **1.60×** | 0.48× | 1.28× |
| `sortints` | 1.313 ms | 4.950 ms | **0.27×** | 0.57× | 1.27× |
| `mapbench` | 88.947 ms | n/a | n/a | n/a | n/a |
| `jsonbench` | 28.004 ms | n/a | n/a | n/a | n/a |
| `nethttp` | 121.977 ms | n/a | n/a | n/a | n/a |
| `nethttps` | 63.742 ms | n/a | n/a | n/a | n/a |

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
| word | 4 | 20480 | 0.258 | 0.251 | 0.304 | 0.018 | 0.304 | 388 | ok |
| c | 27 | 15952 | 0.466 | 0.452 | 0.480 | 0.008 | 0.470 | 1416 | ok |
| cpp | 109 | 15952 | 0.504 | 0.478 | 0.537 | 0.017 | 0.499 | 1416 | ok |
| rust | 417 | 4492336 | 0.645 | 0.615 | 0.852 | 0.068 | 0.657 | 2272 | ok |
| go | 31 | 2401798 | 0.957 | 0.850 | 1.063 | 0.060 | 1.063 | 1992 | ok |
| python | 0 | 26 | 8.454 | 8.298 | 9.291 | 0.345 | 9.112 | 9280 | ok |
| node | 0 | 33 | 18.830 | 17.263 | 104.744 | 27.245 | 104.744 | 44016 | ok |

### fib

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 20480 | 8.282 | 8.173 | 8.414 | 0.076 | 8.173 | 388 | ok |
| c | 49 | 15984 | 2.998 | 2.933 | 3.049 | 0.035 | 3.033 | 1544 | ok |
| cpp | 70 | 15992 | 2.995 | 2.980 | 3.022 | 0.016 | 3.020 | 1544 | ok |
| rust | 83 | 4493064 | 5.702 | 5.632 | 5.786 | 0.044 | 5.733 | 2268 | ok |
| go | 31 | 2401839 | 8.966 | 8.755 | 9.203 | 0.124 | 9.203 | 1992 | ok |
| python | 0 | 122 | 155.222 | 152.333 | 180.777 | 10.860 | 152.815 | 9280 | ok |
| node | 0 | 86 | 36.567 | 35.122 | 47.744 | 3.631 | 47.744 | 49892 | ok |

### sieve

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 20480 | 51.141 | 50.263 | 53.047 | 0.885 | 52.241 | 11820 | ok |
| c | 36 | 16000 | 42.633 | 41.147 | 44.565 | 1.005 | 43.493 | 11400 | ok |
| cpp | 133 | 16368 | 43.435 | 41.905 | 44.587 | 0.969 | 42.800 | 13280 | ok |
| rust | 111 | 4493176 | 43.638 | 41.917 | 45.786 | 1.430 | 43.600 | 11896 | ok |
| go | 31 | 2401990 | 43.255 | 41.587 | 44.538 | 1.008 | 44.498 | 12104 | ok |
| python | 0 | 414 | 1175.381 | 1110.444 | 1307.889 | 63.104 | 1115.064 | 19036 | ok |
| node | 0 | 220 | 84.184 | 82.105 | 89.020 | 2.022 | 89.020 | 60720 | ok |

### mandelbrot

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 5 | 24576 | 11.364 | 11.326 | 11.426 | 0.025 | 11.352 | 388 | ok |
| c | 35 | 15968 | 9.848 | 9.816 | 10.127 | 0.093 | 9.816 | 1544 | ok |
| cpp | 48 | 15968 | 9.822 | 9.800 | 9.876 | 0.025 | 9.859 | 1544 | ok |
| rust | 77 | 4493312 | 10.514 | 10.404 | 10.567 | 0.047 | 10.514 | 2280 | ok |
| go | 32 | 2402248 | 11.105 | 10.974 | 11.626 | 0.175 | 11.074 | 1872 | ok |
| python | 0 | 443 | 915.643 | 807.388 | 1168.896 | 106.350 | 809.742 | 9620 | ok |
| node | 0 | 444 | 36.102 | 32.838 | 42.715 | 3.030 | 38.492 | 52604 | ok |

### vecmath

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 5 | 24576 | 3.400 | 3.382 | 3.422 | 0.014 | 3.422 | 388 | ok |
| c | 38 | 15960 | 1.143 | 1.127 | 1.158 | 0.010 | 1.138 | 1544 | ok |
| cpp | 50 | 15968 | 1.140 | 1.125 | 1.154 | 0.008 | 1.154 | 1544 | ok |
| rust | 65 | 4493192 | 2.024 | 2.005 | 2.101 | 0.028 | 2.101 | 2296 | ok |
| go | 33 | 2402004 | 3.665 | 3.621 | 3.917 | 0.096 | 3.698 | 2000 | ok |
| python | 0 | 166 | 361.273 | 346.592 | 408.746 | 19.798 | 363.327 | 9492 | ok |
| node | 0 | 207 | 26.974 | 24.069 | 29.387 | 1.724 | 29.387 | 50540 | ok |

### strbuild

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 20480 | 1.632 | 1.532 | 2.276 | 0.226 | 1.830 | 3072 | ok |
| c | 42 | 16048 | 0.750 | 0.713 | 0.827 | 0.033 | 0.780 | 2056 | ok |
| cpp | 177 | 16576 | 1.797 | 1.748 | 1.905 | 0.052 | 1.905 | 4020 | ok |
| rust | 88 | 4493952 | 0.913 | 0.888 | 0.979 | 0.031 | 0.979 | 2676 | ok |
| go | 31 | 2402054 | 2.054 | 1.929 | 2.143 | 0.074 | 2.055 | 4040 | ok |
| python | 0 | 148 | 38.120 | 36.363 | 40.537 | 1.482 | 37.790 | 11464 | ok |
| node | 0 | 215 | 28.541 | 26.465 | 31.644 | 1.785 | 30.937 | 57516 | ok |

### strchain

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 20480 | 8.474 | 7.814 | 9.374 | 0.486 | 8.604 | 15668 | ok |
| c | 45 | 16200 | 6.669 | 6.537 | 7.435 | 0.269 | 6.694 | 3208 | ok |
| cpp | 198 | 16840 | 6.672 | 6.523 | 6.947 | 0.154 | 6.947 | 5412 | ok |
| rust | 84 | 4494888 | 4.203 | 4.109 | 4.520 | 0.144 | 4.520 | 3708 | ok |
| go | 32 | 2402526 | 8.747 | 8.346 | 9.594 | 0.427 | 9.594 | 8392 | ok |
| python | 0 | 162 | 121.464 | 117.725 | 128.287 | 3.598 | 124.610 | 23516 | ok |
| node | 0 | 224 | 61.587 | 59.698 | 66.736 | 2.077 | 59.887 | 75704 | ok |

### slicebench

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 5 | 20480 | 19.018 | 16.669 | 20.668 | 1.124 | 19.605 | 1536 | ok |
| c | 38 | 16048 | 11.860 | 11.723 | 12.001 | 0.083 | 12.001 | 3208 | ok |
| cpp | 134 | 16536 | 12.806 | 12.518 | 12.990 | 0.156 | 12.776 | 5088 | ok |
| rust | 82 | 4494136 | 15.151 | 14.788 | 16.240 | 0.385 | 16.240 | 3708 | ok |
| go | 32 | 2402174 | 9.974 | 9.524 | 10.109 | 0.198 | 9.735 | 3536 | ok |
| python | 0 | 185 | 291.942 | 283.631 | 295.626 | 4.422 | 283.631 | 10972 | ok |
| node | 0 | 268 | 65.281 | 63.020 | 69.648 | 1.901 | 64.857 | 58584 | ok |

### sortints

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 4 | 20480 | 1.313 | 1.267 | 1.367 | 0.033 | 1.367 | 1152 | ok |
| c | 36 | 16080 | 4.950 | 4.888 | 5.037 | 0.045 | 4.915 | 2036 | ok |
| cpp | 210 | 17024 | 3.909 | 3.856 | 4.121 | 0.078 | 4.013 | 3812 | ok |
| rust | 158 | 4497704 | 1.560 | 1.503 | 1.625 | 0.038 | 1.625 | 2556 | ok |
| go | 33 | 2431550 | 6.956 | 6.655 | 7.093 | 0.133 | 6.763 | 2592 | ok |
| python | 0 | 147 | 26.096 | 25.458 | 26.714 | 0.448 | 26.629 | 11668 | ok |
| node | 0 | 264 | 41.940 | 38.949 | 45.477 | 2.585 | 45.477 | 56864 | ok |

### mapbench

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 5 | 28672 | 88.947 | 84.160 | 92.814 | 2.747 | 92.814 | 72356 | ok |
| cpp | 263 | 17960 | 253.510 | 240.218 | 294.027 | 17.354 | 240.218 | 40272 | ok |
| rust | 219 | 4519520 | 285.410 | 270.787 | 299.810 | 9.109 | 299.810 | 67220 | ok |
| go | 31 | 2402254 | 224.768 | 214.193 | 251.105 | 12.370 | 214.193 | 50832 | ok |
| python | 0 | 140 | 264.608 | 255.900 | 303.015 | 14.435 | 268.760 | 63700 | ok |
| node | 0 | 183 | 293.488 | 278.972 | 328.282 | 15.583 | 299.827 | 124848 | ok |

### jsonbench

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 7 | 32768 | 28.004 | 25.922 | 29.890 | 1.245 | 29.890 | 78664 | ok |
| go | 31 | 3141494 | 62.903 | 60.372 | 70.388 | 3.972 | 60.372 | 27004 | ok |
| python | 0 | 376 | 48.706 | 44.666 | 52.005 | 2.496 | 45.870 | 23532 | ok |
| node | 0 | 384 | 45.352 | 42.746 | 47.565 | 1.717 | 47.565 | 63592 | ok |

### nethttp

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 85 | 405504 | 121.977 | 120.258 | 137.725 | 7.517 | 137.648 | 67056 | ok |
| go | 52 | 8579903 | 55.032 | 52.787 | 57.075 | 1.328 | 55.142 | 13684 | ok |
| python | 0 | 163 | 89.095 | 86.516 | 95.062 | 2.660 | 87.930 | 23716 | ok |
| node | 0 | 435 | 114.724 | 100.829 | 130.621 | 9.769 | 130.621 | 60508 | ok |

### nethttps

| language | build_ms | artifact_B | median | min | p95 | stddev | first | peak_rss_KB | |
|---|---|---|---|---|---|---|---|---|---|
| word | 76 | 405504 | 63.742 | 62.943 | 68.690 | 2.068 | 64.158 | 17220 | ok |
| go | 54 | 8580350 | 35.013 | 33.784 | 35.727 | 0.599 | 34.045 | 13720 | ok |
| python | 0 | 226 | 78.340 | 76.346 | 81.485 | 1.737 | 79.771 | 23572 | ok |
| node | 0 | 481 | 86.869 | 85.518 | 97.469 | 3.743 | 97.469 | 58128 | ok |

## Compile speed

The compiler's own throughput, on generated sources and on itself. word
compiles, assembles and links in one process, with its own assembler and
linker, and there's no LLVM in the path.

```
4000 chained functions per source

language      lines   build_ms   artifact_B      lines/sec
word           8001         76       278528         105276
c              4002       1581        15960           2531
c0             4002        679       470712           5894
rust           4001       1831      4492896           2185
go             4006        660      2819457           6070

== word compiling its own 48688-line toolchain (compile+assemble+link) ==
word.w        48688        320      2285568         152150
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
     50000        1.4       1152
    100000        2.5       2304
    200000        5.9       4608
    400000       10.3       9868

== s = s . "a" . "b"  (left-nested chain) vs n (expect flat) ==
         n         ms     rss_KB
      2000        0.3        388
      4000        0.3        388
      8000        0.3        388
     16000        0.4        388

== s = s . ("a" . "b")  (right-associated; misses the in-place append) ==
         n         ms     rss_KB
      2000        0.3        388
      4000        0.4        388
      8000        0.5        512
     16000        1.1       1152
    320000       11.1      30824

== t = copy(s, j, j + 64) in a loop vs n (expect flat rss) ==
         n         ms     rss_KB
    250000        3.5        388
    500000        7.0        388
   1000000       14.2        388
   2000000       27.3        388
   4000000       54.8        388
```

## The machine, and which compilers these ratios are against

"word is 1.2x C" isn't a claim until it says which C. This is what
`bench.sh` recorded about its own run, written next to `results.csv` as it
measured, so it describes the machine these numbers came from and not
whichever machine rendered the page.

```
measured    2026-12-16 20:51 UTC
revision    bc99a65
machine     GitHub Actions `Linux/X64` (a shared runner)
cpu         Intel(R) Xeon(R) 6973P-C (4 cores)
kernel      Linux 7.0.0-1020-azure
reps        10 per benchmark per language

gcc         gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0
g++         g++ (Ubuntu 15.2.0-16ubuntu1) 15.2.0
rustc       rustc 1.100.1 (20ddd0171 2026-11-25)
go          go version go1.26.11 linux/amd64
python3     Python 3.14.4
node        v24.22.3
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
