#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SFSafariServicesVersion : NSInteger;
typedef enum SFSafariServicesVersion SFSafariServicesVersion;

enum SFSafariServicesVersion : NSInteger {
    SFSafariServicesVersion10_0,
    SFSafariServicesVersion10_1,
    SFSafariServicesVersion11_0,
    SFSafariServicesVersion12_0,
    SFSafariServicesVersion12_1,
    SFSafariServicesVersion13_0,
    SFSafariServicesVersion27_0
};
extern void *_SFSafariServicesAvailable __attribute__((visibility("default"))) __attribute__((weak_import)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
extern SFSafariServicesVersion _SFSafariServicesVersion __attribute__((visibility("default"))) __attribute__((weak_import)) NS_SWIFT_UNAVAILABLE("Not available in Swift.");

#ifdef __cplusplus
}
#endif
