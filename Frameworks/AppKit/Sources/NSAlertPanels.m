#import <TargetConditionals.h>
#if TARGET_OS_OSX
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

NS_ASSUME_NONNULL_BEGIN

// The Swift side makes the alerts; these are its entries.
@interface NSAlert (AppKitPanelEntry)
+ (NSAlert *)_appKitAlertWithError:(NSError *)error;
+ (NSAlert *)_appKitPanelAlertWithTitle:(nullable NSString *)title message:(nullable NSString *)message defaultButton:(nullable NSString *)defaultButton alternateButton:(nullable NSString *)alternateButton otherButton:(nullable NSString *)otherButton style:(NSInteger)style;
- (void)_appKitBeginSheetModalForWindow:(NSWindow *)window modalDelegate:(nullable id)delegate didEndSelector:(nullable SEL)didEndSelector contextInfo:(nullable void *)contextInfo;
@end

NS_ASSUME_NONNULL_END

// The variadic entries: the format and its arguments become the
// informative text, then the Swift side makes the alert.

static NSString *AppKitFormatted(NSString *format, va_list arguments) {
    if (format == nil) return @"";
    return [[NSString alloc] initWithFormat:format arguments:arguments];
}

@implementation NSAlert (NSAlertFactory)

+ (NSAlert *)alertWithError:(NSError *)error {
    return [self _appKitAlertWithError:error];
}

@end

@implementation NSAlert (NSAlertDeprecated)

+ (NSAlert *)alertWithMessageText:(NSString *)message defaultButton:(NSString *)defaultButton alternateButton:(NSString *)alternateButton otherButton:(NSString *)otherButton informativeTextWithFormat:(NSString *)format, ... {
    va_list arguments;
    va_start(arguments, format);
    NSString *text = AppKitFormatted(format, arguments);
    va_end(arguments);
    return [self _appKitPanelAlertWithTitle:message message:text defaultButton:defaultButton alternateButton:alternateButton otherButton:otherButton style:NSAlertStyleWarning];
}

- (void)beginSheetModalForWindow:(NSWindow *)window modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo {
    [self _appKitBeginSheetModalForWindow:window modalDelegate:delegate didEndSelector:didEndSelector contextInfo:contextInfo];
}

@end

static NSInteger AppKitRunPanel(NSAlertStyle style, NSString *title, NSString *format, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, va_list arguments) {
    NSAlert *alert = [NSAlert _appKitPanelAlertWithTitle:title message:AppKitFormatted(format, arguments) defaultButton:defaultButton alternateButton:alternateButton otherButton:otherButton style:style];
    return [alert runModal];
}

NSInteger NSRunAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) {
    va_list arguments;
    va_start(arguments, otherButton);
    NSInteger answer = AppKitRunPanel(NSAlertStyleWarning, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return answer;
}

NSInteger NSRunInformationalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) {
    va_list arguments;
    va_start(arguments, otherButton);
    NSInteger answer = AppKitRunPanel(NSAlertStyleInformational, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return answer;
}

NSInteger NSRunCriticalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) {
    va_list arguments;
    va_start(arguments, otherButton);
    NSInteger answer = AppKitRunPanel(NSAlertStyleCritical, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return answer;
}

NSInteger NSRunAlertPanelRelativeToWindow(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...) {
    va_list arguments;
    va_start(arguments, docWindow);
    NSInteger answer = AppKitRunPanel(NSAlertStyleWarning, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return answer;
}

NSInteger NSRunInformationalAlertPanelRelativeToWindow(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...) {
    va_list arguments;
    va_start(arguments, docWindow);
    NSInteger answer = AppKitRunPanel(NSAlertStyleInformational, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return answer;
}

NSInteger NSRunCriticalAlertPanelRelativeToWindow(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, ...) {
    va_list arguments;
    va_start(arguments, docWindow);
    NSInteger answer = AppKitRunPanel(NSAlertStyleCritical, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return answer;
}

// The sheet functions send the delegate the window, the answer and the
// context, as -sheetDidEnd:returnCode:contextInfo: has them, once when the
// sheet ends and once when it is dismissed.
static void AppKitBeginSheet(NSAlertStyle style, NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id delegate, SEL didEnd, SEL didDismiss, void *contextInfo, NSString *format, va_list arguments) {
    NSAlert *alert = [NSAlert _appKitPanelAlertWithTitle:title message:AppKitFormatted(format, arguments) defaultButton:defaultButton alternateButton:alternateButton otherButton:otherButton style:style];
    void (^tell)(NSModalResponse) = ^(NSModalResponse response) {
        NSWindow *sheet = alert.window;
        typedef void (*Notify)(id, SEL, NSWindow *, NSInteger, void *);
        for (int index = 0; index < 2; index++) {
            SEL selector = index == 0 ? didEnd : didDismiss;
            if (delegate != nil && selector != NULL && [delegate respondsToSelector:selector]) {
                ((Notify)[delegate methodForSelector:selector])(delegate, selector, sheet, response, contextInfo);
            }
        }
    };
    if (docWindow != nil) {
        [alert beginSheetModalForWindow:docWindow completionHandler:tell];
    } else {
        tell([alert runModal]);
    }
}

void NSBeginAlertSheet(NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) {
    va_list arguments;
    va_start(arguments, msgFormat);
    AppKitBeginSheet(NSAlertStyleWarning, title, defaultButton, alternateButton, otherButton, docWindow, modalDelegate, didEndSelector, didDismissSelector, contextInfo, msgFormat, arguments);
    va_end(arguments);
}

void NSBeginInformationalAlertSheet(NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) {
    va_list arguments;
    va_start(arguments, msgFormat);
    AppKitBeginSheet(NSAlertStyleInformational, title, defaultButton, alternateButton, otherButton, docWindow, modalDelegate, didEndSelector, didDismissSelector, contextInfo, msgFormat, arguments);
    va_end(arguments);
}

void NSBeginCriticalAlertSheet(NSString *title, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, NSWindow *docWindow, id modalDelegate, SEL didEndSelector, SEL didDismissSelector, void *contextInfo, NSString *msgFormat, ...) {
    va_list arguments;
    va_start(arguments, msgFormat);
    AppKitBeginSheet(NSAlertStyleCritical, title, defaultButton, alternateButton, otherButton, docWindow, modalDelegate, didEndSelector, didDismissSelector, contextInfo, msgFormat, arguments);
    va_end(arguments);
}

// A panel made but not shown keeps its alert alive until it is released.
static char AppKitPanelAlertKey;

static id AppKitGetPanel(NSAlertStyle style, NSString *title, NSString *format, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, va_list arguments) {
    NSAlert *alert = [NSAlert _appKitPanelAlertWithTitle:title message:AppKitFormatted(format, arguments) defaultButton:defaultButton alternateButton:alternateButton otherButton:otherButton style:style];
    [alert layout];
    NSWindow *panel = alert.window;
    objc_setAssociatedObject(panel, &AppKitPanelAlertKey, alert, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return panel;
}

id NSGetAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) {
    va_list arguments;
    va_start(arguments, otherButton);
    id panel = AppKitGetPanel(NSAlertStyleWarning, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return panel;
}

id NSGetInformationalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) {
    va_list arguments;
    va_start(arguments, otherButton);
    id panel = AppKitGetPanel(NSAlertStyleInformational, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return panel;
}

id NSGetCriticalAlertPanel(NSString *title, NSString *msgFormat, NSString *defaultButton, NSString *alternateButton, NSString *otherButton, ...) {
    va_list arguments;
    va_start(arguments, otherButton);
    id panel = AppKitGetPanel(NSAlertStyleCritical, title, msgFormat, defaultButton, alternateButton, otherButton, arguments);
    va_end(arguments);
    return panel;
}

void NSReleaseAlertPanel(id panel) {
    if (![panel isKindOfClass:[NSWindow class]]) return;
    [(NSWindow *)panel orderOut:nil];
    objc_setAssociatedObject(panel, &AppKitPanelAlertKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
#endif
