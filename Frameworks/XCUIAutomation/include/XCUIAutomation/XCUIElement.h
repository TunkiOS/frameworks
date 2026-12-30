#pragma once
#import <Foundation/Foundation.h>
#import <XCUIAutomation/XCUIKeyboardKeys.h>

NS_ASSUME_NONNULL_BEGIN

/// The modifier keys held while a key is typed.
typedef NS_OPTIONS(NSUInteger, XCUIKeyModifierFlags) {
    XCUIKeyModifierNone       = 0,
    XCUIKeyModifierCapsLock   = (1UL << 0),
    XCUIKeyModifierShift      = (1UL << 1),
    XCUIKeyModifierControl    = (1UL << 2),
    XCUIKeyModifierOption     = (1UL << 3),
    XCUIKeyModifierCommand    = (1UL << 4),
    XCUIKeyModifierFunction   = (1UL << 5),
    /// Older names of two of them.
    XCUIKeyModifierAlphaShift = XCUIKeyModifierCapsLock,
    XCUIKeyModifierAlternate  = XCUIKeyModifierOption,
};

/// An element of an application's interface, as a UI test finds and drives it.
__attribute__((swift_attr("@MainActor")))
@interface XCUIElement : NSObject

+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

/// Whether the element is in the interface now.
@property (readonly) BOOL exists;
/// Waits up to `timeout` for the element to be there; whether it is.
- (BOOL)waitForExistenceWithTimeout:(NSTimeInterval)timeout NS_WARN_UNUSED_RESULT;
/// Waits up to `timeout` for the element to be gone; whether it is.
- (BOOL)waitForNonExistenceWithTimeout:(NSTimeInterval)timeout;
/// Whether a click or a tap can reach the element where it is.
@property (readonly, getter = isHittable) BOOL hittable;
/// The element and what is under it, as text for debugging.
@property (readonly, copy) NSString *debugDescription;

@end

__attribute__((swift_attr("@MainActor")))
@interface XCUIElement (XCUIElementKeyboardEvents)

/// Types text into the element.
- (void)typeText:(NSString *)text;
#if TARGET_OS_OSX || TARGET_OS_MACCATALYST || TARGET_OS_IOS
/// Runs `block` with the modifier keys held.
+ (void)performWithKeyModifiers:(XCUIKeyModifierFlags)flags block:(NS_NOESCAPE void (^)(void))block API_AVAILABLE(ios(15.0), macCatalyst(13.0));
/// Types one key into the element with the modifier keys held.
- (void)typeKey:(NSString *)key modifierFlags:(XCUIKeyModifierFlags)flags;
#endif

@end

NS_ASSUME_NONNULL_END
