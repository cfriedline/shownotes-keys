APP := .build/ShowNotes Keys.app
CONTENTS := $(APP)/Contents
export CLANG_MODULE_CACHE_PATH := $(CURDIR)/.build/ModuleCache

.PHONY: build test

build: .build/AppIcon.icns
	mkdir -p "$(CONTENTS)/MacOS"
	mkdir -p "$(CONTENTS)/Resources"
	cp .build/AppIcon.icns "$(CONTENTS)/Resources/"
	swiftc -O Sources/*.swift -o "$(CONTENTS)/MacOS/CardKeys"
	cp Info.plist "$(CONTENTS)/Info.plist"
	plutil -lint "$(CONTENTS)/Info.plist"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"

test:
	mkdir -p .build
	swiftc Sources/CardDetection.swift Sources/Shortcuts.swift Tests/main.swift -o .build/CardDetectionTests
	.build/CardDetectionTests

INSTALL_DIR ?= $(HOME)/Applications
DMG := .build/ShowNotes Keys.dmg

.PHONY: install dmg

install: build
	mkdir -p "$(INSTALL_DIR)"
	test ! -e "$(INSTALL_DIR)/ShowNotes Keys.app" || { echo "Move the existing copy out of $(INSTALL_DIR) before installing."; exit 1; }
	ditto "$(APP)" "$(INSTALL_DIR)/ShowNotes Keys.app"
	codesign --verify --strict "$(INSTALL_DIR)/ShowNotes Keys.app"

dmg: build
	@stage=$$(mktemp -d .build/dmg.XXXXXX) || exit 1; \
	trap 'rm -rf "$$stage"' EXIT; \
	ditto "$(APP)" "$$stage/ShowNotes Keys.app" && \
	ln -s /Applications "$$stage/Applications" && \
	cp LICENSE "$$stage/LICENSE.txt" && \
	hdiutil create -ov -volname "ShowNotes Keys" -srcfolder "$$stage" -format UDZO "$(DMG)" && \
	hdiutil verify "$(DMG)"

.build/AppIcon.icns: Assets/AppIcon.png
	mkdir -p .build/AppIcon.iconset
	@set -e; for size in 16 32 128 256 512; do \
		base=".build/AppIcon.iconset/icon_$${size}x$${size}"; \
		sips -z $$size $$size "$<" --out "$${base}.png" >/dev/null; \
		sips -z $$((size * 2)) $$((size * 2)) "$<" --out "$${base}@2x.png" >/dev/null; \
	done
	iconutil -c icns .build/AppIcon.iconset -o "$@"
