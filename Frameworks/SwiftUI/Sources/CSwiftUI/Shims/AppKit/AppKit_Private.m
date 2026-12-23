//
//  AppKit_Private.m
//  SwiftUI_SPI
//
//  Status: WIP

#import "AppKit_Private.h"
#import "Shims/SwiftUIShims.h"

#if TARGET_OS_OSX && __has_include(<AppKit/AppKit.h>)

#import <objc/message.h>
#import <objc/runtime.h>

Class _Nullable AXNSTableRowClass(void) {
    static Class tableRowClass;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        tableRowClass = NSClassFromString(@"NSTableRow");
    });
    return tableRowClass;
}

Class _Nullable AXNSTableViewCellMockElementClass(void) {
    static Class tableViewCellMockElementClass;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        tableViewCellMockElementClass = NSClassFromString(@"NSTableViewCellMockElement");
    });
    return tableViewCellMockElementClass;
}

@implementation NSApplication (SwiftUI_SPI)

- (void)markAppLaunchComplete_openswiftui_safe_wrapper {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"markAppLaunchComplete",);
    func(self, selector);
}

- (void)startedTest_openswiftui_safe_wrapper:(NSString *)name {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"startedTest:", , NSString *);
    func(self, selector, name);
}

- (void)finishedTest_openswiftui_safe_wrapper:(NSString *)name extraResults:(nullable id)extraResults {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"finishedTest:extraResults:", , NSString *, id);
    func(self, selector, name, extraResults);
}

- (void)failedTest_openswiftui_safe_wrapper:(NSString *)name withFailure:(NSError *)failure {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"failedTest:withFailure:", , NSString *, NSError *);
    func(self, selector, name, failure);
}
@end

@implementation NSMenu (SwiftUI_SPI)
+ (void)_setAlwaysCallDelegateBeforeSidebandUpdaters_openswiftui_safe_wrapper:(BOOL)value {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"_setAlwaysCallDelegateBeforeSidebandUpdaters:", , BOOL);
    func(self, selector, value);
}

+ (void)_setAlwaysInstallWindowTabItems_openswiftui_safe_wrapper:(BOOL)value {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"_setAlwaysInstallWindowTabItems:", , BOOL);
    func(self, selector, value);
}
@end

@implementation NSDocumentController (SwiftUI_SPI)
+ (void)_setUsingModernDocuments_openswiftui_safe_wrapper:(BOOL)value {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"_setUsingModernDocuments:", , BOOL);
    func(self, selector, value);
}
@end

@implementation NSWindow (SwiftUITitlebar)
- (void)setTitlebarHidden_openswiftui_safe_wrapper:(BOOL)hidden {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"setTitlebarHidden:", , BOOL);
    func(self, selector, hidden);
}

- (void)setTitlebarAlphaValue_openswiftui_safe_wrapper:(double)value animated:(BOOL)animated {
    SWIFTUI_SAFE_WRAPPER_IMP(void, @"setTitlebarAlphaValue:", , double);
    if (animated) {
        // The animator proxy must receive the original setter.
        ((Func)objc_msgSend)(self.animator, selector, value);
    } else {
        func(self, selector, value);
    }
}
@end

#endif /* __has_include(<AppKit/AppKit.h>) */
