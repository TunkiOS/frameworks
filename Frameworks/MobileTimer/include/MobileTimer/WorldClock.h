// Written for this project: Apple publishes no header for these classes. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>
#import <AppSupport/AppSupport.h>

NS_ASSUME_NONNULL_BEGIN

/// A city that the person has in the world clock: one of AppSupport's, or their own.
@interface WorldClockCity : NSObject

- (instancetype)init NS_UNAVAILABLE;
/// One of AppSupport's cities.
- (instancetype)initWithALCity:(ALCity *)city;
/// One of AppSupport's cities by its number, or nil if there is none.
- (nullable instancetype)initWithALCityIdentifier:(int)identifier;
/// The person's own.
- (instancetype)initWithTimeZone:(nullable NSString *)timeZone
                     countryCode:(nullable NSString *)countryCode
                            name:(nullable NSString *)name
                     countryName:(nullable NSString *)countryName
                 unlocalizedName:(nullable NSString *)unlocalizedName
          unlocalizedCountryName:(nullable NSString *)unlocalizedCountryName;
/// One with the values that `properties` gave, or nil if there is no city in them.
- (nullable instancetype)initWithProperties:(nullable NSDictionary<NSString *, id> *)properties;
/// Whether there is a city in a dictionary.
+ (BOOL)isWorldClockCityProperties:(nullable NSDictionary<NSString *, id> *)properties;

/// All of its values, for a property list.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *properties;
/// The city, if it is one of AppSupport's.
@property (nonatomic, readonly, nullable) ALCity *alCity;
/// The number of that city.
@property (nonatomic, readonly, nullable) NSNumber *alCityId;
/// The name of its time zone.
@property (nonatomic, readonly, nullable) NSString *timeZone;
/// Its name in the person's language.
@property (nonatomic, readonly, nullable) NSString *name;
/// Its country in the person's language.
@property (nonatomic, readonly, nullable) NSString *countryName;
/// Its name in English.
@property (nonatomic, readonly, nullable) NSString *unlocalizedCityName;
/// Its country in English.
@property (nonatomic, readonly, nullable) NSString *unlocalizedCountryName;
/// The code of its country.
@property (nonatomic, readonly, nullable) NSString *countryCode;
/// The address that opens it in Clock.
@property (nonatomic, readonly, nullable) NSURL *idUrl;

@end

/// Keeps the cities that the person has in the world clock.
@interface WorldClockManager : NSObject

/// The one that the whole program uses.
+ (instancetype)sharedManager;

/// The person's cities, in their order.
@property (nonatomic, readonly) NSArray<WorldClockCity *> *cities;
/// When the cities were last saved.
@property (nonatomic, strong, nullable) NSDate *lastModified;

/// Reads the saved cities. The first time, there are two to begin with.
- (void)loadCities;
/// Saves the cities.
- (void)saveCities;
/// Whether others were saved since they were loaded.
- (BOOL)checkIfCitiesModified;

/// Whether there is room for another city.
- (BOOL)canAddCity;
/// Adds a city to the end. Returns its place, even if it was there before, or NSNotFound if there is no room.
- (NSUInteger)addCity:(WorldClockCity *)city;
/// Removes a city.
- (void)removeCity:(WorldClockCity *)city;
/// Removes the city in a place.
- (void)removeCityAtIndex:(NSUInteger)index;
/// Moves a city, so that it has the other place afterwards.
- (void)moveCityFromIndex:(NSUInteger)source toIndex:(NSUInteger)destination;
/// Removes all cities.
- (void)removeAllCities;
/// The person's city with an address.
- (nullable WorldClockCity *)cityWithIdUrl:(nullable NSURL *)url;

/// All cities there are to choose from.
- (NSArray<WorldClockCity *> *)allCities;
/// Those with such a name or country.
- (NSArray<WorldClockCity *> *)citiesMatchingName:(nullable NSString *)name;
/// Those with these numbers.
- (NSArray<WorldClockCity *> *)citiesMatchingIdentifiers:(NSArray *)identifiers;

@end

/// How many cities there is room for.
FOUNDATION_EXPORT NSInteger const WorldClockMaximumCount;

NS_ASSUME_NONNULL_END
