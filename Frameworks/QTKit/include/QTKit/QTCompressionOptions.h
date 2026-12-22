#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

/// One of the ways to compress pictures or sound that are recorded: a codec, a size and a rate.
@interface QTCompressionOptions : NSObject
/// The names of the ways there are for a type of media, such as `QTMediaTypeVideo`.
+ (NSArray *)compressionOptionsIdentifiersForMediaType:(NSString *)mediaType;
/// The options with a name, or nil if there are none, or their codec is not there.
+ (nullable id)compressionOptionsWithIdentifier:(NSString *)identifier;
/// The type of media they are for.
- (nullable NSString *)mediaType;
/// A short name, to show in a list.
- (NSString *)localizedDisplayName;
/// The codec, and the size or rate, for people to read.
- (nullable NSString *)localizedCompressionOptionsSummary;
/// Whether others compress the same way.
- (BOOL)isEqualToCompressionOptions:(QTCompressionOptions *)compressionOptions;
@end

NS_ASSUME_NONNULL_END
