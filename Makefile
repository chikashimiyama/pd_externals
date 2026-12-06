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

PDLIBBUILDER_DIR = ../pd-lib-builder
include $(PDLIBBUILDER_DIR)/Makefile.pdlibbuilder

endif
