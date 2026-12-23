ARCHS = arm64
TARGET = iphone:clang:latest:14.0

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = EZFNOverlay

EZFNOverlay_FILES = Tweak.xm
EZFNOverlay_CFLAGS = -fobjc-arc
EZFNOverlay_FRAMEWORKS = UIKit QuartzCore

include $(THEOS_MAKE_PATH)/tweak.mk
