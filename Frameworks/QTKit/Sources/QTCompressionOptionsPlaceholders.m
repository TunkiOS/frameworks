// The members of QTCompressionOptions.h that are not written yet. Each stops the program when it is called.
#import <AppKit/AppKit.h>
#import <QTKit/QTKit.h>

extern void QTKitPlaceholder(const char *name) __attribute__((noreturn, visibility("hidden")));

@implementation QTCompressionOptions

+ (NSArray *)compressionOptionsIdentifiersForMediaType:(NSString *)mediaType { QTKitPlaceholder("+[QTCompressionOptions compressionOptionsIdentifiersForMediaType:]"); }
+ (id)compressionOptionsWithIdentifier:(NSString *)identifier { QTKitPlaceholder("+[QTCompressionOptions compressionOptionsWithIdentifier:]"); }
- (NSString *)mediaType { QTKitPlaceholder("-[QTCompressionOptions mediaType]"); }
- (NSString *)localizedDisplayName { QTKitPlaceholder("-[QTCompressionOptions localizedDisplayName]"); }
- (NSString *)localizedCompressionOptionsSummary { QTKitPlaceholder("-[QTCompressionOptions localizedCompressionOptionsSummary]"); }
- (BOOL)isEqualToCompressionOptions:(QTCompressionOptions *)compressionOptions { QTKitPlaceholder("-[QTCompressionOptions isEqualToCompressionOptions:]"); }

@end
