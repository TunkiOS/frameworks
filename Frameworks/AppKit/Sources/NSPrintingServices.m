#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <ApplicationServices/ApplicationServices.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-implementations"
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

static char PrintSettingsKey, PDFPanelKey;

// MARK: Print info

/// The name of the printer the system prints to by default, nil when there is none.
static NSString *_Nullable DefaultPrinterName(void) {
    CFArrayRef printers = NULL;
    if (PMServerCreatePrinterList(kPMServerLocal, &printers) != noErr || printers == NULL) return nil;
    NSString *name = nil;
    for (CFIndex index = 0; index < CFArrayGetCount(printers); index++) {
        PMPrinter printer = (PMPrinter)CFArrayGetValueAtIndex(printers, index);
        if (PMPrinterIsDefault(printer)) {
            name = [(__bridge NSString *)PMPrinterGetName(printer) copy];
            break;
        }
    }
    CFRelease(printers);
    return name;
}

/// The sizes of the papers the older paper names give, upright, in points.
static NSDictionary<NSString *, NSValue *> *OlderPaperSizes(void) {
    static NSDictionary *sizes;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        // QUIRK: only these names, spelled with these capitals, have a size;
        // the PWG names (na-letter, iso-a4) and others answer zero (macOS
        // 27.0.1, asking for each). Pinned by PrintingServicesTests.
        sizes = @{
            @"Letter": [NSValue valueWithSize:NSMakeSize(612, 792)], @"Legal": [NSValue valueWithSize:NSMakeSize(612, 1008)],
            @"Executive": [NSValue valueWithSize:NSMakeSize(540, 720)], @"Tabloid": [NSValue valueWithSize:NSMakeSize(792, 1224)],
            @"A3": [NSValue valueWithSize:NSMakeSize(842, 1190)], @"A4": [NSValue valueWithSize:NSMakeSize(595, 842)],
            @"A5": [NSValue valueWithSize:NSMakeSize(420, 595)], @"B4": [NSValue valueWithSize:NSMakeSize(729, 1032)],
            @"B5": [NSValue valueWithSize:NSMakeSize(516, 729)],
        };
    });
    return sizes;
}

@implementation NSPrintInfo (NSPrintInfoServices)

- (NSPrinter *)printer {
    id printer = self.dictionary[NSPrintPrinter];
    if ([printer isKindOfClass:[NSPrinter class]]) return printer;
    NSString *name = self.dictionary[NSPrintPrinterName];
    NSPrinter *named = [name isKindOfClass:[NSString class]] ? [NSPrinter printerWithName:name] : nil;
    return named ?: [NSPrintInfo defaultPrinter] ?: [[NSPrinter alloc] init];
}

- (void)setPrinter:(NSPrinter *)printer {
    NSPrinter *kept = [printer copy];
    self.dictionary[NSPrintPrinter] = kept;
    self.dictionary[NSPrintPrinterName] = kept.name ?: @"";
}

+ (nullable NSPrinter *)defaultPrinter {
    NSString *name = DefaultPrinterName();
    return name != nil ? [NSPrinter printerWithName:name] : nil;
}

// QUIRK: the system's default printer stays as it is (macOS 27.0.1, setting
// another and asking again). Pinned by PrintingServicesTests.
+ (void)setDefaultPrinter:(nullable NSPrinter *)printer {}

+ (NSSize)sizeForPaperName:(nullable NSPrinterPaperName)name {
    if (name == nil) return NSZeroSize;
    NSValue *size = OlderPaperSizes()[name];
    return size != nil ? size.sizeValue : NSZeroSize;
}

// QUIRK: the dictionary keeps what is put into it, and each time it is asked
// for its copies, collation and page range are those of the settings; its
// keys are the Printing Manager's with dots turned into underscores (macOS
// 27.0.1). Pinned by PrintingServicesTests.
- (NSMutableDictionary<NSPrintInfoSettingKey, id> *)printSettings {
    NSMutableDictionary *settings = objc_getAssociatedObject(self, &PrintSettingsKey);
    if (settings == nil) {
        settings = [NSMutableDictionary dictionaryWithDictionary:@{
            @"com_apple_print_ticket_type": @"com.apple.print.PrintSettingsTicket",
            @"com_apple_print_DocumentTicket_PMSpoolFormat": @"application/pdf",
        }];
        objc_setAssociatedObject(self, &PrintSettingsKey, settings, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    NSDictionary *attributes = self.dictionary;
    NSNumber *first = attributes[NSPrintFirstPage] ?: @1, *last = attributes[NSPrintLastPage] ?: @INT32_MAX;
    settings[@"com_apple_print_PrintSettings_PMCopies"] = attributes[NSPrintCopies] ?: @1;
    settings[@"com_apple_print_PrintSettings_PMCopyCollate"] = attributes[NSPrintMustCollate] ?: @YES;
    settings[@"com_apple_print_PrintSettings_PMFirstPage"] = first;
    settings[@"com_apple_print_PrintSettings_PMLastPage"] = last;
    settings[@"com_apple_print_PrintSettings_PMPageRange"] = @[first, last];
    return settings;
}

- (void)takeSettingsFromPDFInfo:(NSPDFInfo *)inPDFInfo {
    BOOL landscape = inPDFInfo.orientation == NSPaperOrientationLandscape;
    NSSize paper = inPDFInfo.paperSize;
    self.orientation = inPDFInfo.orientation;
    self.paperSize = landscape ? NSMakeSize(paper.height, paper.width) : paper;
    NSMutableDictionary *attributes = self.dictionary;
    attributes[NSPrintJobDisposition] = NSPrintSaveJob;
    if (inPDFInfo.URL != nil) {
        attributes[NSPrintJobSavingURL] = inPDFInfo.URL;
        attributes[NSPrintSavePath] = inPDFInfo.URL.path ?: @"";
    }
    attributes[NSPrintJobSavingFileNameExtensionHidden] = @(inPDFInfo.fileExtensionHidden);
    attributes[@"NSPrintJobSavingTagNames"] = inPDFInfo.tagNames;
    [attributes addEntriesFromDictionary:inPDFInfo.attributes];
}

@end

// MARK: Print operations

@interface NSPrintOperation (AppKitServicesEntry)
+ (NSPrintOperation *)_appKitEPSOperationWithView:(NSView *)view printInfo:(nullable NSPrintInfo *)printInfo data:(nullable NSMutableData *)data path:(nullable NSString *)path rect:(NSRect)rect;
@end

@implementation NSPrintOperation (NSPrintOperationServices)

+ (NSPrintOperation *)EPSOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(NSMutableData *)data printInfo:(NSPrintInfo *)printInfo {
    return [self _appKitEPSOperationWithView:view printInfo:printInfo data:data path:nil rect:rect];
}

+ (NSPrintOperation *)EPSOperationWithView:(NSView *)view insideRect:(NSRect)rect toPath:(NSString *)path printInfo:(NSPrintInfo *)printInfo {
    return [self _appKitEPSOperationWithView:view printInfo:printInfo data:nil path:path rect:rect];
}

+ (NSPrintOperation *)EPSOperationWithView:(NSView *)view insideRect:(NSRect)rect toData:(nullable NSMutableData *)data {
    return [self _appKitEPSOperationWithView:view printInfo:nil data:data path:nil rect:rect];
}

- (NSPDFPanel *)PDFPanel {
    NSPDFPanel *panel = objc_getAssociatedObject(self, &PDFPanelKey);
    if (panel == nil) {
        panel = [NSPDFPanel panel];
        objc_setAssociatedObject(self, &PDFPanelKey, panel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return panel;
}

- (void)setPDFPanel:(NSPDFPanel *)PDFPanel {
    objc_setAssociatedObject(self, &PDFPanelKey, PDFPanel, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (void)setAccessoryView:(nullable NSView *)view {
    [self.printPanel setAccessoryView:view];
}

- (nullable NSView *)accessoryView {
    return [self.printPanel accessoryView];
}

- (void)setJobStyleHint:(nullable NSString *)hint {
    self.printPanel.jobStyleHint = hint;
}

- (nullable NSString *)jobStyleHint {
    return self.printPanel.jobStyleHint;
}

- (void)setShowPanels:(BOOL)flag {
    self.showsPrintPanel = flag;
    self.showsProgressPanel = flag;
}

- (BOOL)showPanels {
    return self.showsPrintPanel;
}

@end

// MARK: Page layout

@implementation NSPageLayout (NSPageLayoutServices)

- (void)beginSheetWithPrintInfo:(NSPrintInfo *)printInfo modalForWindow:(NSWindow *)docWindow delegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo {
    NSInteger code = [self runModalWithPrintInfo:printInfo];
    if (delegate == nil || didEndSelector == NULL) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (![delegate respondsToSelector:didEndSelector]) return;
        typedef void (*DidEnd)(id, SEL, NSPageLayout *, NSInteger, void *);
        ((DidEnd)[delegate methodForSelector:didEndSelector])(delegate, didEndSelector, self, code, contextInfo);
    });
}

// QUIRK: the view replaces every accessory controller with a new plain
// view controller showing it, and no view gives a controller showing an
// empty view; the accessory view is the first controller's view (macOS
// 27.0.1, reading accessoryControllers after setting views and nil).
// Pinned by PrintingServicesTests.
- (void)setAccessoryView:(null_unspecified NSView *)accessoryView {
    for (NSViewController<NSPrintPanelAccessorizing> *controller in [self.accessoryControllers copy]) [self removeAccessoryController:controller];
    NSViewController *controller = [[NSViewController alloc] init];
    controller.view = accessoryView ?: [[NSView alloc] init];
    [self addAccessoryController:(NSViewController<NSPrintPanelAccessorizing> *)controller];
}

- (null_unspecified NSView *)accessoryView {
    return self.accessoryControllers.firstObject.view;
}

- (void)readPrintInfo {}

- (void)writePrintInfo {}

@end

#pragma clang diagnostic pop

NS_ASSUME_NONNULL_END
#endif
