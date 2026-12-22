#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

@class CXHandle;

#ifdef __cplusplus
extern "C" {
#endif

/// What is new about a call. What isn't set stays as it was.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), watchos(9.0)) API_UNAVAILABLE(macos, tvos)
@interface CXCallUpdate : NSObject <NSCopying>
/// Who is on the other side.
@property (copy, nonatomic, nullable) CXHandle *remoteHandle;
/// The name to show for the other side.
@property (copy, nonatomic, nullable) NSString *localizedCallerName;
/// Whether the call can be put on hold.
@property (nonatomic) BOOL supportsHolding;
/// Whether the call can be joined with others.
@property (nonatomic) BOOL supportsGrouping;
/// Whether the call can leave a group.
@property (nonatomic) BOOL supportsUngrouping;
/// Whether tones can be sent.
@property (nonatomic) BOOL supportsDTMF;
/// Whether the call has video.
@property (nonatomic) BOOL hasVideo;
@end

#ifdef __cplusplus
}
#endif
