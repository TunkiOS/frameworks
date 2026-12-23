// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A place on the Earth, laid out like CLLocationCoordinate2D.
typedef struct {
    /// Degrees north of the equator.
    double latitude;
    /// Degrees east of Greenwich.
    double longitude;
} GEOLocationCoordinate2D;

/// Which days an almanac works out.
typedef NS_OPTIONS(NSUInteger, GEOAlmanacOptions) {
    /// The day before the current one.
    GEOAlmanacPreviousDay = 1 << 0,
    /// The first day whose sunset is still to come.
    GEOAlmanacCurrentDay = 1 << 1,
    /// The day after the current one. The current one is worked out with it.
    GEOAlmanacNextDay = 1 << 2,
};

/// When the sun rises, sets and is highest at a place.
///
/// A day on which the sun does not cross the altitude has its sunrise in the distant future and its sunset in the distant past.
@interface GEOAlmanac : NSObject

/// Whether it is light at the place now.
@property (nonatomic, readonly) BOOL isDayLight;

/// The sunrise of the day before.
@property (nonatomic, readonly, nullable) NSDate *previousSunrise;
/// When the sun was highest on the day before.
@property (nonatomic, readonly, nullable) NSDate *previousTransit;
/// The sunset of the day before.
@property (nonatomic, readonly, nullable) NSDate *previousSunset;
/// The sunrise of the current day.
@property (nonatomic, readonly, nullable) NSDate *sunrise;
/// When the sun is highest on the current day.
@property (nonatomic, readonly, nullable) NSDate *transit;
/// The sunset of the current day.
@property (nonatomic, readonly, nullable) NSDate *sunset;
/// The sunrise of the day after.
@property (nonatomic, readonly, nullable) NSDate *nextSunrise;
/// When the sun is highest on the day after.
@property (nonatomic, readonly, nullable) NSDate *nextTransit;
/// The sunset of the day after.
@property (nonatomic, readonly, nullable) NSDate *nextSunset;

/// Works out the three days around now, for a sun 3 degrees below the horizon.
- (void)calculateAstronomicalTimeForLocation:(GEOLocationCoordinate2D)location;
/// The same for any altitude, in degrees above the horizon.
- (void)calculateAstronomicalTimeForLocation:(GEOLocationCoordinate2D)location altitudeInDegrees:(double)altitude;
/// The same around a time, in seconds since the start of 2001 in UTC.
- (void)calculateAstronomicalTimeForLocation:(GEOLocationCoordinate2D)location time:(double)time;
/// The same around a time, for any altitude.
- (void)calculateAstronomicalTimeForLocation:(GEOLocationCoordinate2D)location time:(double)time altitudeInDegrees:(double)altitude;
/// The same for only some of the days. The others have no dates.
- (void)calculateAstronomicalTimeForLocation:(GEOLocationCoordinate2D)location time:(double)time altitudeInDegrees:(double)altitude options:(GEOAlmanacOptions)options;
/// The same around a date.
- (void)calculateAstronomicalTimeForLocation:(GEOLocationCoordinate2D)location date:(NSDate *)date altitudeInDegrees:(double)altitude options:(GEOAlmanacOptions)options;

/// Whether the sun is above the altitude at a time, in seconds since the start of 2001 in UTC.
- (BOOL)isDayLightForTime:(double)time;
/// Whether the sun is above the altitude at a date.
- (BOOL)isDayLightForDate:(NSDate *)date;

@end

NS_ASSUME_NONNULL_END
