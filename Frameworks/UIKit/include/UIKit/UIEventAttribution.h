#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// What an advertisement the user tapped tells the program it opens, for
/// measuring the advertisement without identifying the user.
API_AVAILABLE(ios(14.5)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UIEventAttribution : NSObject <NSCopying>

/// The advertisement's identifier, from 0 to 255.
@property (nonatomic, assign, readonly) uint8_t sourceIdentifier;
/// Where the advertisement leads.
@property (nonatomic, copy, readonly) NSURL *destinationURL;
/// Where the report goes: the URL in the main bundle's
/// NSAdvertisingAttributionReportEndpoint entry, or nil without one.
@property (nonatomic, nullable, copy, readonly) NSURL *reportEndpoint;
/// A description of the advertisement.
@property (nonatomic, copy, readonly) NSString *sourceDescription;
/// Who bought the advertisement.
@property (nonatomic, copy, readonly) NSString *purchaser;

/// Makes an attribution; it cannot be changed after.
- (instancetype)initWithSourceIdentifier:(uint8_t)sourceIdentifier
                          destinationURL:(NSURL *)destinationURL
                       sourceDescription:(NSString *)sourceDescription
                               purchaser:(NSString *)purchaser;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
