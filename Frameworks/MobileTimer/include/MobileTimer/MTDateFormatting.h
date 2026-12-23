// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime lists on
// macOS 27.0.
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Writes times of day in the person's language for a clock, which draws the digits and the "PM" separately.
@interface MTDateFormatting : NSObject

/// The one that the whole program uses.
+ (instancetype)sharedInstance;

/// Whether a day has 24 hours, without a word such as "PM".
@property (nonatomic, readonly) BOOL use24HourTime;
/// Whether the word is before the digits.
@property (nonatomic, readonly) BOOL timeDesignatorAppearsBeforeTime;
/// Whether the word is one for a part of the day, such as "in the evening".
@property (nonatomic, readonly) BOOL usesFlexibleDayPeriods;

/// The digits of a time here. `timeDesignator` gets the word, or nil if there is none.
- (NSString *)localizedTimeStringFromDate:(NSDate *)date
                           timeDesignator:(NSString *_Nullable __autoreleasing *_Nullable)timeDesignator;
/// The same in a time zone.
- (NSString *)localizedTimeStringFromDate:(NSDate *)date
                              forTimeZone:(nullable NSTimeZone *)timeZone
                           timeDesignator:(NSString *_Nullable __autoreleasing *_Nullable)timeDesignator;
/// The word alone.
- (nullable NSString *)timeDesignatorForDate:(NSDate *)date;
/// The word alone in a time zone.
- (nullable NSString *)timeDesignatorForDate:(NSDate *)date timeZone:(nullable NSTimeZone *)timeZone;

@end

NS_ASSUME_NONNULL_END
