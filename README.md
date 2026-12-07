[Adium](https://adium.im)
========================

This fork continues Adium as a native Apple Silicon app. It is independent of
the original Adium team. The original [Adium 1.5.10.4 download](https://adiumx.cachefly.net/Adium_1.5.10.4.dmg)
is Intel-only.

## About Adium ##

Adium is a free and open source instant messaging application for [OS X](https://www.apple.com/osx/), written using OS X's Cocoa API, released under the [GNU GPL](https://www.gnu.org/licenses/licenses.html#GPL) and developed by the Adium team. Based on the [libpurple](https://developer.pidgin.im/wiki/WhatIsLibpurple) protocol library, Adium can connect you to any number of messaging accounts on any combination of supported messaging services and then chat with other people using those services.

## Notable Features ##
* Open Source, so everyone can see how Adium works and help improve it.
* Support for XMPP (Jabber), IRC, and other classic messaging services
* A delightful UI
  * [Tabbed chat windows](https://adium.im/help/pgs/Messaging-TabbedMessaging.html)
* Mac OS X integration
	* [Address Book integration](https://adium.im/help/pgs/AdvancedFeatures-AddressBookIntegration.html)
	* [WebKit Message View](https://adium.im/help/pgs/Messaging-MessageView.html):  Theme your chat windows
* [Combined Contacts](https://adium.im/help/pgs/ContactList-CombiningContacts.html): Merge your contacts so that each one represents a person, not an account
* An event system with macOS Notification Center alerts
* [OTR Encryption](https://adium.im/help/pgs/AdvancedFeatures-OTREncryption.html)
* [File Transfer](https://adium.im/help/pgs/AdvancedFeatures-FileTransfer.html)
* [Xtras](https://adium.im/help/pgs/AdvancedFeatures-AdiumXtras.html) and many, many other customization options
* A beautiful icon, the "Adiumy" duck
* Translations: Adium speaks 27 different languages

## Apple Silicon builds ##

This build targets macOS 26 or newer on Apple Silicon. Use Xcode 26 or newer;
Homebrew is not required to build the app or run the packaged release.

```sh
git submodule update --init
make adium
make release-arm64
```

The app is at `build/DerivedData/Build/Products/Release/Adium.app`.
`make release-arm64` checks the bundle signature and that all bundled Mach-O
binaries are arm64 and link only to macOS or bundled libraries. It writes
`build/releases/Adium-<version>-arm64.zip` and prints its SHA-256 checksum.
Change `ADIUM_VERSION` in `Frameworks/AIUtilities/xcconfigs/Adium.xcconfig`
for the next release. The archive is ad-hoc signed for local use; it is not
Developer ID-signed or notarized. Automatic updates are disabled in this fork.

The app still uses `~/Library/Application Support/Adium 2.0` for its profile.
Quit the Intel app and back up that folder before switching over. Accounts for
retired services such as AIM, ICQ, and Twitter aren’t loaded by this build;
their saved entries are retained. Global shortcut recording is unavailable.

### Port and dependencies

The port is based on the early [KnutMann Adium revival](https://github.com/KnutMann/adium/compare/0f7136b...966e6e52)
and its [chat history restoration](https://github.com/KnutMann/adium/commit/1d9328a9).
It does not include the revival’s later UI redesign or added protocols.
The bundled arm64 dependencies came from that port. The GitHub release includes
their upstream sources alongside the app:

| Frameworks | Upstream source |
| --- | --- |
| libpurple | [Pidgin 2.14.14](https://sourceforge.net/projects/pidgin/files/Pidgin/2.14.14/) |
| libglib, libgio, libgmodule, libgobject, libgthread | [GLib 2.66.7](https://download.gnome.org/sources/glib/2.66/) |
| libjson-glib | [JSON-GLib 1.6.2](https://download.gnome.org/sources/json-glib/1.6/) |
| libffi | [libffi Meson port](https://gitlab.freedesktop.org/gstreamer/meson-ports/libffi/-/tree/meson) |
| libintl | [proxy-libintl 0.1](https://github.com/frida/proxy-libintl/tree/0.1) |
| libotr | [libotr 4.1.1](https://otr.cypherpunks.ca/libotr-4.1.1.tar.gz) |
| libgcrypt | [Libgcrypt 1.12.2](https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.2.tar.bz2) |
| libgpgerror | [Libgpg-error 1.61](https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-1.61.tar.bz2) |
| libintl8 | [GNU gettext 1.0](https://ftp.gnu.org/gnu/gettext/gettext-1.0.tar.xz) |

`Dependencies/` contains the upstream dependency build scripts; the app build
uses the checked-in frameworks and does not run those scripts.

## Contributing ##
* [Development information](https://web.archive.org/web/20200915230142/https://trac.adium.im/wiki/Development)  
* [Contribute code](https://web.archive.org/web/20200923043011/https://trac.adium.im/wiki/ContributingCode)
* [User Interface Guidelines](https://web.archive.org/web/20200923043702/https://trac.adium.im/wiki/UIDesignGuidelines)
* [Coding Style Guidelines](https://web.archive.org/web/20170306235100/https://trac.adium.im/wiki/CodingStyle)
* [Coding Tips and Tricks](https://web.archive.org/web/20200923044150/https://trac.adium.im/wiki/DevelopmentTipsAndTricks)

## Original project ##
 * [Adium website](https://adium.im/)
 * [Original source](https://github.com/adium/adium)
