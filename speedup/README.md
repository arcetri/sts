## Manyfolds Speeding Up

The speedup branch computes **24x** (raw estimation) faster on average for the full testsuite

- Output **identical** for `result.txt` and `*/stats.txt` by [dolists.sh](../dolists.sh) `diff` check
- Output **identical** for `finalAnalysisReport.txt` by command line `-Ov0` arguments

| testlog   | type         | real          | user          | sys           | faster  |
| --------- | ------------ | ------------- | ------------- | ------------- |:-------:|
| `lbr/001` | `n: 128 t:8` | ` 0m 53.774s` | ` 6m 57.553s` | ` 0m  0.279s` | |
| `raf/001` | `n: 128 t:8` | ` 0m  2.315s` | ` 0m 15.609s` | ` 0m  0.131s` | `23.23` |
| `raf/003` | `n: 128 t:8` | ` 0m  2.412s` | ` 0m 17.819s` | ` 0m  0.145s` | **nofix** |
| `raf/005` | `n: 128 t:8` | ` 0m  2.287s` | ` 0m 16.548s` | ` 0m  0.118s` | *memalign* |
| `lbr/002` | `n:1024 t:8` | ` 7m 51.274s` | `61m 18.633s` | ` 0m  1.204s` | |
| `raf/002` | `n:1024 t:8` | ` 0m 19.837s` | ` 2m 30.117s` | ` 0m  0.247s` | `23.76` |
| `raf/004` | `n:1024 t:8` | ` 0m 18.847s` | ` 2m 22.487s` | ` 0m  0.241s` | **nofix** |
| `raf/004` | `n:1024 t:8` | ` 0m 20.560s` | ` 2m 35.907s` | ` 0m  0.228s` | *memalign* |
- STS: all 15-tests active in the standard mix for NIST check
- CPU: `Intel(R) Core(TM) i5-8365U CPU @ 1.60GHz` (4c, 8t)
- System settings: `pwr`: balanced, `fan`: 7-auto, `pwr`: on-line
- **nofix**: runs without calculation ([a4e7f0a](https://github.com/robang74/nist-sts-ng/commit/a4e7f0a437940a03c41e937f936994e022fe9971)) corrective patch

---

### Optimisation concept

The main idea behind this work is what have been done on github by

- [AndreiBalan-dev/NIST-Statistical-Test-Suite/tree/speed-up-assess](https://github.com/AndreiBalan-dev/NIST-Statistical-Test-Suite/tree/speed-up-assess)

The optimization principle has been transferred with the support of ChatGPT which artifacts have been saved in `speedup` folder for each of the six phases.

---

### Performance increase

> [!NOTE]
> 
> About the number of threads, note that they are N workers plus the parent that is in charge of preparing the jobs queue.

A single confrontation on a single system is merely indicative and cannot be taken as a conclusion of the speedup achievement. On the other hand, a **24x** speedup cannot be overlooked, either.

* `8x`: `530.8 / 29.83` = **`17.8x`** (`real`), `4057.6 / 171.70` = **`23.6x`** (`user`)
* `1x`: `183.3 / 9.704` = **`18.9x`** (`real`), ` 183.1 /   9.72` = **`18.9x`** (`user`) 

Moreover, it has been speedup by another `7.64 / 5.76 = 1.33x` by achieving a more effective CPU allocation on computational workload, while the I/O workload appears negligible in all the cases.

The manyfolds performance increase revealed a second order bottleneck: the workers management. Although it is related to reading data, it is not about I/O but about threads mutually blocking during the read. Which is necessary when reading from `stdin`, not when reading from a seekable file that can be accessed concurrently.

---

### Test base

The `$n` has been set on `128` (short) or `1000` (long) while the `$t` on `1` (single) or `8` (multi) threads. The pairing is, obviously, short single-thread and long multi-thread.

```sh
roberto@x280[8]:~/robang74/nist-sts-ng$
time ./sts -v 1 -I 10 -s -i $n -T $t -S 1048576 -F r
  -w testbase ~/robang74/uchaosys/kdev/data32.bin.01
```

All the tests below have been conducted in power-saving mode and fan-level auto-standard settings, apart those related to `memalign` branch.

---

### SPEEDUP

* ratio `real` vs iterations: ` 29.83` ms (`-T8`), `70.89` ms (`-T1`), `2.38x`
* ratio `user` vs iterations: `171.70` ms (`-T8`), `70.43` ms (`-T1`), `2.44x`

#### 8x multi-thread

* ratio `user / real` is `171.704 / 29.826` = **5.76**
* expected max effectiveness: 6 threads on 8 cores

```console
Testing data from file:
    /home/roberto/robang74/uchaosys/kdev/data32.bin.01
Start of init phase
End of init phase

Start of iterate phase
Completed iteration   1 of 1000 at 2026-11-27 16:57:49
Completed iteration  11 of 1000 at 2026-11-27 16:57:49
Completed iteration  21 of 1000 at 2026-11-27 16:57:50
Completed iteration  31 of 1000 at 2026-11-27 16:57:50
Completed iteration  41 of 1000 at 2026-11-27 16:57:50
...
Completed iteration 991 of 1000 at 2026-11-27 16:58:18
...
Execution completed!
Check the result.txt file for the results

real  0m 29.826s
user  2m 51.704s
sys   0m  0.279s
```

#### Single-thread

* ratio `user / real` is `9.015 / 9.074` = **99.35%**
* entirely computational with a minimal I/O workload

```console
Testing data from file:
    /home/roberto/robang74/uchaosys/kdev/data32.bin.01
Start of init phase
End of init phase

Start of iterate phase
Completed iteration   1 of 128 at 2026-11-27 17:05:29
Completed iteration  11 of 128 at 2026-11-27 17:05:29
Completed iteration  21 of 128 at 2026-11-27 17:05:30
Completed iteration  31 of 128 at 2026-11-27 17:05:31
Completed iteration  41 of 128 at 2026-11-27 17:05:31
...
Completed iteration 121 of 128 at 2026-11-27 17:05:37
...
Execution completed!
Check the result.txt file for the results

real  0m 9.074s
user  0m 9.015s
sys   0m 0.036s
```

---

### ORIGINAL

* ratio `real` vs iterations: ` 530.8` ms (`-T8`), `1666.1` ms (`-T1`), `3.14x`
* ratio `user` vs iterations: `4057.6` ms (`-T8`), `1664.8` ms (`-T1`), `0.41x`

#### 8x multi-thread

* ratio `user / real` is `4057.6 / 530.80` = **7.64**
* expected max effectiveness: 8 threads on 8 cores

```console
Testing data from file:
    /home/roberto/robang74/uchaosys/kdev/data32.bin.01
Start of init phase
End of init phase

Start of iterate phase
Completed iteration   1 of 1000 at 2026-11-27 11:42:53
Completed iteration  11 of 1000 at 2026-11-27 11:42:56
Completed iteration  21 of 1000 at 2026-11-27 11:42:58
Completed iteration  31 of 1000 at 2026-11-27 11:43:02
Completed iteration  41 of 1000 at 2026-11-27 11:43:10
...
Completed iteration 991 of 1000 at 2026-11-27 11:51:37
End of iterate phase
...
Execution completed!
Check the result.txt file for the results

real   8m 50.809s
user  67m 37.590s
sys    0m  3.246s
```

#### Single-thread

* ratio `user / real` is `183.1 / 183.3` = **99.91%**
* totally computational with a negligible I/O workload

```console
Testing data from file:
    /home/roberto/robang74/uchaosys/kdev/data32.bin.01
Start of init phase
End of init phase

Start of iterate phase
Completed iteration   1 of 128 at 2026-11-27 17:06:26
Completed iteration  11 of 128 at 2026-11-27 17:06:40
Completed iteration  21 of 128 at 2026-11-27 17:06:55
Completed iteration  31 of 128 at 2026-11-27 17:07:11
Completed iteration  41 of 128 at 2026-11-27 17:07:28
...
Completed iteration 121 of 128 at 2026-11-27 17:09:46
...
Execution completed!
Check the result.txt file for the results

real  3m 33.267s
user  3m 33.100s
sys   0m  0.093s
```

---

### WORKLOAD

On mobile CPUs the thermal throttling has a relevant impact on sustained computational workload performance, clearly.

* ratio warm / cold on `real` is `27.591 / 22.940` = **1.20** slower 
* ratio warm / cold on `user` is `210.40 / 173.12` = **1.22** slower 

While a better workload balancing in terms of completely independent access to the input by `pread()` restored the computational effectiveness to a value nearly the cores engaged.

* ratio `user / real` is `173.12 / 22.940` = **7.55** (cold)
* ratio `user / real` is `210.40 / 27.591` = **7.63** (warm)

This kind of I/O optimization has a little effect when data comes from `stdin`, but the standard input I/O can be heavily cached by the kernel and by the application, both.

#### Cold-CPU start

```console
Testing data from file:
    /home/roberto/robang74/uchaosys/kdev/data32.bin.01
...
Start of iterate phase
Completed iteration   1 of 1000 at 2026-11-28 11:07:36
Completed iteration  11 of 1000 at 2026-11-28 11:07:36
Completed iteration  21 of 1000 at 2026-11-28 11:07:36
Completed iteration  31 of 1000 at 2026-11-28 11:07:36
Completed iteration  41 of 1000 at 2026-11-28 11:07:36
...
Completed iteration 991 of 1000 at 2026-11-28 11:07:59
...
Execution completed!
Check the result.txt file for the results

real  0m 22.940s
user  2m 53.115s
sys   0m  0.356s
```

#### Warn-CPU start

```console
Testing data from file:
    /home/roberto/robang74/uchaosys/kdev/data32.bin.01
...
Start of iterate phase
Completed iteration   1 of 1000 at 2026-11-28 11:08:03
Completed iteration  11 of 1000 at 2026-11-28 11:08:03
Completed iteration  21 of 1000 at 2026-11-28 11:08:03
Completed iteration  31 of 1000 at 2026-11-28 11:08:03
Completed iteration  41 of 1000 at 2026-11-28 11:08:03
...
Completed iteration 991 of 1000 at 2026-11-28 11:08:31
...
Execution completed!
Check the result.txt file for the results

real  0m 27.591s
user  3m 30.401s
sys   0m  0.387s
```

---

### STDIN I/O

The mere use of `read()` instead `fgetc()` a 20% (circa)

#### 64KiB read()

```console
Testing data from file: -
  test data will be read from standard input (stdin)
...
Completed iteration   1 of 1000 at 2026-11-28 13:04:16
Completed iteration  11 of 1000 at 2026-11-28 13:04:16
Completed iteration  21 of 1000 at 2026-11-28 13:04:16
Completed iteration  31 of 1000 at 2026-11-28 13:04:16
Completed iteration  41 of 1000 at 2026-11-28 13:04:17
...
Completed iteration 991 of 1000 at 2026-11-28 13:04:42
...
Execution completed!
Check the result.txt file for the results
real   26.76
user  169.95
sys     0.28
```

#### 1 MiB read()

```console
real   27.61
user  173.43
sys     0.28
```

#### 512B read()

```console
real   27.70
user  174.92
sys     0.52
```

#### 1-byte fgetc()

```console
real   31.37
user  174.36
sys     0.39
```

---

### MEMALIGN

The memory alignement provides no observable performance improvement when the CPU (a mobile i5-8635U) is cooled down and set on balance mode (or full power mode):

```console
# aligned
real  0m 19.453s
user  2m 27.705s
sys   0m  0.247s

# vanilla
real	0m 19.297s
user	2m 24.099s
sys   0m  0.356s
```

By contrast, the memory alignment seems to warm-up the CPU a lot more when it set on power-saving  mode and the fan tends to start very late. Wich triggers the thermal-throttle bottle-neck:

```console
# aligned
real  0m 24.367s
user  3m  2.609s
sys   0m  0.734s

# vanilla
real  0m 22.812s
user  2m 51.793s
sys   0m  0.294s
```

Despite the memory alignement isn't complete because static structures have been left behind (if any, yet to check) the overall effect seems a higher data-bus pressure.

This indicates that on high-end workstation and server, it can make a sort of difference also in terms of performance but it tends to be performance-antagonist on laptops.

