// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// The country that maps are shown for.
@interface GEOCountryConfiguration : NSObject

/// The one that the whole program uses.
+ (instancetype)sharedConfiguration;

/// The country's two letters: the region of the current locale. Nil if the locale has none.
@property (nonatomic, readonly, copy, nullable) NSString *countryCode;

@end

NS_ASSUME_NONNULL_END
