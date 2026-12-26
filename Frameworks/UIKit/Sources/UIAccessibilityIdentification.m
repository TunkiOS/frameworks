// The names tests and tools find objects by, and a view's wish to keep its colors. UIKit itself does nothing
// with either: they are kept for whoever asks. A menu element's name is in Sources/UIMenuElement.swift,
// because its copies have it too.

#import <UIKit/UIKit.h>
#import <objc/runtime.h>

static const char IdentifierKey, IgnoresInvertColorsKey;

#define KEEPS_ACCESSIBILITY_IDENTIFIER(Class) \
@implementation Class (UIAccessibility) \
- (NSString *)accessibilityIdentifier { return objc_getAssociatedObject(self, &IdentifierKey); } \
- (void)setAccessibilityIdentifier:(NSString *)accessibilityIdentifier { \
    objc_setAssociatedObject(self, &IdentifierKey, accessibilityIdentifier, OBJC_ASSOCIATION_COPY_NONATOMIC); \
} \
@end

KEEPS_ACCESSIBILITY_IDENTIFIER(UIView)
KEEPS_ACCESSIBILITY_IDENTIFIER(UIBarItem)
KEEPS_ACCESSIBILITY_IDENTIFIER(UIImage)
KEEPS_ACCESSIBILITY_IDENTIFIER(UITab)
KEEPS_ACCESSIBILITY_IDENTIFIER(UIAccessibilityElement)

@implementation UIView (UIAccessibilityInvertColors)

- (BOOL)accessibilityIgnoresInvertColors {
    return [objc_getAssociatedObject(self, &IgnoresInvertColorsKey) boolValue];
}

- (void)setAccessibilityIgnoresInvertColors:(BOOL)accessibilityIgnoresInvertColors {
    objc_setAssociatedObject(self, &IgnoresInvertColorsKey, @(accessibilityIgnoresInvertColors), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@end
