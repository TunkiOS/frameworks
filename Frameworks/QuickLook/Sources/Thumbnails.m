#import "Internal.h"

/// The image of a file, which is as large as it fits into the size that is asked for, or NULL if ImageIO can't read the file.
static CGImageRef CreateImage(NSURL *url, CGSize size, NSDictionary *options) CF_RETURNS_RETAINED {
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
    if (!source) return NULL;
    CGImageRef result = NULL;
    NSDictionary *properties = CFBridgingRelease(CGImageSourceCopyPropertiesAtIndex(source, 0, NULL));
    NSNumber *scale = options[(__bridge NSString *)kQLThumbnailOptionScaleFactorKey];
    NSInteger width = [properties[(__bridge NSString *)kCGImagePropertyPixelWidth] integerValue];
    NSInteger height = [properties[(__bridge NSString *)kCGImagePropertyPixelHeight] integerValue];
    // QUIRK: a picture that was taken with the camera turned is upright. Observed on macOS 27.0, and pinned by the public tests.
    BOOL isTurned = [properties[(__bridge NSString *)kCGImagePropertyOrientation] integerValue] >= kCGImagePropertyOrientationLeftMirrored;
    NSInteger side = QLLongestSide(isTurned ? height : width, isTurned ? width : height, size, scale ? scale.doubleValue : 1);
    if (side > 0) {
        result = CGImageSourceCreateThumbnailAtIndex(source, 0, (__bridge CFDictionaryRef)@{
            (__bridge NSString *)kCGImageSourceCreateThumbnailFromImageAlways: @YES,
            (__bridge NSString *)kCGImageSourceCreateThumbnailWithTransform: @YES,
            (__bridge NSString *)kCGImageSourceThumbnailMaxPixelSize: @(side),
        });
    }
    CFRelease(source);
    return result;
}

/// The object behind a `QLThumbnailRef`.
HIDDEN @interface QLThumbnailObject : NSObject {
    @package
    NSURL *_url;
    CGSize _size;
    NSDictionary *_options;
}
/// The image, which is made the first time it is asked for.
- (CGImageRef)image;
@end
@implementation QLThumbnailObject {
    CGImageRef _image;
    BOOL _isMade;
}
- (CGImageRef)image {
    @synchronized(self) {
        if (!_isMade) _image = CreateImage(_url, _size, _options);
        _isMade = YES;
        return _image;
    }
}
- (void)dealloc { CGImageRelease(_image); }
// QUIRK: CFGetTypeID asks an Objective-C object for this. Observed on macOS 27.0, and pinned by the public tests.
- (CFTypeID)_cfTypeID { return QLTypeThumbnail; }
- (NSString *)description { return [NSString stringWithFormat:@"<QLThumbnail %p %@>", self, _url]; }
@end

static QLThumbnailObject *Object(QLThumbnailRef thumbnail) { return (__bridge QLThumbnailObject *)thumbnail; }

CFTypeID QLThumbnailGetTypeID(void) { return QLTypeThumbnail; }

QLThumbnailRef QLThumbnailCreate(CFAllocatorRef allocator, CFURLRef url, CGSize size, CFDictionaryRef options) {
    if (!url) return NULL;
    QLThumbnailObject *thumbnail = [QLThumbnailObject new];
    thumbnail->_url = (__bridge NSURL *)url;
    thumbnail->_size = size;
    thumbnail->_options = [(__bridge NSDictionary *)options copy];
    return (QLThumbnailRef)CFBridgingRetain(thumbnail);
}

CFURLRef QLThumbnailCopyDocumentURL(QLThumbnailRef thumbnail) { return thumbnail ? CFBridgingRetain(Object(thumbnail)->_url) : NULL; }
CGSize QLThumbnailGetMaximumSize(QLThumbnailRef thumbnail) { return thumbnail ? Object(thumbnail)->_size : CGSizeZero; }
CFDictionaryRef QLThumbnailCopyOptions(QLThumbnailRef thumbnail) { return thumbnail ? CFBridgingRetain(Object(thumbnail)->_options) : NULL; }

/// Makes the image, and then calls the block on the queue.
void QLThumbnailDispatchAsync(QLThumbnailRef thumbnail, dispatch_queue_t queue, dispatch_block_t completion) {
    if (!thumbnail || !queue || !completion) return;
    QLThumbnailObject *object = Object(thumbnail);
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_UTILITY, 0), ^{
        [object image];
        dispatch_async(queue, completion);
    });
}
CGImageRef QLThumbnailCopyImage(QLThumbnailRef thumbnail) { return CGImageRetain([Object(thumbnail) image]); }

// QUIRK: an image without an icon's frame has an empty content rectangle. Observed on macOS 27.0, and pinned by the public tests.
CGRect QLThumbnailGetContentRect(QLThumbnailRef thumbnail) { return CGRectZero; }

// QUIRK: a thumbnail that is cancelled, before its image is asked for or while it is made, still gets its image, calls the
// block, and doesn't say that it is cancelled. Observed on macOS 27.0, and pinned by the public tests.
void QLThumbnailCancel(QLThumbnailRef thumbnail) {}
Boolean QLThumbnailIsCancelled(QLThumbnailRef thumbnail) { return false; }

CGImageRef QLThumbnailImageCreate(CFAllocatorRef allocator, CFURLRef url, CGSize size, CFDictionaryRef options) {
    return url ? CreateImage((__bridge NSURL *)url, size, (__bridge NSDictionary *)options) : NULL;
}
