// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>
#import <AppSupport/ALCity.h>

NS_ASSUME_NONNULL_BEGIN

/// Knows the cities that a clock can show.
@interface ALCityManager : NSObject

/// The one that the whole program uses.
+ (instancetype)sharedManager;

/// All cities by name.
- (NSArray<ALCity *> *)allCities;
/// The cities with such a name or country. Each word of the text has to begin a word of it, in any order.
- (NSArray<ALCity *> *)citiesMatchingName:(nullable NSString *)name;
/// The cities with these numbers.
- (NSArray<ALCity *> *)citiesWithIdentifiers:(NSArray *)identifiers;
/// The cities in a time zone.
- (NSArray<ALCity *> *)citiesWithTimeZone:(nullable NSTimeZone *)timeZone;

/// The cities that a map of the world shows.
- (NSArray<ALCity *> *)defaultCitiesShownInWorldClock;
/// The main cities of a country, by its code or a locale's.
- (NSArray<ALCity *> *)defaultCitiesForLocaleCode:(nullable NSString *)localeCode;
/// The main city of a time zone.
- (nullable ALCity *)defaultCityForTimeZone:(nullable NSTimeZone *)timeZone;
/// The main city of a time zone in a country, or else in any.
- (nullable ALCity *)defaultCityForTimeZone:(nullable NSTimeZone *)timeZone localeCode:(nullable NSString *)localeCode;

@end

NS_ASSUME_NONNULL_END
