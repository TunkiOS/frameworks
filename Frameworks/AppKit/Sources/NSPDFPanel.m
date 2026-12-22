#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

NS_ASSUME_NONNULL_BEGIN

@implementation NSPDFPanel

+ (NSPDFPanel *)panel {
    return [[self alloc] init];
}

/// Shows no options and offers the file as Untitled.
- (instancetype)init {
    if ((self = [super init])) {
        _defaultFileName = @"Untitled";
    }
    return self;
}

- (void)beginSheetWithPDFInfo:(NSPDFInfo *)pdfInfo modalForWindow:(nullable NSWindow *)docWindow completionHandler:(void (^)(NSInteger))completionHandler {
    NSSavePanel *panel = [NSSavePanel savePanel];
    panel.allowedContentTypes = @[UTTypePDF];
    panel.nameFieldStringValue = self.defaultFileName;
    panel.extensionHidden = pdfInfo.fileExtensionHidden;
    if (self.accessoryController != nil) panel.accessoryView = self.accessoryController.view;
    NSInteger chosen = [panel runModal] == NSModalResponseOK && panel.URL != nil ? 1 : 0;
    if (chosen) {
        pdfInfo.URL = panel.URL;
        pdfInfo.fileExtensionHidden = panel.extensionHidden;
        pdfInfo.tagNames = panel.tagNames ?: @[];
    }
    dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(chosen); });
}

@end

NS_ASSUME_NONNULL_END
#endif
