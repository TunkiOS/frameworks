#pragma once
#include <os/availability.h>
#include <SafariServices/SFFoundation.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.12))
@interface SFSafariPageProperties : NSObject
@property (readonly, nonatomic, nullable) NSURL *url;
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, nonatomic) BOOL usesPrivateBrowsing;
@property (readonly, getter=isActive, nonatomic) BOOL active;
@end

#endif

#ifdef __cplusplus
}
#endif
