THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:15.0
INSTALL_TARGET_PROCESSES = SpringBoard

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = VCamPro
VCamPro_FILES = Tweak.xm
VCamPro_CFLAGS = -fobjc-arc
VCamPro_FRAMEWORKS = UIKit AVFoundation AVKit QuartzCore
VCamPro_LIBRARIES = substrate

include $(THEOS_MAKE_PATH)/tweak.mk

after-install::
	install.exec "killall -9 SpringBoard"
