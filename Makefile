# Makefile -- Build script for calculator parser.
#
# Date      : Mon Dec  7 13:00:18 EET 2026
# Author    : Luis Colorado <luiscoloradourcola@gmail.com>
# Copyright : (C) 2026 Luis Colorado.   All rights reserved.
# License   : BSD v3
#
# Redistribution and use in source and binary forms, with or
# without modification, are permitted provided that the following
# conditions are met:
#
# 1. Redistributions of source code must retain the above copyright
#    notice, this list of conditions and the following disclaimer.
# 2. Redistributions in binary form must reproduce the above
#    copyright notice, this list of conditions and the following
#    disclaimer in the documentation and/or other materials
#    provided with the distribution.
# 3. The names of the authors may not be used to endorse or promote
#    products derived from this software without specific prior
#    written permission.
#
# THIS SOFTWARE IS PROVIDED BY THE AUTHOR AND CONTRIBUTORS ``AS
# IS'' AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
# LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS
# FOR A PARTICULAR PURPOSE ARE DISCLAIMED.  IN NO EVENT SHALL THE
# AUTHOR OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT,
# INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
# (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
# OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
# INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY,
# WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING
# NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF
# THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
#

YFLAGS    = -H $*.tab.h -o $@ -v
LFLAGS    = -o$@

RM       ?= rm -f
GZIP     ?= gzip -v

OS	     != uname -o

OWN-FreeBSD   ?= root
GRP-FreeBSD   ?= wheel
OWN-GNU/Linux ?= bin
GRP-GNU/Linux ?= bin

OWN           ?= -o $(OWN-$(OS))
GRP           ?= -g $(GRP-$(OS))

IFLAGS        ?= $(OWN) $(GRP)

targets   = calc calc.1.gz
toclean  += $(targets)

calc_objs = calc.o exprp.o exprs.o
calc_srcs = $(calc_objs:.o=.c)
toclean += $(calc_objs) exprp.tab.h exprp.c exprs.c exprp.output

prefix                  ?= /usr/local
exec_prefix             ?= $(prefix)
bindir                  ?= $(prefix)/bin
datarootdir             ?= $(prefix)/share
mandir                  ?= $(datarootdir)/man
man1dir                 ?= $(mandir)/man1

.PHONY: clean install

all: $(targets)
	@echo "Built on $$(LANG=C date)" | tee $@
toclean  += all

clean:
	$(RM) $(toclean)

toinstall               ?= $(bindir)/calc \
                           $(man1dir)/calc.1.gz

install: $(toinstall)
uninstall:
	-$(RM) $(toinstall)

calc: $(calc_objs)
	$(CC) $(LDFLAGS) $($@_ldfl) $($@_objs) $($@_libs) $(LIBS) -o $@

.SUFFIXES: .1.gz .1

.y.c:
	$(YACC) $(YFLAGS) $<

.l.c:
	$(LEX) $(LFLAGS) $<

.1.1.gz:
	$(GZIP) < $< > $@

.depend: $(calc_srcs)
	$(CC) $(CFLAGS) -MM $(calc_srcs) >$@

$(calc_objs): .depend

$(bindir)/calc: calc
	-$(INSTALL) $(IFLAGS) -m 755 calc $@

$(man1dir)/calc.1.gz: calc.1.gz
	-$(INSTALL) $(IFLAGS) -m 644 calc.1.gz $@


