#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <FSKit/FSKitDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.4)) API_UNAVAILABLE(ios, visionos, watchos, tvos)
@interface FSTaskOptions : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy) NSArray<NSString *> * _Nonnull taskOptions;
- (NSURL * _Nullable)urlForOption:(nonnull NSString *)option;
@end

#ifdef __cplusplus
}
#endif
