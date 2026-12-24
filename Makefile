APP := .build/ShowNotes Keys.app
CONTENTS := $(APP)/Contents
VERSION := $(shell awk '/^(0|[1-9][0-9]*)[.](0|[1-9][0-9]*)[.](0|[1-9][0-9]*)$$/ { v = $$0 } END { if (NR == 1) print v }' VERSION)
ifeq ($(VERSION),)
$(error VERSION must contain a single major.minor.patch version)
endif
MIN_OS := $(shell plutil -extract LSMinimumSystemVersion raw Info.plist)
ARCHS := $(shell uname -m)
export CLANG_MODULE_CACHE_PATH := $(CURDIR)/.build/ModuleCache

.PHONY: build test

build: .build/AppIcon.icns
	mkdir -p "$(CONTENTS)/MacOS"
	mkdir -p "$(CONTENTS)/Resources"
	cp .build/AppIcon.icns "$(CONTENTS)/Resources/"
	cp LICENSE "$(CONTENTS)/Resources/LICENSE.txt"
	@set -e; for arch in $(ARCHS); do \
		swiftc -O -target "$$arch-apple-macosx$(MIN_OS)" Sources/*.swift -o ".build/CardKeys-$$arch"; \
	done
	lipo -create $(addprefix .build/CardKeys-,$(ARCHS)) -output "$(CONTENTS)/MacOS/CardKeys"
	cp Info.plist "$(CONTENTS)/Info.plist"
	plutil -insert CFBundleShortVersionString -string "$(VERSION)" "$(CONTENTS)/Info.plist"
	plutil -lint "$(CONTENTS)/Info.plist"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"

test:
	mkdir -p .build
	swiftc -target "$(shell uname -m)-apple-macosx$(MIN_OS)" Sources/CardDetection.swift Sources/Shortcuts.swift Sources/LoginItem.swift Sources/ShowNotesVersion.swift Tests/main.swift -o .build/CardDetectionTests
	.build/CardDetectionTests

# Run the existing bundle so a downloaded CI artifact is never rebuilt here.
.PHONY: smoke
smoke:
	test "$$(plutil -extract CFBundleShortVersionString raw "$(CONTENTS)/Info.plist")" = "$(VERSION)"
	codesign --verify --all-architectures --strict "$(APP)"
	"$(CONTENTS)/MacOS/CardKeys" --smoke-test

INSTALL_DIR ?= $(HOME)/Applications
DMG := .build/ShowNotes-Keys-$(VERSION).dmg

.PHONY: install dmg

install: build
	mkdir -p "$(INSTALL_DIR)"
	test ! -e "$(INSTALL_DIR)/ShowNotes Keys.app" || { echo "Move the existing copy out of $(INSTALL_DIR) before installing."; exit 1; }
	ditto "$(APP)" "$(INSTALL_DIR)/ShowNotes Keys.app"
	codesign --verify --strict "$(INSTALL_DIR)/ShowNotes Keys.app"

.PHONY: universal
universal: ARCHS := arm64 x86_64
universal: build
	@set -e; for arch in $(ARCHS); do \
		xcrun vtool -arch "$$arch" -show-build "$(CONTENTS)/MacOS/CardKeys" | \
			awk -v expected="$(MIN_OS)" '$$1 == "minos" && $$2 == expected { ok=1 } END { exit !ok }'; \
	done

dmg: universal
	sh Scripts/package-dmg.sh "$(APP)" "$(DMG)"

.build/AppIcon.icns: Assets/AppIcon.png
	mkdir -p .build/AppIcon.iconset
	@set -e; for size in 16 32 128 256 512; do \
		base=".build/AppIcon.iconset/icon_$${size}x$${size}"; \
		sips -z $$size $$size "$<" --out "$${base}.png" >/dev/null; \
		sips -z $$((size * 2)) $$((size * 2)) "$<" --out "$${base}@2x.png" >/dev/null; \
	done
	iconutil -c icns .build/AppIcon.iconset -o "$@"

# CI packages the already tested universal app without rebuilding it.
.PHONY: check-release-tag package-release
check-release-tag:
	@test "$$GITHUB_REF_NAME" = "v$(VERSION)" || { echo "Expected tag v$(VERSION) to match VERSION"; exit 1; }

package-release: check-release-tag
	sh Scripts/package-dmg.sh "$(APP)" "$(DMG)"
	unzip -tq "$(DMG).zip"
	unzip -p "$(DMG).zip" "$(notdir $(DMG))" | cmp - "$(DMG)"
