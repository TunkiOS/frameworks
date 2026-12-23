#import <CoreRoutine/CoreRoutine.h>

typedef void (^RTPlacesHandler)(NSArray<RTLocationOfInterest *> *, NSError *);

@implementation RTRoutineManager

+ (instancetype)defaultManager {
    static RTRoutineManager *manager;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ manager = [RTRoutineManager new]; });
    return manager;
}

/// There are no places, which isn't an error: the program goes on without them.
- (void)answer:(RTPlacesHandler)handler {
    if (handler) dispatch_async(dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0), ^{ handler(@[], nil); });
}
- (void)fetchLocationsOfInterestOfType:(NSInteger)type withHandler:(RTPlacesHandler)handler { [self answer:handler]; }
- (void)fetchLocationsOfInterestVisitedSinceDate:(NSDate *)date withHandler:(RTPlacesHandler)handler { [self answer:handler]; }
- (void)fetchLocationsOfInterestVisitedBetweenStartDate:(NSDate *)start endDate:(NSDate *)end withHandler:(RTPlacesHandler)handler { [self answer:handler]; }
- (void)fetchLocationsOfInterestWithinDistance:(double)distance ofLocation:(RTLocation *)location withHandler:(RTPlacesHandler)handler { [self answer:handler]; }

@end
