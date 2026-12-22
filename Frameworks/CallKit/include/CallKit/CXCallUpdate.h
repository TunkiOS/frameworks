#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXHandle;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallUpdate : NSObject <NSCopying>
@property (copy, nonatomic, nullable) CXHandle *remoteHandle;
@property (copy, nonatomic, nullable) NSString *localizedCallerName;
@property (nonatomic) BOOL supportsHolding;
@property (nonatomic) BOOL supportsGrouping;
@property (nonatomic) BOOL supportsUngrouping;
@property (nonatomic) BOOL supportsDTMF;
@property (nonatomic) BOOL hasVideo;
@end

#ifdef __cplusplus
}
#endif
