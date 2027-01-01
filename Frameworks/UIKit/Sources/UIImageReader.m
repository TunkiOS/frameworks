#import <UIKit/UIKit.h>
#import <ImageIO/ImageIO.h>

// Image readers: a thumbnail made by ImageIO when the configuration asks for
// one, else decoding through UIImage, then a decoded copy if the
// configuration asks.

@implementation UIImageReaderConfiguration

- (instancetype)init {
    if ((self = [super init])) {
        // QUIRK: a new configuration prefers high dynamic range; observed on
        // Mac Catalyst 27.0, pinned by runImageExtrasTests.
        _prefersHighDynamicRange = YES;
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    UIImageReaderConfiguration *copy = [[[self class] allocWithZone:zone] init];
    copy.prefersHighDynamicRange = self.prefersHighDynamicRange;
    copy.preparesImagesForDisplay = self.preparesImagesForDisplay;
    copy.preferredThumbnailSize = self.preferredThumbnailSize;
    copy.pixelsPerInch = self.pixelsPerInch;
    return copy;
}

@end

// QUIRK: a preferred thumbnail size is not a box the image is fitted in. Unless one of its
// lengths is zero or below, the larger one, without its fraction, is the most pixels the
// thumbnail's longer side may have, whatever the other length is; an image no longer than that
// is read at full size, as it is when the larger length is below one. A thumbnail has scale 1.
// Observed by reading 40 by 20 pixel PNG data with readers of several sizes on Mac Catalyst 27.0
// (10 by 10 gives 10 by 5, 4 by 30 gives 30 by 15, 10.5 by 3.25 gives 10 by 5, 100 by 100,
// 5 by 0 and 0.25 by 0.5 give 40 by 20), pinned by runImageReaderReflectionTests.
//
// QUIRK: a length that is not a number is not zero or below, so it does not stop thumbnails,
// and the larger length is the height if the height is at least the width, else the width: a
// width that is not a number is the limit, which then counts as nothing, and a height that is
// not a number leaves the width the limit. A length too large to count limits nothing. Observed
// the same way on Mac Catalyst 27.0 (a width that is not a number with 5 gives 40 by 20, 5 with
// a height that is not a number gives 5 by 2, an endless width with 5 gives 40 by 20), pinned by
// runImageReaderReflectionTests.
//
// QUIRK: a thumbnail is not turned as the data's orientation says; it has the orientation the
// image read at full size has, so its size in points has the sides the full image's has.
// Observed by reading 40 by 20 pixel JPEG data written with each of the eight orientations with
// a 10 by 10 reader on Mac Catalyst 27.0 (orientation 6 gives 10 by 5 pixels, turned right,
// 5 by 10 points), pinned by runImageReaderReflectionTests.
/// The thumbnail a preferred size asks for; nil if it asks for none or the data holds no image.
static UIImage *UIImageReaderThumbnail(NSData *data, CGSize preferred) {
    if (preferred.width <= 0 || preferred.height <= 0) return nil;
    CGFloat longest = preferred.height >= preferred.width ? preferred.height : preferred.width;
    if (!(longest >= 1)) return nil;
    // No image has a side this long, so a longer limit asks for the same.
    NSInteger limit = longest >= (CGFloat)INT32_MAX ? INT32_MAX : (NSInteger)longest;
    CGImageSourceRef source = CGImageSourceCreateWithData((__bridge CFDataRef)data, NULL);
    if (source == NULL) return nil;
    UIImage *made = nil;
    if (CGImageSourceGetCount(source) > 0) {
        NSDictionary *options = @{
            (__bridge NSString *)kCGImageSourceCreateThumbnailFromImageAlways: @YES,
            (__bridge NSString *)kCGImageSourceCreateThumbnailFromImageIfAbsent: @YES,
            (__bridge NSString *)kCGImageSourceCreateThumbnailWithTransform: @NO,
            (__bridge NSString *)kCGImageSourceThumbnailMaxPixelSize: @(limit),
        };
        CGImageRef thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, (__bridge CFDictionaryRef)options);
        if (thumbnail != NULL) {
            // The thumbnail is not turned, so it keeps the orientation the full image is given.
            made = [UIImage imageWithCGImage:thumbnail scale:1 orientation:[UIImage imageWithData:data].imageOrientation];
            CGImageRelease(thumbnail);
        }
    }
    CFRelease(source);
    return made;
}

@implementation UIImageReader {
    UIImageReaderConfiguration *_configuration;
}

+ (UIImageReader *)defaultReader {
    static UIImageReader *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [self readerWithConfiguration:[UIImageReaderConfiguration new]]; });
    return shared;
}

// A reader made with init reads as one made with a new configuration does.
- (instancetype)init {
    if ((self = [super init])) _configuration = [UIImageReaderConfiguration new];
    return self;
}

+ (instancetype)readerWithConfiguration:(UIImageReaderConfiguration *)configuration {
    UIImageReader *reader = [[self alloc] init];
    reader->_configuration = [configuration copy];
    return reader;
}

- (UIImageReaderConfiguration *)configuration { return [_configuration copy]; }

- (UIImage *)imageWithContentsOfFileURL:(NSURL *)url {
    NSData *data = [NSData dataWithContentsOfURL:url];
    return data ? [self imageWithData:data] : nil;
}

- (UIImage *)imageWithData:(NSData *)data {
    UIImage *thumbnail = UIImageReaderThumbnail(data, _configuration.preferredThumbnailSize);
    if (thumbnail != nil) return thumbnail;
    UIImage *image = [UIImage imageWithData:data];
    return _configuration.preparesImagesForDisplay ? [image imageByPreparingForDisplay] : image;
}

- (void)imageWithContentsOfFileURL:(NSURL *)url completion:(void (^)(UIImage *))completion {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ completion([self imageWithContentsOfFileURL:url]); });
}

- (void)imageWithData:(NSData *)data completion:(void (^)(UIImage *))completion {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ completion([self imageWithData:data]); });
}

@end
