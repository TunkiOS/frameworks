#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYou/SWHighlight.h>
#import <SharedWithYou/SWHighlightEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SWHighlightMembershipEventTrigger : NSInteger;
typedef enum SWHighlightMembershipEventTrigger SWHighlightMembershipEventTrigger;

enum API_AVAILABLE(ios(16.0), macos(13.0)) SWHighlightMembershipEventTrigger : NSInteger {
    SWHighlightMembershipEventTriggerAddedCollaborator = 1,
    SWHighlightMembershipEventTriggerRemovedCollaborator = 2
};

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWHighlightMembershipEvent : NSObject <SWHighlightEvent>
@property (readonly, assign, nonatomic) SWHighlightMembershipEventTrigger membershipEventTrigger;
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight trigger:(SWHighlightMembershipEventTrigger)trigger;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
