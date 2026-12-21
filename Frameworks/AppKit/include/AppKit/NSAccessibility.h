#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>
#import <AppKit/NSResponder.h>
#import <AppKit/NSView.h>
#import <AppKit/NSCell.h>
#import <AppKit/NSMenu.h>
#import <AppKit/NSMenuItem.h>

NS_ASSUME_NONNULL_BEGIN

/// The words a user is shown for a role, or for its subrole when AppKit
/// names it; a role AppKit does not name is returned as it is.
extern NSString * _Nullable NSAccessibilityRoleDescription(NSAccessibilityRole role, NSAccessibilitySubrole _Nullable subrole);
/// The words a user is shown for an element's role; nil when it has none.
extern NSString * _Nullable NSAccessibilityRoleDescriptionForUIElement(id element);
/// The words a user is shown for an action; an action AppKit does not name
/// is returned as it is.
extern NSString * _Nullable NSAccessibilityActionDescription(NSAccessibilityActionName action);
/// The nearest element at or above this one that is not ignored: the
/// element itself.
extern _Nullable id NSAccessibilityUnignoredAncestor(id element);
/// The nearest element at or below this one that is not ignored: the
/// element itself.
extern _Nullable id NSAccessibilityUnignoredDescendant(id element);
/// The children with ignored ones replaced by theirs: the children as given.
extern NSArray *NSAccessibilityUnignoredChildren(NSArray *originalChildren);
/// A single child, as an array of unignored children.
extern NSArray *NSAccessibilityUnignoredChildrenForOnlyChild(id originalChild);
/// Tells assistive technology that something happened to an element.
extern void NSAccessibilityPostNotification(id element, NSAccessibilityNotificationName notification);
/// Tells assistive technology that something happened to an element, with
/// details.
extern void NSAccessibilityPostNotificationWithUserInfo(id element, NSAccessibilityNotificationName notification, NSDictionary<NSAccessibilityNotificationUserInfoKey, id> * _Nullable userInfo) API_AVAILABLE(macos(10.7));
/// A rectangle in a view's coordinates, in screen coordinates.
extern NSRect NSAccessibilityFrameInView(NSView *parentView, NSRect frame) API_AVAILABLE(macos(10.10));
/// A point in a view's coordinates, in screen coordinates.
extern NSPoint NSAccessibilityPointInView(NSView *parentView, NSPoint point) API_AVAILABLE(macos(10.10));
/// Asks that the process's windows be kept from assistive screen captures;
/// answers whether the request was taken.
extern BOOL NSAccessibilitySetMayContainProtectedContent(BOOL flag);

#ifndef __swift__
/// The attribute-based accessibility interface every object answers.
@interface NSObject (NSAccessibility)
/// The attributes the object answers.
- (NSArray<NSAccessibilityAttributeName> *)accessibilityAttributeNames API_DEPRECATED("Use the NSAccessibility protocol methods instead (see NSAccessibilityProtocols.h)", macos(10.1,10.10));
/// An attribute's value: one overridden, or the matching property's.
- (nullable id)accessibilityAttributeValue:(NSAccessibilityAttributeName)attribute API_DEPRECATED("Use the NSAccessibility protocol methods instead (see NSAccessibilityProtocols.h)", macos(10.1,10.10));
/// The actions the object can perform: none.
- (NSArray<NSAccessibilityActionName> *)accessibilityActionNames API_DEPRECATED("Use the NSAccessibility protocol methods instead (see NSAccessibilityProtocols.h)", macos(10.1,10.10));
/// Performs an action; the object has none.
- (void)accessibilityPerformAction:(NSAccessibilityActionName)action API_DEPRECATED("Use the NSAccessibility protocol methods instead (see NSAccessibilityProtocols.h)", macos(10.1,10.10));
/// Whether assistive technology skips the object: yes.
- (BOOL)accessibilityIsIgnored API_DEPRECATED("Use isAccessibilityElement instead", macos(10.1,10.10));
/// The deepest element at a point on screen: the object itself.
- (nullable id)accessibilityHitTest:(NSPoint)point;
/// The element within the object that has the focus: the object itself.
@property (nullable, readonly, strong) id accessibilityFocusedUIElement;
@end

/// Overriding what an object answers for an attribute.
@interface NSObject (NSAccessibilityAdditions)
/// Makes the object answer this value for the attribute; YES when taken.
- (BOOL)accessibilitySetOverrideValue:(nullable id)value forAttribute:(NSAccessibilityAttributeName)attribute API_DEPRECATED("Use the NSAccessibility protocol methods instead (see NSAccessibilityProtocols.h)", macos(10.1,10.10));
@end
#endif

/// The accessibility state every responder keeps and reads back.
@interface NSResponder (NSAccessibilityState)
/// Whether assistive technology sees the object as an element of its own; no unless set.
@property (getter = isAccessibilityElement) BOOL accessibilityElement API_AVAILABLE(macos(10.10));
/// Where the object is, in screen coordinates: the frame set, or a view's bounds on screen.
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
/// Whether the object can be used; yes unless set.
@property (getter = isAccessibilityEnabled) BOOL accessibilityEnabled API_AVAILABLE(macos(10.10));
/// The elements the object holds; none unless set.
@property (nullable, copy) NSArray *accessibilityChildren API_AVAILABLE(macos(10.10));
/// A short name for the object; none unless set.
@property (nullable, copy) NSString *accessibilityLabel API_AVAILABLE(macos(10.10));
@end

/// The accessibility state every cell keeps and reads back.
@interface NSCell (NSAccessibilityState)
/// Whether assistive technology sees the object as an element of its own; no unless set.
@property (getter = isAccessibilityElement) BOOL accessibilityElement API_AVAILABLE(macos(10.10));
/// Where the object is, in screen coordinates: the frame set, or a view's bounds on screen.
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
/// Whether the object can be used; yes unless set.
@property (getter = isAccessibilityEnabled) BOOL accessibilityEnabled API_AVAILABLE(macos(10.10));
/// The elements the object holds; none unless set.
@property (nullable, copy) NSArray *accessibilityChildren API_AVAILABLE(macos(10.10));
/// A short name for the object; none unless set.
@property (nullable, copy) NSString *accessibilityLabel API_AVAILABLE(macos(10.10));
@end

/// The accessibility state every menu keeps and reads back.
@interface NSMenu (NSAccessibilityState)
/// Whether assistive technology sees the object as an element of its own; no unless set.
@property (getter = isAccessibilityElement) BOOL accessibilityElement API_AVAILABLE(macos(10.10));
/// Where the object is, in screen coordinates: the frame set, or a view's bounds on screen.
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
/// Whether the object can be used; yes unless set.
@property (getter = isAccessibilityEnabled) BOOL accessibilityEnabled API_AVAILABLE(macos(10.10));
/// The elements the object holds; none unless set.
@property (nullable, copy) NSArray *accessibilityChildren API_AVAILABLE(macos(10.10));
/// A short name for the object; none unless set.
@property (nullable, copy) NSString *accessibilityLabel API_AVAILABLE(macos(10.10));
@end

/// The accessibility state every menu item keeps and reads back.
@interface NSMenuItem (NSAccessibilityState)
/// Whether assistive technology sees the object as an element of its own; no unless set.
@property (getter = isAccessibilityElement) BOOL accessibilityElement API_AVAILABLE(macos(10.10));
/// Where the object is, in screen coordinates: the frame set, or a view's bounds on screen.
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
/// Whether the object can be used; yes unless set.
@property (getter = isAccessibilityEnabled) BOOL accessibilityEnabled API_AVAILABLE(macos(10.10));
/// The elements the object holds; none unless set.
@property (nullable, copy) NSArray *accessibilityChildren API_AVAILABLE(macos(10.10));
/// A short name for the object; none unless set.
@property (nullable, copy) NSString *accessibilityLabel API_AVAILABLE(macos(10.10));
@end

NS_ASSUME_NONNULL_END
