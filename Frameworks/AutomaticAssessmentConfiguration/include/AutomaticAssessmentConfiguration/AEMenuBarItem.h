#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AutomaticAssessmentConfiguration/AEVisibility.h>

typedef NSString *AEMenuBarItem __attribute__((swift_wrapper(struct))) __attribute__((swift_name("AEMenuBarItem"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemBattery;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemBluetooth;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemClock;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemDisplays;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemKeyboard;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemVolume;
__attribute__((visibility("default"))) API_AVAILABLE(macos(27.0), macCatalyst(27.0)) API_UNAVAILABLE(ios) extern const AEMenuBarItem _Nonnull AEMenuBarItemWifi;

#ifdef __cplusplus
}
#endif
