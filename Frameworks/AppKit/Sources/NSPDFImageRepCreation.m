#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@implementation NSPDFImageRep (NSPDFImageRepCreation)

+ (nullable instancetype)imageRepWithData:(NSData *)pdfData {
    return [[self alloc] initWithData:pdfData];
}

@end

NS_ASSUME_NONNULL_END
#endif
