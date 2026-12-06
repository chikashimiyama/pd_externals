# Makefile for pd_externals, using pd-lib-builder
# (https://github.com/pure-data/pd-lib-builder, included as a git submodule).
#
# Sources live in src/, help patches in bin/. Compiled externals are written
# to bin/ so Pd finds each help patch next to its external.
#
# Usage (from the repository root):
#   make                       build all externals into bin/
#   make clean                 remove build products
#   make install               install into Pd's default externals folder
#   make PDINCLUDEDIR=/abs/path/to/pd/src           use a specific Pd's headers
#   make PDDIR=/abs/path/to/pd  (Windows) Pd folder containing src/ and bin/pd.dll
#   make WERROR=1              treat compiler warnings as errors
#
# Pass absolute paths: the actual build runs inside bin/.

ifneq ($(notdir $(CURDIR)),bin)

# --- invoked from the repository root: rerun this Makefile inside bin/ -------

.DEFAULT_GOAL := all
.PHONY: all clean install vars allvars help

all clean install vars allvars help:
	$(MAKE) -C bin -f ../Makefile $@

else

# --- invoked inside bin/: pd-lib-builder project definition -----------------

lib.name = pd_externals

class.sources = $(sort $(wildcard ../src/*.c))

datafiles = $(wildcard *.pd *.wav) ../license.txt

# Apple Silicon requires macOS 11 or later as the deployment target.
ifeq ($(shell uname -s), Darwin)
  cflags += -mmacosx-version-min=11.0
endif

# Casting a constructor to t_newmethod in class_new() is the standard Pd API
# idiom, so silence that warning (clang and gcc name it differently).
# pd-lib-builder places its own warn.flags after cflags, so take them over
# with 'override' (same defaults as pd-lib-builder plus the suppression).
override warn.flags = -Wall -Wextra -Wshadow -Winline -Wstrict-aliasing
ifneq ($(findstring clang, $(shell $(CC) --version)),)
  override warn.flags += -Wno-cast-function-type-mismatch
else
  override warn.flags += -Wno-cast-function-type
endif

# 'make WERROR=1' treats compiler warnings as errors (used in CI).
ifdef WERROR
  cflags += -Werror
endif

PDLIBBUILDER_DIR = ../pd-lib-builder
include $(PDLIBBUILDER_DIR)/Makefile.pdlibbuilder

endif
