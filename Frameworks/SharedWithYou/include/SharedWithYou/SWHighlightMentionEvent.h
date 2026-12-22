#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYou/SWHighlight.h>
#import <SharedWithYou/SWHighlightEvent.h>

@class SWHighlight;
@class SWPersonIdentity;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWHighlightMentionEvent : NSObject <SWHighlightEvent>
@property (readonly, nonatomic, strong) NSString * _Nonnull mentionedPersonHandle;
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight mentionedPersonCloudKitShareHandle:(nonnull NSString *)handle;
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight mentionedPersonIdentity:(nonnull SWPersonIdentity *)identity;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
