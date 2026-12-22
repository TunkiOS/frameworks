// Placeholder bodies for what QuickLookThumbnailing declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <QuickLookThumbnailing/QuickLookThumbnailing.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "QuickLookThumbnailing: %s is not implemented\n", name);
    abort();
}


@implementation QLFileThumbnailRequest
- (CGSize)maximumSize { Stop(__func__); }
- (CGSize)minimumSize { Stop(__func__); }
- (CGFloat)scale { Stop(__func__); }
- (NSURL *)fileURL { Stop(__func__); }
@end

@implementation QLThumbnailGenerationRequest
- (nonnull instancetype)initWithFileAtURL:(nonnull NSURL *)url size:(CGSize)size scale:(CGFloat)scale representationTypes:(QLThumbnailGenerationRequestRepresentationTypes)representationTypes { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (void)setContentType:(UTType *)value { Stop(__func__); }
- (CGFloat)minimumDimension { Stop(__func__); }
- (void)setMinimumDimension:(CGFloat)value { Stop(__func__); }
- (BOOL)iconMode { Stop(__func__); }
- (void)setIconMode:(BOOL)value { Stop(__func__); }
- (CGSize)size { Stop(__func__); }
- (CGFloat)scale { Stop(__func__); }
- (QLThumbnailGenerationRequestRepresentationTypes)representationTypes { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation QLThumbnailGenerator
+ (QLThumbnailGenerator *)sharedGenerator { Stop(__func__); }
- (void)generateBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request completionHandler:(nonnull void (^)(QLThumbnailRepresentation * _Nullable __strong, NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)generateRepresentationsForRequest:(nonnull QLThumbnailGenerationRequest *)request updateHandler:(void (^ _Nullable)(QLThumbnailRepresentation * _Nullable __strong, QLThumbnailRepresentationType, NSError * _Nullable))updateHandler { Stop(__func__); }
- (void)cancelRequest:(nonnull QLThumbnailGenerationRequest *)request { Stop(__func__); }
- (void)saveBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request toFileAtURL:(nonnull NSURL *)fileURL asContentType:(nonnull UTType *)contentType completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
- (void)saveBestRepresentationForRequest:(nonnull QLThumbnailGenerationRequest *)request toFileAtURL:(nonnull NSURL *)fileURL withContentType:(nonnull NSString *)contentType completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation QLThumbnailProvider
- (void)provideThumbnailForFileRequest:(nonnull QLFileThumbnailRequest *)request completionHandler:(nonnull void (^)(QLThumbnailReply * _Nullable __strong, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation QLThumbnailReply
- (NSString *)extensionBadge { Stop(__func__); }
- (void)setExtensionBadge:(NSString *)value { Stop(__func__); }
+ (nonnull instancetype)replyWithContextSize:(CGSize)contextSize drawingBlock:(nonnull BOOL (^)(CGContextRef _Nonnull))drawingBlock { Stop(__func__); }
+ (nonnull instancetype)replyWithContextSize:(CGSize)contextSize currentContextDrawingBlock:(nonnull BOOL (^)(void))drawingBlock { Stop(__func__); }
+ (nonnull instancetype)replyWithImageFileURL:(nonnull NSURL *)fileURL { Stop(__func__); }
@end

@implementation QLThumbnailRepresentation
- (QLThumbnailRepresentationType)type { Stop(__func__); }
- (CGImageRef)CGImage { Stop(__func__); }
- (NSImage *)NSImage { Stop(__func__); }
- (CGRect)contentRect { Stop(__func__); }
@end
