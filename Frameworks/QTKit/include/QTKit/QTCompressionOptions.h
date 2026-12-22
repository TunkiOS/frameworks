#import <Foundation/Foundation.h>
#import <QTKit/QTKitDefines.h>

NS_ASSUME_NONNULL_BEGIN

@interface QTCompressionOptions : NSObject
+ (NSArray *)compressionOptionsIdentifiersForMediaType:(NSString *)mediaType;
+ (nullable id)compressionOptionsWithIdentifier:(NSString *)identifier;
- (nullable NSString *)mediaType;
- (NSString *)localizedDisplayName;
- (nullable NSString *)localizedCompressionOptionsSummary;
- (BOOL)isEqualToCompressionOptions:(QTCompressionOptions *)compressionOptions;
@end

NS_ASSUME_NONNULL_END
