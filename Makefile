APP := .build/ShowNotes Keys.app
CONTENTS := $(APP)/Contents
export CLANG_MODULE_CACHE_PATH := $(CURDIR)/.build/ModuleCache

.PHONY: build test

build:
	mkdir -p "$(CONTENTS)/MacOS"
	swiftc -O Sources/*.swift -o "$(CONTENTS)/MacOS/CardKeys"
	cp Info.plist "$(CONTENTS)/Info.plist"
	plutil -lint "$(CONTENTS)/Info.plist"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"

test:
	mkdir -p .build
	swiftc Sources/CardDetection.swift Sources/Shortcuts.swift Tests/main.swift -o .build/CardDetectionTests
	.build/CardDetectionTests
