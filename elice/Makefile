DESTDIR=
prefix=/usr/local
bindir=$(prefix)/bin
mandir=$(prefix)/share/man
docdir=$(prefix)/share/doc
libdir=$(prefix)/share/elice
rubydir=$(libdir)/ruby
# Copyright-related files to install. Distributions will want to override
# this if they have their own ways to communicate such information.
LICENSING=COPYING GPL-2

DEBUG=
LIBRARY=link.yaml random.yaml strings.yaml files.yaml graphics.yaml input.yaml general.yaml sound.yaml sort.yaml time.yaml math.yaml network.yaml linkedlists.yaml memory.yaml console.yaml
RUNTIMEFILES=runtime/unpack.c runtime/pack.c runtime/font.c runtime/linedraw.c runtime/array.cc runtime/listsort.c
CLIBRARY=${LIBRARY:%=runtime/%}
CFLAGS=-g

all: build

ruby/elice.tab.rb: elice.y
	racc $(DEBUG) -v --embedded --line-convert-all elice.y -o $@

# The rm && false sequence is to clean up the target file
# in case of error (since it will likely be a 0-byte file)
# while still returning an error status from the whole command
ruby/builtins.rb: genbuiltins.rb $(CLIBRARY) $(RUNTIMEFILES)
	ruby genbuiltins.rb $(CLIBRARY) >$@ || (rm $@ && false)

runtime/font.c: Vera.ttf bin2c.rb
	ruby bin2c.rb --name fontbits --license Vera.license Vera.ttf >$@ || (rm $@ && false)

build: ruby/builtins.rb ruby/elice.tab.rb runtime/font.c

clean:
	rm -f elice.output ruby/elice.tab.rb ruby/builtins.rb runtime/font.c
	rm -rf testout

distclean: clean

check: build
	@./runtests.sh

install: install-elice install-runtime install-modules install-manpage install-licensing install-changelog

install-elice: build
	install -d $(DESTDIR)$(bindir)
	sed -e s:%LIBDIR%:$(libdir): <elice >elice.munged
	install -m 755 elice.munged $(DESTDIR)$(bindir)/elice
	rm -f elice.munged
	install -d $(DESTDIR)$(rubydir)
	install -m 644 ruby/*.rb $(DESTDIR)$(rubydir)

install-runtime: build
	install -d $(DESTDIR)$(libdir)
	install -m 644 prelude.pb $(DESTDIR)$(libdir)
	install -d $(DESTDIR)$(libdir)/runtime
	install -m 644 $(RUNTIMEFILES) $(DESTDIR)$(libdir)/runtime

install-modules:
	install -d $(DESTDIR)$(libdir)/modules
	#for mod in modules/*; do install -d $(DESTDIR)$(libdir)/$$mod; done
	#for mod in modules/*; do install -m 644 $$mod/* $(DESTDIR)$(libdir)/$$mod; done
	install -d $(DESTDIR)$(libdir)/extra-modules

install-manpage:
	install -d $(DESTDIR)$(mandir)/man1
	install -m 644 elice.1 $(DESTDIR)$(mandir)/man1
	gzip -f -9 $(DESTDIR)$(mandir)/man1/elice.1

install-licensing:
	install -d $(DESTDIR)$(docdir)/elice
	install -m 644 COPYING GPL-2 $(DESTDIR)$(docdir)/elice

install-changelog:
	install -d $(DESTDIR)$(docdir)/elice
	install -m 644 NEWS $(DESTDIR)$(docdir)/elice

.PHONY: build clean check install
