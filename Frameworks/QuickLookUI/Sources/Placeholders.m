// Placeholder bodies for what QuickLookUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <QuickLookUI/QuickLookUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"PDFKit\"");
__asm__(".linker_option \"-framework\", \"QuickLook\"");
__asm__(".linker_option \"-framework\", \"UniformTypeIdentifiers\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "QuickLookUI: %s is not implemented\n", name);
    abort();
}


@implementation QLFilePreviewRequest
- (NSURL *)fileURL { Stop(__func__); }
@end

@implementation QLPreviewPanel
+ (QLPreviewPanel *)sharedPreviewPanel { Stop(__func__); }
+ (BOOL)sharedPreviewPanelExists { Stop(__func__); }
- (id)currentController { Stop(__func__); }
- (void)updateController { Stop(__func__); }
- (id<QLPreviewPanelDataSource>)dataSource { Stop(__func__); }
- (void)setDataSource:(id<QLPreviewPanelDataSource>)value { Stop(__func__); }
- (void)reloadData { Stop(__func__); }
- (void)refreshCurrentPreviewItem { Stop(__func__); }
- (NSInteger)currentPreviewItemIndex { Stop(__func__); }
- (void)setCurrentPreviewItemIndex:(NSInteger)value { Stop(__func__); }
- (id<QLPreviewItem>)currentPreviewItem { Stop(__func__); }
- (id)displayState { Stop(__func__); }
- (void)setDisplayState:(id)value { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (void)setDelegate:(id)value { Stop(__func__); }
- (BOOL)enterFullScreenMode:(NSScreen *)screen withOptions:(NSDictionary *)options { Stop(__func__); }
- (void)exitFullScreenModeWithOptions:(NSDictionary *)options { Stop(__func__); }
- (BOOL)isInFullScreenMode { Stop(__func__); }
@end

@implementation QLPreviewProvider
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation QLPreviewReply
- (NSStringEncoding)stringEncoding { Stop(__func__); }
- (void)setStringEncoding:(NSStringEncoding)value { Stop(__func__); }
- (NSDictionary<NSString *,QLPreviewReplyAttachment *> *)attachments { Stop(__func__); }
- (void)setAttachments:(NSDictionary<NSString *,QLPreviewReplyAttachment *> *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (nonnull instancetype)initWithContextSize:(CGSize)contextSize isBitmap:(BOOL)isBitmap drawingBlock:(nonnull BOOL (^)(CGContextRef _Nonnull, QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))drawingBlock { Stop(__func__); }
- (nonnull instancetype)initWithFileURL:(nonnull NSURL *)fileURL { Stop(__func__); }
- (nonnull instancetype)initWithDataOfContentType:(nonnull UTType *)contentType contentSize:(CGSize)contentSize dataCreationBlock:(nonnull NSData * _Nullable (^)(QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))dataCreationBlock { Stop(__func__); }
- (nonnull instancetype)initForPDFWithPageSize:(CGSize)defaultPageSize documentCreationBlock:(nonnull PDFDocument * _Nullable (^)(QLPreviewReply * _Nonnull __strong, NSError * _Nullable * _Nullable))documentCreationBlock { Stop(__func__); }
@end

@implementation QLPreviewReplyAttachment
- (NSData *)data { Stop(__func__); }
- (UTType *)contentType { Stop(__func__); }
- (nonnull instancetype)initWithData:(nonnull NSData *)data contentType:(nonnull UTType *)contentType { Stop(__func__); }
@end

@implementation QLPreviewView
- (id)initWithFrame:(NSRect)frame style:(QLPreviewViewStyle)style { Stop(__func__); }
- (id)initWithFrame:(NSRect)frame { Stop(__func__); }
- (id<QLPreviewItem>)previewItem { Stop(__func__); }
- (void)setPreviewItem:(id<QLPreviewItem>)value { Stop(__func__); }
- (void)refreshPreviewItem { Stop(__func__); }
- (id)displayState { Stop(__func__); }
- (void)setDisplayState:(id)value { Stop(__func__); }
- (void)close { Stop(__func__); }
- (BOOL)shouldCloseWithWindow { Stop(__func__); }
- (void)setShouldCloseWithWindow:(BOOL)value { Stop(__func__); }
- (BOOL)autostarts { Stop(__func__); }
- (void)setAutostarts:(BOOL)value { Stop(__func__); }
@end
