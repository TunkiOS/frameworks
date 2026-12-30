// What AppKit exports without declaring in a header, which SwiftUI binds.
// Nothing here says what the functions take or return: each only exists, so
// that what binds it loads, and stops the program when called. The strings
// hold their own names, not the values the system's have.

#import <Foundation/Foundation.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn)) static void Stop(const char *name) {
    fprintf(stderr, "AppKit: %s is not implemented\n", name);
    abort();
}

#define PLACEHOLDER(name) void name(void) { Stop(__func__); }

PLACEHOLDER(NSAccessibilityBeginInternalAccessors)
PLACEHOLDER(NSAccessibilityEndInternalAccessors)
PLACEHOLDER(NSAccessibilityEntryPointActionDescription)
PLACEHOLDER(NSAccessibilityEntryPointActionNames)
PLACEHOLDER(NSAccessibilityEntryPointPerformAction)
PLACEHOLDER(NSAccessibilityEntryPointValueForAttribute)
PLACEHOLDER(NSAccessibilitySetOverridesAlwaysTakePrecedence)
PLACEHOLDER(NSUserAccentColorGetHardwareAccentColorName)
PLACEHOLDER(NSUserAccentHasHardwareColor)

NSString * const NSAccessibilityAttributedUserInputLabelsAttribute = @"NSAccessibilityAttributedUserInputLabelsAttribute";
NSString * const NSAccessibilityIsAccessibilityElementAttribute = @"NSAccessibilityIsAccessibilityElementAttribute";
NSString * const NSRecentDocumentsMenuName = @"NSRecentDocumentsMenuName";
NSString * const NSRevertDocumentMenuName = @"NSRevertDocumentMenuName";
NSString * const NSServicesMenuName = @"NSServicesMenuName";
NSString * const NSShareDocumentMenuName = @"NSShareDocumentMenuName";
