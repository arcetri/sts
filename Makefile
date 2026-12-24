#!/usr/bin/env make
#
# sts - Stastical Test Suite

# This code has been heavily modified by the following people:
#
# 	Landon Curt Noll
# 	Tom Gilgan
# 	Riccardo Paccagnella
# 	Roberto A. Foglietta
#
# See the README.md and the initial comment in sts.c for more information.
#
# WE (THOSE LISTED ABOVE WHO HEAVILY MODIFIED THIS CODE) DISCLAIM ALL
# WARRANTIES WITH REGARD TO THIS SOFTWARE, INCLUDING ALL IMPLIED WARRANTIES
# OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL WE (THOSE LISTED ABOVE
# WHO HEAVILY MODIFIED THIS CODE) BE LIABLE FOR ANY SPECIAL, INDIRECT OR
# CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS OF
# USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT, NEGLIGENCE OR
# OTHER TORTIOUS ACTION, ARISING OUT OF OR IN CONNECTION WITH THE USE OR
# PERFORMANCE OF THIS SOFTWARE.
#
# chongo (Landon Curt Noll, http://www.isthe.com/chongo/index.html) /\oo/\
#
# Share and enjoy! :-)

SHELL= bash
#
FILE= file
LN= ln
MAKE= make
NPRC= $(shell nproc)
RM= rm

# HomeBrew on macOS overrides (or lack of override is not found)
#
ifeq ($(homebrew_fftw),)
homebrew_fftw=$(shell echo $$(brew --cellar fftw 2>/dev/null)/$$(brew list --versions fftw 2>/dev/null| tr ' ' '\n' | tail -1))
endif
# if the above fails, it will set to /, so we turn / into empty string
ifeq ($(homebrew_fftw),/)
homebrew_fftw=
endif

ifeq ($(homebrew_fftw),)
LIBS= -L/usr/local/lib -lfftw3 -pthread -lm
LOC_INC= -I /usr/include -I /usr/global/include -I /usr/local/include
else
LIBS= -L${homebrew_fftw}/lib -lfftw3 -pthread -lm
LOC_INC= -I /usr/include -I ${homebrew_fftw}/include
endif

# make variables we pass down to override make variables set in the lower level makefile
#
PASSDOWN_VARS= LIBS='${LIBS}' homebrew_fftw='${homebrew_fftw}' LOC_INC='${LOC_INC}'

SRC= src
SRCMAKE= ${MAKE} -C ${SRC} -j ${NPRC}

.PHONY: all fallback sts-static

# default rules, fallback dynamic linking
#
all:
	@${MAKE} sts-static || { rm -f sts sts-static; ${MAKE} fallback; }

fallback:
	@echo
	@echo "========================================================"
	@echo "WARNING: static linking unavailable, dynamic as fallback"
	@echo "========================================================"
	@echo
	@${MAKE} sts

sts-static:
	${MAKE} EXTRA_CFLAGS="-static" EXTRA_LDFLAGS="-static" sts
	${LN} -sf sts sts-static
	${FILE} $@

# debug_make allows you to deterlime how HomeBrew (or lack) impacts compilation
#
debug_make:
	@echo DEBUG: top level makefile debug:
	@echo
	@echo DEBUG: SHELL: ${SHELL}
	@echo DEBUG: MAKE: ${MAKE}
	@echo DEBUG: NPRC: ${NPRC}
	@echo DEBUG: homebrew_fftw: ${homebrew_fftw}
	@echo DEBUG: PASSDOWN_VARS: ${PASSDOWN_VARS}
	@echo DEBUG: EXTRA_CFLAGS: ${EXTRA_CFLAGS}
	@echo DEBUG: EXTRA_LDLAGS: ${EXTRA_LDLAGS}
	@echo DEBUG: LEGACY_LIBS: ${LEGACY_LIBS}
	@echo DEBUG: LIBS: ${LIBS}
	@echo DEBUG: OPT: ${OPT}
	@echo DEBUG: LOC_INC: ${LOC_INC}
	@echo DEBUG: CFLAGS: ${CFLAGS}
	@echo DEBUG: SRCMAKE: ${SRCMAKE}
	@echo
	@echo DEBUG: calling lower level makefile debug:
	@echo
	${SRCMAKE} $@ ${PASSDOWN_VARS}
	@echo
	@echo DEBUG: end of top level makefile debug

legacy:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

sts:
	${SRCMAKE} ../sts ${PASSDOWN_VARS}
	${FILE} $@

sts_legacy_fft: ${SRC}/sts_legacy_fft
	${SRCMAKE} ../sts_legacy_fft ${PASSDOWN_VARS}
	${FILE} $@

${SRC}/sts:
	${SRCMAKE} all ${PASSDOWN_VARS}

${SRC}/sts_legacy_fft:
	${SRCMAKE} sts_legacy_fft ${PASSDOWN_VARS}

# utility rules
#
clean:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

clobber:
	${SRCMAKE} $@ ${PASSDOWN_VARS}
	${RM} -f sts sts-static sts_legacy_fft

tags:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

ctags:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

picky:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

indent:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

valgrind:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

valgrindeach:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

minivalgrind:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

osxtest:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

mimiosxtest:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

rebuild:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

depend:
	${SRCMAKE} $@ ${PASSDOWN_VARS}

install: all
	${SRCMAKE} $@ ${PASSDOWN_VARS}
