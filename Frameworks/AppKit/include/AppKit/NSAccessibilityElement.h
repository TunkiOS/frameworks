#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSAccessibility.h>

NS_ASSUME_NONNULL_BEGIN

/// An object that stands for part of a view to assistive technology, for
/// things a view draws itself.
API_AVAILABLE(macos(10.10))
@interface NSAccessibilityElement : NSObject
/// An element of the receiving class with these properties; it is not
/// added to the parent's children.
+ (id)accessibilityElementWithRole:(NSAccessibilityRole)role frame:(NSRect)frame label:(nullable NSString *)label parent:(nullable id)parent;
/// Adds an element to the children and makes this one its parent.
- (void)accessibilityAddChildElement:(NSAccessibilityElement *)childElement;
/// The frame relative to the parent's; setting it makes the frame follow
/// the parent's.
@property NSRect accessibilityFrameInParentSpace;
@end

/// The accessibility state every element keeps and reads back.
@interface NSAccessibilityElement (NSAccessibilityState)
/// Whether assistive technology sees the object as an element of its own; yes unless set.
@property (getter = isAccessibilityElement) BOOL accessibilityElement API_AVAILABLE(macos(10.10));
/// Where the element is, in screen coordinates: the frame set, or the frame in the parent's space placed on the parent.
@property NSRect accessibilityFrame API_AVAILABLE(macos(10.10));
/// Whether the object has the keyboard focus; no unless set.
@property (getter = isAccessibilityFocused) BOOL accessibilityFocused API_AVAILABLE(macos(10.10));
/// The object's value; none unless set.
@property (nullable, strong) id accessibilityValue API_AVAILABLE(macos(10.10));
/// Words describing the value; none unless set.
@property (nullable, copy) NSString *accessibilityValueDescription API_AVAILABLE(macos(10.10));
/// The kind of role, more narrowly; none unless set.
@property (nullable, copy) NSAccessibilitySubrole accessibilitySubrole API_AVAILABLE(macos(10.10));
/// The object's visible title; none unless set.
@property (nullable, copy) NSString *accessibilityTitle API_AVAILABLE(macos(10.10));
/// The element that serves as the object's title; none unless set.
@property (nullable, weak) id accessibilityTitleUIElement API_AVAILABLE(macos(10.10));
/// The element that holds the object; none unless set.
@property (nullable, weak) id accessibilityParent API_AVAILABLE(macos(10.10));
/// What kind of thing the object is; none unless set.
@property (nullable, copy) NSAccessibilityRole accessibilityRole API_AVAILABLE(macos(10.10));
/// Words for the role; none unless set.
@property (nullable, copy) NSString *accessibilityRoleDescription API_AVAILABLE(macos(10.10));
/// Whether the object is selected; no unless set.
@property (getter = isAccessibilitySelected) BOOL accessibilitySelected API_AVAILABLE(macos(10.10));
/// A name for the object that tests and scripts can find it by; none unless set.
@property (nullable, copy) NSString *accessibilityIdentifier API_AVAILABLE(macos(10.10));
/// A hint about what the object does; none unless set.
@property (nullable, copy) NSString *accessibilityHelp API_AVAILABLE(macos(10.10));
/// Whether the object can be used; no unless set.
@property (getter = isAccessibilityEnabled) BOOL accessibilityEnabled API_AVAILABLE(macos(10.10));
/// The elements the object holds; none unless set.
@property (nullable, copy) NSArray *accessibilityChildren API_AVAILABLE(macos(10.10));
/// A short name for the object; none unless set.
@property (nullable, copy) NSString *accessibilityLabel API_AVAILABLE(macos(10.10));
@end

NS_ASSUME_NONNULL_END
