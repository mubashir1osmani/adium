BUILD_DIR ?= build
BUILDCONFIGURATION ?= Release
XCODEBUILD ?= xcodebuild
DERIVED_DATA = $(abspath $(BUILD_DIR))/DerivedData
APP = $(DERIVED_DATA)/Build/Products/$(BUILDCONFIGURATION)/Adium.app
XCODE_PROJECT = -project Adium.xcodeproj -scheme "Adium - Release" \
	-configuration $(BUILDCONFIGURATION) -destination 'platform=macOS,arch=arm64' \
	-derivedDataPath "$(DERIVED_DATA)"
# The pinned MMTabBarView source uses an obsolete Darwin module import. With
# modules disabled it uses its existing Availability.h include instead.
ARM64_SETTINGS = ARCHS=arm64 CLANG_ENABLE_MODULES=NO CODE_SIGN_IDENTITY=- DEVELOPMENT_TEAM=

.PHONY: all adium release-arm64 clean localizable-strings latest test astest install

adium:
	@test -f Dependencies/MMTabBarView/MMTabBarView/MMTabBarView.xcodeproj/project.pbxproj || \
		{ echo 'Initialize MMTabBarView: git submodule update --init' >&2; exit 1; }
	$(XCODEBUILD) $(XCODE_PROJECT) $(ARM64_SETTINGS) CFLAGS="$(ADIUM_CFLAGS)" $(ADIUM_NIGHTLY_FLAGS) build

release-arm64: adium
	/bin/bash Release/package-arm64.sh "$(APP)" "$(abspath $(BUILD_DIR))/releases"

test:
	$(XCODEBUILD) -version
	$(XCODEBUILD) -project Adium.xcodeproj -configuration $(BUILDCONFIGURATION) CFLAGS="$(ADIUM_CFLAGS)" $(ADIUM_NIGHTLY_FLAGS) -target "Unit tests" build
astest:
	osascript unittest\ runner.applescript | tr '\r' '\n'

install: adium
	mkdir -p ~/Applications
	/usr/bin/rsync -a --extended-attributes --delete-after "$(APP)/" ~/Applications/Adium.app/

clean:
	$(XCODEBUILD) $(XCODE_PROJECT) $(ARM64_SETTINGS) $(ADIUM_NIGHTLY_FLAGS) clean

localizable-strings:
	mkdir tmp || true
	mv "Plugins/Purple Service" tmp
	genstrings -o Resources/en.lproj -s AILocalizedString Source/*.m Source/*.h Plugins/*/*.h Plugins/*/*.m Plugins/*/*/*.h Plugins/*/*/*.m
	genstrings -o tmp/Purple\ Service/Resources/en.lproj -s AILocalizedString tmp/Purple\ Service/*.h tmp/Purple\ Service/*.m
	genstrings -o Frameworks/AIUtilities\ Framework/Resources/en.lproj -s AILocalizedString Frameworks/AIUtilities\ Framework/Source/*.h Frameworks/AIUtilities\ Framework/Source/*.m
	genstrings -o Frameworks/Adium\ Framework/Resources/en.lproj -s AILocalizedString Frameworks/Adium\ Framework/Source/*.m Frameworks/Adium\ Framework/Source/*.h
	mv "tmp/Purple Service" Plugins
	rmdir tmp || true

latest:
	hg pull -u
	make adium
