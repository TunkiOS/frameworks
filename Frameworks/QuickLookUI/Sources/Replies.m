#import "Internal.h"

__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"PDFKit\"");
__asm__(".linker_option \"-framework\", \"QuickLook\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

/// No process makes previews for others here, so that nothing makes a request with a file.
@implementation QLFilePreviewRequest
@end

@implementation QLPreviewProvider
- (void)beginRequestWithExtensionContext:(NSExtensionContext *)context {
    [context cancelRequestWithError:[NSError errorWithDomain:NSCocoaErrorDomain code:NSFeatureUnsupportedError userInfo:nil]];
}
@end

@implementation QLPreviewReplyAttachment
- (instancetype)initWithData:(NSData *)data contentType:(UTType *)contentType {
    if ((self = [super init])) {
        _data = data;
        _contentType = contentType;
    }
    return self;
}
@end

@implementation QLPreviewReply {
    /// What makes the preview, which waits for somebody who asks for it.
    id _source;
}
- (instancetype)initWithSource:(id)source {
    if ((self = [super init])) {
        _source = [source copy];
        _stringEncoding = NSUTF8StringEncoding;
        _attachments = @{};
        _title = @"";
    }
    return self;
}
- (instancetype)initWithContextSize:(CGSize)size isBitmap:(BOOL)isBitmap drawingBlock:(BOOL (^)(CGContextRef, QLPreviewReply *, NSError **))block { return [self initWithSource:block]; }
- (instancetype)initWithFileURL:(NSURL *)url { return [self initWithSource:url]; }
- (instancetype)initWithDataOfContentType:(UTType *)type contentSize:(CGSize)size dataCreationBlock:(NSData * (^)(QLPreviewReply *, NSError **))block { return [self initWithSource:block]; }
- (instancetype)initForPDFWithPageSize:(CGSize)size documentCreationBlock:(PDFDocument * (^)(QLPreviewReply *, NSError **))block { return [self initWithSource:block]; }
@end

@implementation NSURL (QLPreviewConvenienceAdditions)
- (NSURL *)previewItemURL { return self; }
@end
