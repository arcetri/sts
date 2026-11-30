## Discrete FFT artifacts issue

Abstract (because "spoiler" isn't professional;)

The argument about auto-tuning the parameters is simple: 16384 is a clean,
reproducible, binary-aligned choice that satisfies NIST's constraints, whereas
10486 is merely the smallest integer satisfying those constraints. The two are
not equivalent in terms of introducing discrete FFT artifacts. In fact, in this
case below the "bad one" stays 1.26 standard deviations from the the "good one".

- 99 auto-tuned result (M = 10486 --> N = 99): 1013 / 1024 = 98.93%
- A clean result by N = 64 or N = 2: between 1017 and 1019 / 1024
- The distance of 4 over 1024 between observable is 1.26 sigmas

---

First step identify the source of the warning and work-around it:

```
+:git-shell:wrnfix:nist-sts-ng> sw
commit 314c025b33ccf73a30d4aec4465d60f742794e24 (HEAD -> wrnfix)
Author: Roberto A. Foglietta <roberto.foglietta@gmail.com>
Date:   Mon Nov 30 20:21:06 2026 +0100

    src/tests/blockFrequency.c: short coming -P1= !auto-tuning, fix
    
    The nist-sts-ng suffers from a short coming about -P 1= !auto-tuning
    
    roberto@x280[1]:~/robang74/nist-sts-ng$
    time ./sts -I 128 -i $[16*1024] -S $[16*1024*1024] -P 1=16384 \
        -t 2 -T 8 -O -w t/0 ~/robang74/uchaosys/kdev/data.bin
    
    Warning: BlockFrequency_init: disabling test BlockFrequency[2]:
        requires block length(M): 16384 > 0.010000 * n, and here n = 16777216
    
    roberto@x280[1]:~/robang74/nist-sts-ng$
    time ./sts -I 128 -i $[16*1024] -S $[16*1024*1024] -P 1=$[16*16*1024] \
        -t 2 -T 8 -O -w t/0 ~/robang74/uchaosys/kdev/data.bin
    
    It drops the test when it would instead present a warning and recalculate
    the block size in terms of the 1/2 of the -S' value as suggested by NIST.
    
    Choosing M = n/2 would also satisfy the NIST conditions, producing
    two blocks, but it is unnecessarily restrictive. The minimum compliant
    value retains 99 blocks and more of the test' statistical resolution.
    
    (crf.: SP 800-22 Rev. 1a, section 2.2.7)
    
    Signed-off-by: Roberto A. Foglietta <roberto.foglietta@gmail.com>
```

After having worked around the block length(M) warning in favour of an auto-tunig
based on the minimum value acceptable (instead of the NIST suggestion 1/2 -S' length) 
the problem of letting the application choosing the value emerged.

```
roberto@x280[1]:~/robang74/nist-sts-ng$
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=1024 \
  -T 8 -O -w t/0 ~/robang74/uchaosys/kdev/data.bin

Warning: BlockFrequency_init: adjusting block length(M)
  from 1024 to 10486 for bitcount(n): 1048576 (N=99)

roberto@x280[1]:~/robang74/nist-sts-ng$ 
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=$[16*1024] \
  -T 8 -O -w t/1 ~/robang74/uchaosys/kdev/data.bin

roberto@x280[1]:~/robang74/nist-sts-ng$ diff t/0 t/1

diff t/0/finalAnalysisReport.txt t/1/finalAnalysisReport.txt
8c8
< 110  81 119  93 100  99 123 102  93 104  0.129883   1013/1024   BlockFrequency
---
> 107 107  81  99 126 103 103  88 105 105  0.181479   1017/1024   BlockFrequency

roberto@x280[1]:~/robang74/nist-sts-ng$
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=10486 \
  -T 8 -O -w t/1 ~/robang74/uchaosys/kdev/data.bin

roberto@x280[1]:~/robang74/nist-sts-ng$ diff t/0 t/1

roberto@x280[1]:~/robang74/nist-sts-ng$ cat t/1/finalAnalysisReport.txt

  ------------------------------------------------------------------------------
  RESULTS FOR THE UNIFORMITY OF P-VALUES AND THE PROPORTION OF PASSING SEQUENCES
  ------------------------------------------------------------------------------
     generator is </home/roberto/robang74/uchaosys/kdev/data.bin>
  ------------------------------------------------------------------------------
   C1  C2  C3  C4  C5  C6  C7  C8  C9 C10  P-VALUE  PROPORTION  STATISTICAL TEST
  ------------------------------------------------------------------------------
  110  81 119  93 100  99 123 102  93 104  0.129883   1013/1024   BlockFrequency
```

We can see here the "issue" behind the choice of giving up the auto-tuning values.

An arbitrary value mess-up the calculation drifting something as good as 99.31% 
to something mediocre as 98.92% while a value 1/2 or 1/4 of -S' would have been
worked much better. More in general, a 1/n integer fraction is fine or a 2^n is
fine, but not 99 from the NIST paper because 64 would have been better choice.

Possibly the constants have been choosen in the same discrete FFT implementation
blind way. So there are a lot of "100" which are 99+1 (IMHO) but they would have
been 128 (or a number that makes the 128 be a CMD). Trying using 64.

```
roberto@x280[1]:~/robang74/nist-sts-ng$
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=1024 \
  -T 8 -O -w t/0 ~/robang74/uchaosys/kdev/data.bin
Warning: BlockFrequency_init: adjusting block length(M)
  from 1024 to 16385 for bitcount(n): 1048576 (N=63)

roberto@x280[1]:~/robang74/nist-sts-ng$
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=$[512*1024] \
  -T 8 -O -w t/1 ~/robang74/uchaosys/kdev/data.bin

roberto@x280[1]:~/robang74/nist-sts-ng$ diff t/0 t/1
diff t/0/finalAnalysisReport.txt t/1/finalAnalysisReport.txt
8c8
< 110  99  85  94 123  92 119 101  95 106  0.167437   1016/1024   BlockFrequency
---
>  93 103 107 124  99 114 105  79 114  86  0.058795   1018/1024   BlockFrequency

roberto@x280[1]:~/robang74/nist-sts-ng$
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=$[1024*1024] \
  -T 8 -O -w t/1 ~/robang74/uchaosys/kdev/data.bin

roberto@x280[1]:~/robang74/nist-sts-ng$ diff t/0 t/1
diff t/0/finalAnalysisReport.txt t/1/finalAnalysisReport.txt
8c8
< 110  99  85  94 123  92 119 101  95 106  0.167437   1016/1024   BlockFrequency
---
>  97 104 119 121  81  80 112  85 112 113  0.010217   1019/1024   BlockFrequency
```

To discover what is well-know in discrete FFT domain: 1/2 is the best compromise
between computational reliability (minimum artifacts) and memory consumption.

```
roberto@x280[1]:~/robang74/nist-sts-ng$
./sts -t 2 -i $[1024] -S $[1024*1024] -P 1=1024
  -T 8 -O -w t/0 ~/robang74/uchaosys/kdev/data.bin
Warning: BlockFrequency_init: adjusting block length(M)
  from 1024 to 524289 for bitcount(n): 

roberto@x280[1]:~/robang74/nist-sts-ng$ diff t/0 t/1
diff t/0/finalAnalysisReport.txt t/1/finalAnalysisReport.txt
8c8
< 105  99 106 104 115  99 108 107  87  94  0.787617   1018/1024   BlockFrequency
---
>  97 104 119 121  81  80 112  85 112 113  0.010217   1019/1024   BlockFrequency
```

The difference between 1013 / 1024 (98.92%) and 1019 / 1024 (99.51%) is huge
compared to the difference between 1018 / 1024 (99.41%) and 1019 /1024 (99.51%)
especially when it makes the difference between passing a test or not.

A good choice of parameters versus an unlucky one can destroy the credibility
of the same identical random number generator. Unsurprisingly, considering that
those who are facing the hard challenge to validate an RNG against NIST STS are
also supposed to be able to understand how the evaluating engine works under the
hood, not just the "magic constants" of hashing or testing.

Finally, RAM shouldn't be a serious problem for those are going to certify a RNG
even by evaluationg a massive amount of data because the suitable hardware can
be easily rented on the cloud, nowadays. Parametrics "magic", otherwise.

