#pragma once
#include <os/availability.h>
#import <QuartzComposer/QuartzComposerDefines.h>
#import <QuartzComposer/QCComposition.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const QCCompositionRepositoryDidUpdateNotification API_DEPRECATED("No longer supported.", macos(10.4, 10.15));

API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCComposition(QCCompositionRepository)
- (NSString *)identifier;
@end

__attribute__((visibility("default"))) API_DEPRECATED("No longer supported.", macos(10.4, 10.15))
@interface QCCompositionRepository : NSObject {
@private
    dispatch_queue_t cq;
}
+ (QCCompositionRepository *)sharedCompositionRepository;
- (QCComposition *)compositionWithIdentifier:(NSString *)identifier;
- (NSArray *)compositionsWithProtocols:(NSArray *)protocols andAttributes:(NSDictionary *)attributes;
- (NSArray *)allCompositions;
@end

#ifdef __cplusplus
}
#endif
