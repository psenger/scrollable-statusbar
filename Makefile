.PHONY: doctor test debug build run dmg release-prepare release-dmg release-draft release icon clean help

APP_NAME = Scrollable StatusBar
DMG_NAME = ScrollableStatusBar
BUNDLE_ID ?= com.psenger.scrollable-statusbar
VERSION = $(shell tr -d '[:space:]' < VERSION)
RELEASE_REF ?= origin/main
NOTARY_PROFILE ?= scrollable-statusbar
GITHUB_REPO ?= psenger/scrollable-statusbar
PROJECT ?= ScrollableStatusBar.xcodeproj
SCHEME ?= ScrollableStatusBar
DERIVED_DATA ?= DerivedData
DEV_INSTALL_DIR = $(HOME)/Applications/ScrollableStatusBarDev

export RELEASE_VERSION RELEASE_BUMP RELEASE_REF NOTARY_PROFILE NOTARY_KEYCHAIN SIGNING_IDENTITY BUNDLE_ID GITHUB_REPO

doctor:
	openspec doctor
	openspec list

# Run automated unit tests (XCTest / Swift Testing) once the Xcode project exists.
test:
	@if [ ! -d "$(PROJECT)" ]; then \
		echo "No $(PROJECT) found yet. Scaffold the MVP project first via /openspec-propose."; \
		exit 1; \
	fi
	xcodebuild test -project "$(PROJECT)" -scheme "$(SCHEME)" -destination 'platform=macOS,arch=arm64' -derivedDataPath "$(DERIVED_DATA)"

# Debug build of Scrollable StatusBar.app into build/.
debug:
	/bin/bash scripts/bundle-app.sh debug

# Release build of Scrollable StatusBar.app into build/.
build:
	/bin/bash scripts/bundle-app.sh release

# Build, install the app in ~/Applications/ScrollableStatusBarDev and open it.
run: build
	rm -rf "$(DEV_INSTALL_DIR)"
	mkdir -p "$(DEV_INSTALL_DIR)"
	ditto "build/$(APP_NAME).app" "$(DEV_INSTALL_DIR)/$(APP_NAME).app"
	open -n "$(DEV_INSTALL_DIR)/$(APP_NAME).app"
	@echo "Installed and opened $(DEV_INSTALL_DIR)/$(APP_NAME).app"

# An arm64 Release build, signed ad hoc, in a disk image with a link to Applications.
dmg:
	OUTPUT_DIR=build/release /bin/bash scripts/bundle-app.sh release
	rm -rf build/dmg
	mkdir -p build/dmg
	ditto "build/release/$(APP_NAME).app" "build/dmg/$(APP_NAME).app"
	ln -s /Applications build/dmg/Applications
	hdiutil create -volname "$(APP_NAME)" -srcfolder build/dmg -ov -format UDZO "build/$(DMG_NAME)-$(VERSION).dmg"
	@echo "Built build/$(DMG_NAME)-$(VERSION).dmg"

release-prepare:
	/bin/bash scripts/prepare-release.sh

release-dmg:
	/bin/bash scripts/release-mac.sh dmg

release-draft:
	/bin/bash scripts/release-mac.sh draft

release:
	/bin/bash scripts/release-mac.sh publish

icon:
	/bin/bash scripts/build-icon.sh

clean:
	rm -rf build "$(DERIVED_DATA)" .build

help:
	@echo "make doctor                                          verify OpenSpec 2.5 setup and list items"
	@echo "make test                                            run automated unit tests via xcodebuild"
	@echo "make debug                                           Debug build of $(APP_NAME).app into build/"
	@echo "make build                                           Release build of $(APP_NAME).app into build/"
	@echo "make run                                             build, install in ~/Applications/ScrollableStatusBarDev and open it"
	@echo "make dmg                                             ad-hoc Release DMG at build/$(DMG_NAME)-<version>.dmg"
	@echo "make release-prepare RELEASE_BUMP=patch|minor|major  bump SemVer, sync versions, and cut CHANGELOG.md"
	@echo "make release-prepare RELEASE_VERSION=x.y.z           set explicit SemVer, sync versions, and cut CHANGELOG.md"
	@echo "make release-dmg                                     build, Developer ID sign, notarize, staple, and verify DMG"
	@echo "make release-draft                                   upload the verified DMG to a GitHub release draft"
	@echo "make release                                         publish the verified DMG and its v<version> tag on GitHub"
	@echo "make icon                                            rebuild AppIcon.icns from SVG source"
	@echo "make clean                                           remove build/, DerivedData/, and .build/"
	@echo "make help                                            this list"
