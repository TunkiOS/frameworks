#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>
#import <SharedWithYou/SWHighlight.h>
#import <SharedWithYou/SWHighlightEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SWHighlightPersistenceEventTrigger : NSInteger;
typedef enum SWHighlightPersistenceEventTrigger SWHighlightPersistenceEventTrigger;

enum API_AVAILABLE(ios(16.0), macos(13.0)) SWHighlightPersistenceEventTrigger : NSInteger {
    SWHighlightPersistenceEventTriggerCreated = 1,
    SWHighlightPersistenceEventTriggerDeleted = 2,
    SWHighlightPersistenceEventTriggerRenamed = 3,
    SWHighlightPersistenceEventTriggerMoved = 4
};

API_AVAILABLE(ios(16.0), macos(13.0)) __attribute__((visibility("default")))
@interface SWHighlightPersistenceEvent : NSObject <SWHighlightEvent>
@property (readonly, assign, nonatomic) SWHighlightPersistenceEventTrigger persistenceEventTrigger;
- (nonnull instancetype)initWithHighlight:(nonnull SWHighlight *)highlight trigger:(SWHighlightPersistenceEventTrigger)trigger;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
