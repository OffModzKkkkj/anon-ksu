# FlexAnon — Theos tweak: loads FLEX into every UIKit app (or one bundle). [MAHI68]
# staged by tools/flex.sh — run ./build.sh with Theos installed on the host.
TARGET := iphone:clang:latest:15.0
ARCHS = arm64 arm64e
INSTALL_TARGET_PROCESSES = SpringBoard
THEOS_PACKAGE_SCHEME = rootless

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = FlexAnon
FLEX_DIR = vendor/FLEX

FlexAnon_FILES = FlexLoader.m $(shell find $(FLEX_DIR)/Classes \( -name '*.m' -o -name '*.mm' -o -name '*.c' \) 2>/dev/null)
FlexAnon_CFLAGS = -fobjc-arc -fblocks $(addprefix -I,$(shell find $(FLEX_DIR)/Classes -type d 2>/dev/null)) -Wno-deprecated-declarations -Wno-unsupported-availability-guard -Wno-strict-prototypes
FlexAnon_CCFLAGS = -std=gnu++11
FlexAnon_FRAMEWORKS = UIKit Foundation CoreFoundation CoreGraphics ImageIO QuartzCore WebKit Security SceneKit
FlexAnon_LIBRARIES = z sqlite3 c++

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 SpringBoard"
