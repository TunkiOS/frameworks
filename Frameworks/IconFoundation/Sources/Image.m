#import <IconFoundation/IFImage.h>
#import <ImageIO/ImageIO.h>

@implementation IFImage {
    CGImageRef _image;
    CGSize _iconSize;
}

- (instancetype)initWithCGImage:(CGImageRef)image scale:(double)scale minimumSize:(CGSize)size placeholder:(BOOL)isPlaceholder {
    if ((self = [super init])) {
        _image = CGImageRetain(image);
        _scale = scale;
        _minimumSize = size;
        _placeholder = isPlaceholder;
        _iconSize = self.size;
    }
    return self;
}
- (instancetype)initWithCGImage:(CGImageRef)image scale:(double)scale {
    return [self initWithCGImage:image scale:scale minimumSize:CGSizeZero placeholder:NO];
}
// QUIRK: a file that can't be read makes an object without a picture, not nil. Observed on macOS 27.0, and pinned by the public tests ("files").
- (instancetype)initWithContentsOfURL:(NSURL *)url scale:(double)scale {
    CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL);
    CGImageRef image = source ? CGImageSourceCreateImageAtIndex(source, 0, NULL) : NULL;
    if (source) CFRelease(source);
    self = [self initWithCGImage:image scale:scale];
    CGImageRelease(image);
    return self;
}
- (instancetype)initWithContentsOfURL:(NSURL *)url { return [self initWithContentsOfURL:url scale:1]; }
- (void)dealloc { CGImageRelease(_image); }

- (CGImageRef)CGImage { return _image; }
- (CGSize)pixelSize { return CGSizeMake(CGImageGetWidth(_image), CGImageGetHeight(_image)); }
- (CGSize)size {
    CGSize pixels = self.pixelSize;
    return _scale > 0 ? CGSizeMake(pixels.width / _scale, pixels.height / _scale) : pixels;
}
- (double)dimension { return MAX(self.size.width, self.size.height); }
- (CGSize)iconSize { return _iconSize; }
- (void)setIconSize:(CGSize)size { _iconSize = size; }

- (NSString *)description { return [NSString stringWithFormat:@"<IFImage %p> CGImage: %@", self, (__bridge id)_image]; }

@end
