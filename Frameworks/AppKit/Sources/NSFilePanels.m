#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/message.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSSavePanel (AppKitFileTypesEntry)
@property (nullable, copy) NSArray<NSString *> *_appKitAllowedFileTypes;
@end

/// Sends a sheet's did-end selector: (panel, return code, context).
static void sendDidEnd(id _Nullable delegate, SEL _Nullable selector, NSSavePanel *panel, NSInteger code, void *_Nullable context) {
    if (!delegate || !selector) return;
    ((void (*)(id, SEL, id, NSInteger, void *))objc_msgSend)(delegate, selector, panel, code, context);
}

@implementation NSSavePanel (NSSavePanelFactory)

/// A titled 480 by 320 point panel; +savePanel and +openPanel make theirs this way.
- (instancetype)init {
    return [self initWithContentRect:NSMakeRect(0, 0, 480, 320) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:YES];
}

+ (NSSavePanel *)savePanel {
    return [[self alloc] init];
}

@end

@implementation NSOpenPanel (NSOpenPanelFactory)

+ (NSOpenPanel *)openPanel {
    return [[self alloc] init];
}

@end

@implementation NSSavePanel (NSDeprecated)

- (NSString *)filename {
    return self.URL.path ?: @"";
}

- (NSString *)directory {
    return self.directoryURL.path ?: @"";
}

- (void)setDirectory:(nullable NSString *)path {
    self.directoryURL = path ? [NSURL fileURLWithPath:path isDirectory:YES] : nil;
}

- (nullable NSString *)requiredFileType {
    return self._appKitAllowedFileTypes.firstObject;
}

- (void)setRequiredFileType:(nullable NSString *)type {
    self._appKitAllowedFileTypes = type.length ? @[type] : nil;
}

- (void)beginSheetForDirectory:(nullable NSString *)path file:(nullable NSString *)name modalForWindow:(nullable NSWindow *)docWindow modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo {
    if (path) [self setDirectory:path];
    if (name) self.nameFieldStringValue = name;
    [self beginWithCompletionHandler:^(NSModalResponse result) {
        sendDidEnd(delegate, didEndSelector, self, result, contextInfo);
    }];
}

- (NSInteger)runModalForDirectory:(nullable NSString *)path file:(nullable NSString *)name {
    if (path) [self setDirectory:path];
    if (name) self.nameFieldStringValue = name;
    return [self runModal];
}

- (IBAction)selectText:(nullable id)sender {
}

- (nullable NSArray<NSString *> *)allowedFileTypes {
    return self._appKitAllowedFileTypes;
}

- (void)setAllowedFileTypes:(nullable NSArray<NSString *> *)allowedFileTypes {
    self._appKitAllowedFileTypes = allowedFileTypes;
}

@end

@implementation NSOpenPanel (NSDeprecated)

- (NSArray *)filenames {
    NSMutableArray *paths = [NSMutableArray array];
    for (NSURL *url in self.URLs) [paths addObject:url.path];
    return paths;
}

- (void)beginSheetForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes modalForWindow:(nullable NSWindow *)docWindow modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo {
    if (fileTypes) self._appKitAllowedFileTypes = fileTypes;
    [super beginSheetForDirectory:path file:name modalForWindow:docWindow modalDelegate:delegate didEndSelector:didEndSelector contextInfo:contextInfo];
}

- (void)beginForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes modelessDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo {
    [self beginSheetForDirectory:path file:name types:fileTypes modalForWindow:nil modalDelegate:delegate didEndSelector:didEndSelector contextInfo:contextInfo];
}

- (NSInteger)runModalForDirectory:(nullable NSString *)path file:(nullable NSString *)name types:(nullable NSArray *)fileTypes {
    if (fileTypes) self._appKitAllowedFileTypes = fileTypes;
    return [self runModalForDirectory:path file:name];
}

- (NSInteger)runModalForTypes:(nullable NSArray *)fileTypes {
    if (fileTypes) self._appKitAllowedFileTypes = fileTypes;
    return [self runModal];
}

@end

NS_ASSUME_NONNULL_END
#endif
