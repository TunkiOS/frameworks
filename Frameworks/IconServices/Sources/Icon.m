#import <IconServices/IconServices.h>
#import <IconFoundation/IconFoundation.h>
#import <ImageIO/ImageIO.h>

#define HIDDEN __attribute__((visibility("hidden")))

/// The kinds of icon. `ISIcon` itself draws nothing.
HIDDEN @interface ISBundleIcon : ISIcon
@end
HIDDEN @interface ISLayersIcon : ISIcon
@end

/// The largest side of a picture in pixels.
static const double largestSide = 4096;

/// The picture of some that is best for a width in pixels: the smallest that is large enough, or else the largest.
static CGImageRef Best(NSArray<IFImage *> *images, double width) {
    IFImage *best = nil;
    for (IFImage *image in images) {
        double mine = image.pixelSize.width, other = best.pixelSize.width;
        if (!image.CGImage) continue;
        if (!best || (mine >= width ? other < width || mine < other : mine > other)) best = image;
    }
    return best.CGImage;
}

@implementation ISIcon {
    @package
    NSString *_identifier;
    NSArray<ISIconLayerGroup *> *_groups;
    /// The pictures that were made, if the icon can't change, as the layers of one can.
    NSMutableDictionary<ISImageDescriptor *, IFImage *> *_made;
}

- (instancetype)initWithBundleIdentifier:(NSString *)identifier {
    ISIcon *icon = [[ISBundleIcon alloc] init];
    icon->_identifier = [identifier copy];
    icon->_made = [NSMutableDictionary dictionary];
    return self = (id)icon;
}
- (instancetype)initWithTypeIdentifier:(NSString *)identifier layerGroups:(NSArray<ISIconLayerGroup *> *)groups {
    ISIcon *icon = [[ISLayersIcon alloc] init];
    icon->_identifier = [identifier copy];
    icon->_groups = [groups copy];
    return self = (id)icon;
}

/// Draws the icon over a size in pixels, and returns whether there was anything to draw.
- (BOOL)drawInContext:(CGContextRef)context rect:(CGRect)rect descriptor:(ISImageDescriptor *)descriptor { return NO; }

- (IFImage *)imageForDescriptor:(ISImageDescriptor *)descriptor {
    @synchronized(self) {
        IFImage *made = _made[descriptor];
        if (made && !descriptor.ignoreCache) return made;
        double width = round(descriptor.size.width * descriptor.scale), height = round(descriptor.size.height * descriptor.scale);
        if (!(width >= 1 && height >= 1 && width <= largestSide && height <= largestSide)) return nil;
        CGColorSpaceRef space = CGColorSpaceCreateDeviceRGB();
        CGContextRef context = CGBitmapContextCreate(NULL, (size_t)width, (size_t)height, 8, 0, space, (CGBitmapInfo)kCGImageAlphaPremultipliedLast);
        CGColorSpaceRelease(space);
        if (!context) return nil;
        CGContextSetInterpolationQuality(context, kCGInterpolationHigh);
        CGRect rect = CGRectMake(0, 0, width, height);
        if (![self drawInContext:context rect:rect descriptor:descriptor]) [self drawPlaceholderInContext:context rect:rect];
        CGImageRef picture = CGBitmapContextCreateImage(context);
        made = [[IFImage alloc] initWithCGImage:picture scale:descriptor.scale];
        CGImageRelease(picture);
        CGContextRelease(context);
        _made[descriptor] = made;
        return made;
    }
}

/// What an icon is that isn't found: a gray square with round corners.
- (void)drawPlaceholderInContext:(CGContextRef)context rect:(CGRect)rect {
    CGRect square = CGRectInset(rect, rect.size.width / 10, rect.size.height / 10);
    CGPathRef path = CGPathCreateWithRoundedRect(square, square.size.width / 4.5, square.size.height / 4.5, NULL);
    CGContextAddPath(context, path);
    CGPathRelease(path);
    CGContextSetRGBFillColor(context, 0.8, 0.8, 0.8, 1);
    CGContextFillPath(context);
}

- (IFImage *)prepareImageForDescriptor:(ISImageDescriptor *)descriptor { return [self imageForDescriptor:descriptor]; }
- (IFImage *)imageForSize:(CGSize)size scale:(double)scale {
    return [self imageForDescriptor:[[ISImageDescriptor alloc] initWithSize:size scale:scale]];
}
- (CGImageRef)CGImageForDescriptor:(ISImageDescriptor *)descriptor {
    // It has to outlive the object that holds it.
    CGImageRef picture = CGImageRetain([self imageForDescriptor:descriptor].CGImage);
    return picture ? (CGImageRef)CFAutorelease(picture) : NULL;
}
- (CGImageRef)CGImageForImageDescriptor:(ISImageDescriptor *)descriptor { return [self CGImageForDescriptor:descriptor]; }
// QUIRK: the block runs before the method returns. Observed on macOS 27.0, and pinned by the public tests ("icons").
- (void)getCGImageForImageDescriptor:(ISImageDescriptor *)descriptor completion:(void (^)(CGImageRef))completion {
    IFImage *image = [self imageForDescriptor:descriptor];
    completion(image.CGImage);
}

@end

@implementation ISBundleIcon {
    NSArray<IFImage *> *_images;
}

/// The pictures in the bundle's icon file.
- (NSArray<IFImage *> *)images {
    if (_images) return _images;
    NSMutableArray<IFImage *> *images = [NSMutableArray array];
    NSBundle *bundle = _identifier ? [NSBundle bundleWithIdentifier:_identifier] : nil;
    NSString *name = [bundle objectForInfoDictionaryKey:@"CFBundleIconFile"];
    if ([name isKindOfClass:NSString.class] && name.length) {
        NSURL *url = [bundle URLForResource:name withExtension:name.pathExtension.length ? nil : @"icns"];
        CGImageSourceRef source = url ? CGImageSourceCreateWithURL((__bridge CFURLRef)url, NULL) : NULL;
        for (size_t i = 0, count = source ? CGImageSourceGetCount(source) : 0; i < count; i++) {
            CGImageRef picture = CGImageSourceCreateImageAtIndex(source, i, NULL);
            if (picture) [images addObject:[[IFImage alloc] initWithCGImage:picture scale:1]];
            CGImageRelease(picture);
        }
        if (source) CFRelease(source);
    }
    return _images = images;
}

- (BOOL)drawInContext:(CGContextRef)context rect:(CGRect)rect descriptor:(ISImageDescriptor *)descriptor {
    CGImageRef picture = Best(self.images, rect.size.width);
    if (picture) CGContextDrawImage(context, rect, picture);
    return picture != NULL;
}

- (BOOL)isEqual:(id)object {
    if (![object isKindOfClass:ISBundleIcon.class]) return NO;
    ISBundleIcon *other = object;
    return _identifier == other->_identifier || [_identifier isEqual:other->_identifier];
}
- (NSUInteger)hash { return _identifier.hash; }
- (NSString *)description { return [NSString stringWithFormat:@"<ISIcon %p> BundleID: %@", self, _identifier]; }

@end

@implementation ISLayersIcon

- (BOOL)drawInContext:(CGContextRef)context rect:(CGRect)rect descriptor:(ISImageDescriptor *)descriptor {
    NSInteger appearance = descriptor.appearance;
    for (ISIconLayerGroup *group in _groups) {
        // A group is made opaque or not as a whole.
        CGContextSaveGState(context);
        CGContextSetAlpha(context, [group opacityForAppearance:appearance]);
        CGContextBeginTransparencyLayerWithRect(context, rect, NULL);
        for (ISIconLayerElement *layer in group.layers) {
            CGImageRef picture = Best(layer.images, rect.size.width);
            if (!picture) continue;
            CGColorRef color = [layer fillColorForAppearance:appearance].cgColor;
            CGContextSaveGState(context);
            CGContextSetAlpha(context, [layer opacityForAppearance:appearance]);
            CGContextBeginTransparencyLayerWithRect(context, rect, NULL);
            CGContextDrawImage(context, rect, picture);
            if (color) {
                CGContextSetBlendMode(context, kCGBlendModeSourceIn);
                CGContextSetFillColorWithColor(context, color);
                CGContextFillRect(context, rect);
            }
            CGContextEndTransparencyLayer(context);
            CGContextRestoreGState(context);
        }
        CGContextEndTransparencyLayer(context);
        CGContextRestoreGState(context);
    }
    return _groups.count > 0;
}

- (NSString *)description { return [NSString stringWithFormat:@"<ISIcon %p> Type: %@ LayerGroups: %@", self, _identifier, _groups]; }

@end
