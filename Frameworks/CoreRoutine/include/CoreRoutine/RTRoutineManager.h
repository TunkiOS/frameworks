// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

#import <CoreRoutine/RTLocationOfInterest.h>

NS_ASSUME_NONNULL_BEGIN

/// Knows the places where somebody is often. Here nobody watches where the user goes, so that there are none.
__attribute__((visibility("default")))
@interface RTRoutineManager : NSObject

/// The one that the whole program uses.
+ (instancetype)defaultManager;

/// Gives a block the places of a type, or an error.
- (void)fetchLocationsOfInterestOfType:(NSInteger)type withHandler:(void (^)(NSArray<RTLocationOfInterest *> *_Nullable locations, NSError *_Nullable error))handler;
/// Gives a block the places where somebody was since a date.
- (void)fetchLocationsOfInterestVisitedSinceDate:(NSDate *)date withHandler:(void (^)(NSArray<RTLocationOfInterest *> *_Nullable locations, NSError *_Nullable error))handler;
/// Gives a block the places where somebody was between two dates.
- (void)fetchLocationsOfInterestVisitedBetweenStartDate:(NSDate *)start endDate:(NSDate *)end
                                            withHandler:(void (^)(NSArray<RTLocationOfInterest *> *_Nullable locations, NSError *_Nullable error))handler;
/// Gives a block the places that are no more than a number of meters away from another one.
- (void)fetchLocationsOfInterestWithinDistance:(double)distance ofLocation:(RTLocation *)location
                                   withHandler:(void (^)(NSArray<RTLocationOfInterest *> *_Nullable locations, NSError *_Nullable error))handler;

@end

NS_ASSUME_NONNULL_END
