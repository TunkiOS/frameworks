// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

#import <CoreRoutine/RTLocation.h>

NS_ASSUME_NONNULL_BEGIN

/// One stay at a place of interest.
__attribute__((visibility("default")))
@interface RTLocationOfInterestVisit : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// A stay between two dates.
- (instancetype)initWithIdentifier:(NSUUID *)identifier entry:(NSDate *)entry exit:(NSDate *)exit location:(RTLocation *)location
      locationOfInterestConfidence:(double)confidence locationOfInterestSource:(NSUInteger)source NS_DESIGNATED_INITIALIZER;

/// What tells the stay from others.
@property (readonly) NSUUID *identifier;
/// When it began.
@property (readonly) NSDate *entryDate;
/// When it ended.
@property (readonly) NSDate *exitDate;
/// Where it was.
@property (readonly) RTLocation *location;
/// How sure it is that it was at the place of interest, from 0 to 1.
@property (readonly) double locationOfInterestConfidence;
/// How the place became known.
@property (readonly) NSUInteger locationOfInterestSource;

@end

/// A place where somebody is often, such as at home.
__attribute__((visibility("default")))
@interface RTLocationOfInterest : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// A place with the stays there. Without an identifier there is none.
- (nullable instancetype)initWithLocation:(nullable RTLocation *)location confidence:(double)confidence identifier:(nullable NSUUID *)identifier type:(NSInteger)type
                               typeSource:(NSUInteger)source visits:(nullable NSArray<RTLocationOfInterestVisit *> *)visits customLabel:(nullable NSString *)label
                                  mapItem:(nullable id)item NS_DESIGNATED_INITIALIZER;

/// Where it is.
@property (readonly, nullable) RTLocation *location;
/// The latitude in degrees.
@property (readonly) double latitude;
/// The longitude in degrees.
@property (readonly) double longitude;
/// How many meters the place may be off.
@property (readonly) double uncertainty;
/// How sure it is, from 0 to 1.
@property (readonly) double confidence;
/// What tells the place from others.
@property (readonly) NSUUID *identifier;
/// What the place is: 0 for home and 1 for work.
@property (readonly) NSInteger type;
/// How that became known.
@property (readonly) NSUInteger typeSource;
/// The stays there.
@property (readonly, nullable) NSArray<RTLocationOfInterestVisit *> *visits;
/// The name that the user gave the place.
@property (readonly, nullable) NSString *customLabel;
/// The name to show.
@property (readonly, nullable) NSString *preferredName;
/// The place on the map, an `RTMapItem`. That class is not here.
@property (readonly, nullable) id mapItem;

@end

NS_ASSUME_NONNULL_END
