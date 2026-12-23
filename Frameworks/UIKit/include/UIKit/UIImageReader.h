#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

@class UIImage;

/// How an image reader decodes: whether it keeps brighter-than-white values,
/// prepares images for display, makes thumbnails, and the resolution of
/// documents without one.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIImageReaderConfiguration : NSObject <NSCopying>
/// Whether high dynamic range content is kept; on at first.
@property (nonatomic, readwrite, assign) BOOL prefersHighDynamicRange;
/// Whether images come back decoded and ready to draw.
@property (nonatomic, readwrite, assign) BOOL preparesImagesForDisplay;
/// A size the images are scaled to fit, keeping their aspect; zero for none.
@property (nonatomic, readwrite, assign) CGSize preferredThumbnailSize;
/// The resolution for content that gives none; 0 for the default.
@property (nonatomic, readwrite, assign) CGFloat pixelsPerInch;
@end

/// Reads images from data and files the way its configuration says.
API_AVAILABLE(ios(17.0)) API_UNAVAILABLE(watchos) NS_REFINED_FOR_SWIFT
@interface UIImageReader : NSObject
/// A shared reader with the default configuration.
@property (class, readonly, strong) UIImageReader *defaultReader;
/// A reader with a copy of a configuration.
+ (instancetype)readerWithConfiguration:(UIImageReaderConfiguration *)configuration;
/// A copy of the reader's configuration.
@property (nonatomic, readonly, copy) UIImageReaderConfiguration *configuration;
/// The image of a file, or nil when it holds none.
- (nullable UIImage *)imageWithContentsOfFileURL:(NSURL *)url;
/// The image of data, or nil when it holds none.
- (nullable UIImage *)imageWithData:(NSData *)data;
/// Reads a file off the calling thread and hands the image to the block.
- (void)imageWithContentsOfFileURL:(NSURL *)url completion:(void (^)(UIImage *_Nullable))completion;
/// Reads data off the calling thread and hands the image to the block.
- (void)imageWithData:(NSData *)data completion:(void (^)(UIImage *_Nullable))completion;
@end

NS_ASSUME_NONNULL_END
