#import <UIKit/UIKit.h>

// Image readers: decoding through UIImage, then a thumbnail or a decoded
// copy as the configuration asks.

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

@implementation UIImageReader {
    UIImageReaderConfiguration *_configuration;
}

+ (UIImageReader *)defaultReader {
    static UIImageReader *shared;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ shared = [self readerWithConfiguration:[UIImageReaderConfiguration new]]; });
    return shared;
}

+ (instancetype)readerWithConfiguration:(UIImageReaderConfiguration *)configuration {
    UIImageReader *reader = [[self alloc] init];
    reader->_configuration = [configuration copy];
    return reader;
}

- (UIImageReaderConfiguration *)configuration { return [_configuration copy]; }

/// The image as the configuration wants it: fitted to the thumbnail size,
/// or decoded for display.
- (UIImage *)finished:(UIImage *)image {
    if (image == nil) return nil;
    CGSize thumbnail = _configuration.preferredThumbnailSize;
    if (thumbnail.width > 0 && thumbnail.height > 0) return [image imageByPreparingThumbnailOfSize:thumbnail];
    if (_configuration.preparesImagesForDisplay) return [image imageByPreparingForDisplay];
    return image;
}

- (UIImage *)imageWithContentsOfFileURL:(NSURL *)url {
    NSData *data = [NSData dataWithContentsOfURL:url];
    return data ? [self imageWithData:data] : nil;
}

- (UIImage *)imageWithData:(NSData *)data { return [self finished:[UIImage imageWithData:data]]; }

- (void)imageWithContentsOfFileURL:(NSURL *)url completion:(void (^)(UIImage *))completion {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ completion([self imageWithContentsOfFileURL:url]); });
}

- (void)imageWithData:(NSData *)data completion:(void (^)(UIImage *))completion {
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{ completion([self imageWithData:data]); });
}

@end
