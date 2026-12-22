#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface QuartzFilter : NSObject {
@protected
    id _privateData;
}
+ (QuartzFilter *)quartzFilterWithURL:(NSURL *)aURL API_UNAVAILABLE(ios);
+ (QuartzFilter *)quartzFilterWithProperties:(NSDictionary *)properties API_UNAVAILABLE(ios);
+ (QuartzFilter *)quartzFilterWithOutputIntents:(NSArray *)outputIntents API_UNAVAILABLE(ios);
- (NSDictionary *)properties API_UNAVAILABLE(ios);
- (NSURL *)url API_UNAVAILABLE(ios);
- (NSString *)localizedName API_UNAVAILABLE(ios);
- (BOOL)applyToContext:(CGContextRef)aContext API_UNAVAILABLE(ios);
- (void)removeFromContext:(CGContextRef)aContext API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
