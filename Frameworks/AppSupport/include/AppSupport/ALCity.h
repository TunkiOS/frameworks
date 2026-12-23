// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// A city of the world clock. Two are equal if their numbers are.
@interface ALCity : NSObject

/// An empty city.
- (instancetype)init;
/// A city with the values that `properties` gave.
- (instancetype)initWithProperties:(nullable NSDictionary<NSString *, id> *)properties;

/// Its number.
@property (nonatomic) int identifier;
/// Its name in the person's language.
@property (nonatomic, strong, nullable) NSString *name;
/// Its name in English.
@property (nonatomic, strong, nullable) NSString *unlocalizedName;
/// Its country in the person's language.
@property (nonatomic, strong, nullable) NSString *countryName;
/// Its country in English.
@property (nonatomic, strong, nullable) NSString *unlocalizedCountryName;
/// What to show for its country, in the person's language, if that isn't its name.
@property (nonatomic, strong, nullable) NSString *countryOverride;
/// The same in English.
@property (nonatomic, strong, nullable) NSString *unlocalizedCountryOverride;
/// The code of its country.
@property (nonatomic, strong, nullable) NSString *localeCode;
/// The name of its time zone.
@property (nonatomic, strong, nullable) NSString *timeZone;
/// Degrees to the north.
@property (nonatomic) float latitude;
/// Degrees to the east.
@property (nonatomic) float longitude;
/// Its number at a weather service. Cities here have none.
@property (nonatomic, strong, nullable) NSString *yahooCode;
/// Whether the country is all there is to show, because it is the city.
@property (nonatomic) BOOL displayNameIncludingCountryShowsOnlyCountry;

/// All of its values, for a property list.
@property (nonatomic, readonly) NSDictionary<NSString *, id> *properties;
/// Its name and country in English, with a comma.
@property (nonatomic, readonly, nullable) NSString *classicIdentifier;

/// What to show for it, with a comma before the country.
- (nullable NSString *)displayNameIncludingCountry:(BOOL)includingCountry;
/// What to show for it, with a format for the city and the country.
- (nullable NSString *)displayNameIncludingCountry:(BOOL)includingCountry withFormat:(nullable NSString *)format;

@end

NS_ASSUME_NONNULL_END
