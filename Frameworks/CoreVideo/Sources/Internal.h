// What the sources of Core Video share.
#import <CoreVideo/CoreVideo.h>
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurfaceRef.h>
#import <os/lock.h>

#define HIDDEN __attribute__((visibility("hidden")))

NS_ASSUME_NONNULL_BEGIN

/// A pixel format, by its description. Written in Swift, over the private module.
HIDDEN @interface CVXFormat : NSObject
+ (nullable instancetype)formatForCode:(OSType)code;
/// Makes a format known, or known by another description.
+ (void)registerDescription:(NSDictionary *)description code:(OSType)code;
+ (NSArray<NSNumber *> *)allCodes;
+ (NSString *)textForCode:(OSType)code;
@property (readonly) OSType code;
/// The dictionary of the format's properties.
@property (readonly) NSDictionary *details;
@end

/// Where the pixels of a picture are in its memory. Written in Swift, over the private module.
HIDDEN @interface CVXLayout : NSObject
/// Nil, with the reason, if there is no such memory.
+ (nullable instancetype)layoutForFormat:(CVXFormat *)format
                                   width:(size_t)width
                                  height:(size_t)height
                              attributes:(nullable NSDictionary *)attributes
                                  result:(CVReturn *)result;
@property (readonly) BOOL isPlanar;
@property (readonly) NSInteger planeCount, bytesPerRow, dataSize, allocationSize, baseOffset;
/// Those on the left, on the right, at the top and at the bottom.
@property (readonly) NSArray<NSNumber *> *edgeNumbers;
/// What the memory starts with.
@property (readonly) NSData *header;
/// The planes. A picture without planes has one here too.
- (NSInteger)widthOfPlane:(NSInteger)plane;
- (NSInteger)heightOfPlane:(NSInteger)plane;
- (NSInteger)bytesPerRowOfPlane:(NSInteger)plane;
- (NSInteger)offsetOfPlane:(NSInteger)plane;
- (NSInteger)bytesPerBlockOfPlane:(NSInteger)plane;
- (NSInteger)blockWidthOfPlane:(NSInteger)plane;
/// Repeats the outermost pixels of a plane over its edges.
- (void)fillEdgesOfPlane:(NSInteger)plane around:(void *)first;
@end

/// Rules that need no object. Written in Swift, over the private module.
HIDDEN @interface CVXRules : NSObject
+ (nullable NSDictionary *)resolveAttributes:(NSArray<NSDictionary *> *)attributes result:(CVReturn *)result;
+ (BOOL)attributesNeedSurface:(nullable NSDictionary *)attributes;
/// The first format that attributes ask for.
+ (nullable NSNumber *)formatInAttributes:(nullable NSDictionary *)attributes;
+ (BOOL)attributes:(NSDictionary *)attributes
        allowWidth:(size_t)width
            height:(size_t)height
              code:(OSType)code
              rows:(NSArray<NSNumber *> *)rows
           offsets:(NSArray<NSNumber *> *)offsets
          isPlanar:(BOOL)isPlanar
             edges:(NSArray<NSNumber *> *)edges
           surface:(BOOL)surface;
/// The kinds are 0 for primaries, 1 for transfer functions and 2 for matrices.
+ (nullable NSString *)nameOfCodePoint:(NSInteger)number kind:(NSInteger)kind;
+ (NSInteger)codePointOfName:(nullable NSString *)name kind:(NSInteger)kind;
/// The rectangle to be seen of a picture, and the size to show it with, from what is attached to it.
+ (CGRect)cleanRectOfSize:(CGSize)size aperture:(nullable id)aperture;
+ (CGSize)displaySizeOfSize:(CGSize)size
                   aperture:(nullable id)aperture
                pixelAspect:(nullable id)pixelAspect
                 dimensions:(nullable id)dimensions;
/// An ICC profile for the colors of a coded picture.
+ (NSData *)profileForPrimaries:(NSInteger)primaries transferFunction:(NSInteger)transferFunction gamma:(nullable NSNumber *)gamma;
/// 0 for a format that isn't for pictures.
+ (NSInteger)bytesPerPixelOfMetalFormat:(NSUInteger)format;
@end

/// The memory a pool keeps. Written in Swift, over the private module. The caller keeps two threads from using it at once.
HIDDEN @interface CVXShelf : NSObject
- (instancetype)initWithAttributes:(nullable NSDictionary *)attributes;
@property (readonly) NSInteger inUse, freeCount;
/// Counts one more, unless there are as many as the threshold. A negative threshold is none.
- (BOOL)takeWithThreshold:(NSInteger)threshold;
/// The memory for the one that was counted last, or nil if new memory is needed.
- (nullable id)memoryPassing:(BOOL(NS_NOESCAPE ^)(id memory))test;
- (void)giveBack:(nullable id)memory;
- (void)removeAged;
- (void)removeAll;
@end

/// When a display shows pictures. Written in Swift, over the private module.
HIDDEN @interface CVXClock : NSObject
- (instancetype)initWithRate:(double)rate frequency:(double)frequency;
@property (readonly) int64_t period;
- (uint64_t)refreshAfter:(uint64_t)time;
@end

/// The object behind CVBufferRef: something with attachments.
HIDDEN @interface CVXBuffer : NSObject
/// The Core Foundation type of the class's objects.
@property (class, readonly) CFTypeID typeID;
/// The dictionary of a mode, which is the same one as long as the buffer lives. Nil for other modes.
- (nullable NSDictionary *)attachmentsForMode:(CVAttachmentMode)mode;
- (nullable id)attachmentForKey:(NSString *)key mode:(nullable CVAttachmentMode *)mode;
- (void)setAttachment:(id)value forKey:(NSString *)key mode:(CVAttachmentMode)mode;
- (void)setAttachments:(NSDictionary *)values mode:(CVAttachmentMode)mode;
- (void)removeAttachmentForKey:(NSString *)key;
- (void)removeAllAttachments;
@end

/// The object behind CVImageBufferRef.
HIDDEN @interface CVXImage : CVXBuffer
@property (readonly) CGSize encodedSize;
/// Whether the first row is the top one.
@property (readonly) BOOL isFlipped;
@end

@class CVXPool;

/// The memory of pixel buffers, of which one after the other can use it.
HIDDEN @interface CVXMemory : NSObject
+ (nullable instancetype)memoryForLayout:(CVXLayout *)layout
                                  format:(CVXFormat *)format
                                   width:(size_t)width
                                  height:(size_t)height
                              attributes:(nullable NSDictionary *)attributes
                               allocator:(nullable CFAllocatorRef)allocator;
@property (readonly) CVXLayout *layout;
@property (readonly) CVXFormat *format;
@property (readonly) size_t width, height;
/// The start of it all.
@property (readonly) uint8_t *start;
@property (readonly, nullable) IOSurfaceRef surface;
@end

/// The object behind CVPixelBufferRef.
HIDDEN @interface CVXPixelBuffer : CVXImage
/// One with memory of its own, or with that of a pool.
- (instancetype)initWithMemory:(CVXMemory *)memory attributes:(nullable NSDictionary *)attributes pool:(nullable CVXPool *)pool;
@property (readonly) size_t width, height;
@property (readonly) OSType code;
@property (readonly, nullable) IOSurfaceRef surface;
@property (readonly) BOOL isPlanar;
@property (readonly) size_t planeCount, bytesPerRow, dataSize;
/// Those on the left, on the right, at the top and at the bottom.
@property (readonly) NSArray<NSNumber *> *edges;
@property (readonly) NSDictionary *creationAttributes;
@property (readonly) BOOL isLocked;
/// The start of the memory that is told of.
@property (readonly, nullable) void *base;
- (CVReturn)lock:(CVPixelBufferLockFlags)flags;
- (CVReturn)unlock:(CVPixelBufferLockFlags)flags;
@end

/// The object behind CVPixelBufferPoolRef.
HIDDEN @interface CVXPool : NSObject
@property (readonly, nullable) NSDictionary *attributes;
@property (readonly) NSDictionary *bufferAttributes;
- (void)takeBack:(CVXMemory *)memory;
@end

/// The object for a buffer, or nil if it is of another kind. It is returned retained so that no pool of the caller's keeps a buffer
/// longer than the caller does.
HIDDEN CVXBuffer *_Nullable CVXBufferOf(CVBufferRef _Nullable buffer) NS_RETURNS_RETAINED;
HIDDEN CVXImage *_Nullable CVXImageOf(CVBufferRef _Nullable buffer) NS_RETURNS_RETAINED;
HIDDEN CVXPixelBuffer *_Nullable CVXPixelBufferOf(CVBufferRef _Nullable buffer) NS_RETURNS_RETAINED;
/// Any object, or nil if it is of another class. Retained like those.
HIDDEN id _Nullable CVXObject(const void *_Nullable reference, Class kind) NS_RETURNS_RETAINED;
/// The Core Foundation type with a name, which is made the first time.
HIDDEN CFTypeID CVXType(const char *name, CFTypeID *type);
/// A new buffer in the attributes' format.
HIDDEN CVReturn CVXCreatePixelBuffer(size_t width, size_t height, OSType code, NSDictionary *_Nullable attributes, CVXMemory *_Nullable __strong *_Nonnull out);

NS_ASSUME_NONNULL_END
