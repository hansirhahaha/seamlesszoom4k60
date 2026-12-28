TARGET := iphone:clang:latest:15.0
ARCHS = arm64e
THEOS_PACKAGE_SCHEME = roothide
include $(THEOS)/makefiles/common.mk
TWEAK_NAME = SeamlessZoom4K60
SeamlessZoom4K60_FILES = Tweak.xm
SeamlessZoom4K60_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-function -Wno-unused-variable
SeamlessZoom4K60_FRAMEWORKS = AVFoundation Foundation UIKit
include $(THEOS_MAKE_PATH)/tweak.mk
after-stage::
	chmod 644 $(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/SeamlessZoom4K60.plist
	chmod 755 $(THEOS_STAGING_DIR)/Library/MobileSubstrate/DynamicLibraries/SeamlessZoom4K60.dylib
