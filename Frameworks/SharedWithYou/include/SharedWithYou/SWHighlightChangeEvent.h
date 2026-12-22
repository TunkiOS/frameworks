#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYou/SWHighlight.h>
#import <SharedWithYou/SWHighlightEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SWHighlightChangeEventTrigger : NSInteger;
typedef enum SWHighlightChangeEventTrigger SWHighlightChangeEventTrigger;

enum API_AVAILABLE(ios(16.0), macos(13.0)) SWHighlightChangeEventTrigger : NSInteger {
    SWHighlightChangeEventTriggerEdit = 1,
    SWHighlightChangeEventTriggerComment = 2
};

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWHighlightChangeEvent : NSObject <SWHighlightEvent>
@property (readonly, assign, nonatomic) SWHighlightChangeEventTrigger changeEventTrigger;
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight trigger:(SWHighlightChangeEventTrigger)trigger;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSURL * _Nonnull highlightURL;
@end

#ifdef __cplusplus
}
#endif
