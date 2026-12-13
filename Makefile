# Makefile for algic_ibus module distribution pipeline
VERSION     ?= 1.0.0
PREFIX      ?= /usr
BINDIR      ?= $(PREFIX)/bin
DATADIR     ?= $(PREFIX)/share
TABLEDIR    ?= $(DATADIR)/ibus-table/tables
XKBDIR      ?= $(DATADIR)/X11/xkb
ALGICDIR    ?= $(DATADIR)/algic_ibus
SKEL_XKB    ?= /etc/skel/.config/xkb
DESTDIR     ?=

SRC_TXT     := algic_keys.txt
SRC_RC      := _inputrc.in
BUILD_DIR   := build_out

XKB_SYMBOLS := $(wildcard xkb/symbols/*)
XKB_FRAGS   := $(wildcard xkb/rules/evdev.xml.*)
FRAGMENT_PY := xkb/do-fragment.py
PICKER_SH   := xkb/xkb-algic.sh

.PHONY: all split install install-xkb install-skel clean

all: split

split:
	@echo "[+] Splitting and compiling engines for Version $(VERSION)..."
	python3 split_algic.py "$(SRC_TXT)" "$(SRC_RC)" "$(BUILD_DIR)" "$(VERSION)"

install: all install-xkb
	@echo "[+] Staging compiled IBus tables and Readline overlays..."
	install -d "$(DESTDIR)$(TABLEDIR)" "$(DESTDIR)$(ALGICDIR)/inputrc"
	@if ls $(BUILD_DIR)/*.db >/dev/null 2>&1; then \
		install -m 0644 $(BUILD_DIR)/*.db "$(DESTDIR)$(TABLEDIR)/"; \
	fi
	@if ls $(BUILD_DIR)/inputrc.* >/dev/null 2>&1; then \
		install -m 0644 $(BUILD_DIR)/inputrc.* "$(DESTDIR)$(ALGICDIR)/inputrc/"; \
	fi

install-xkb:
	@echo "[+] Installing XKB symbols, XML fragments, and user picker menu..."
	install -d "$(DESTDIR)$(XKBDIR)/symbols" \
	           "$(DESTDIR)$(XKBDIR)/rules" \
	           "$(DESTDIR)$(ALGICDIR)/xkb/symbols" \
	           "$(DESTDIR)$(ALGICDIR)/xkb/rules" \
	           "$(DESTDIR)$(BINDIR)"
	# Install symbols to system XKB & shared staging dir (for user skeleton copies)
	install -m 0644 $(XKB_SYMBOLS) "$(DESTDIR)$(XKBDIR)/symbols/"
	install -m 0644 $(XKB_SYMBOLS) "$(DESTDIR)$(ALGICDIR)/xkb/symbols/"
	install -m 0644 $(XKB_FRAGS)   "$(DESTDIR)$(ALGICDIR)/xkb/rules/"
	install -m 0755 $(FRAGMENT_PY) "$(DESTDIR)$(ALGICDIR)/xkb/do-fragment.py"
	install -m 0755 $(PICKER_SH)   "$(DESTDIR)$(ALGICDIR)/xkb/xkb-algic.sh"
	# Expose user picker command in PATH
	ln -sf "$(DATADIR)/algic_ibus/xkb/xkb-algic.sh" "$(DESTDIR)$(BINDIR)/xkb-algic"
	# Merge XML fragments if target evdev.xml exists (skip when staging into an empty DESTDIR)
	@if [ -f "$(DESTDIR)$(XKBDIR)/rules/evdev.xml" ] && [ -n "$(XKB_FRAGS)" ]; then \
		python3 "$(FRAGMENT_PY)" "$(DESTDIR)$(XKBDIR)/rules/evdev.xml" $(XKB_FRAGS); \
	fi

install-skel:
	@echo "[+] Provisioning $(DESTDIR)$(SKEL_XKB) for new users..."
	install -d "$(DESTDIR)$(SKEL_XKB)/symbols" "$(DESTDIR)$(SKEL_XKB)/rules"
	install -m 0644 $(XKB_SYMBOLS) "$(DESTDIR)$(SKEL_XKB)/symbols/"
	printf '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE xkbConfigRegistry SYSTEM "xkb.dtd">\n<xkbConfigRegistry version="1.1">\n  <layoutList>\n  </layoutList>\n</xkbConfigRegistry>\n' > "$(DESTDIR)$(SKEL_XKB)/rules/evdev.xml"
	@if [ -n "$(XKB_FRAGS)" ]; then \
		python3 "$(FRAGMENT_PY)" "$(DESTDIR)$(SKEL_XKB)/rules/evdev.xml" $(XKB_FRAGS); \
	fi

clean:
	@echo "[+] Purging intermediate build files..."
	rm -rf $(BUILD_DIR)
