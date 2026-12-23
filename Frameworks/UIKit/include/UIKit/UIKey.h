#import <Foundation/Foundation.h>
#import <UIKit/UICommand.h>
#import <UIKit/UIKeyConstants.h>

NS_ASSUME_NONNULL_BEGIN

/// A key on a hardware keyboard, with the text it types and the modifiers held.
API_AVAILABLE(ios(13.4), tvos(13.4)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UIKey : NSObject <NSCopying, NSCoding>
/// The text the key types with the modifiers held.
@property (nonatomic, readonly) NSString *characters;
/// The text the key types with no modifiers but Shift.
@property (nonatomic, readonly) NSString *charactersIgnoringModifiers;
/// The modifier keys held.
@property (nonatomic, readonly) UIKeyModifierFlags modifierFlags;
/// The key's USB HID usage code.
@property (nonatomic, readonly) UIKeyboardHIDUsage keyCode;

/// A key of the values, as a platform layer makes one from a key event.
- (instancetype)initWithCompatKeyCode:(UIKeyboardHIDUsage)keyCode characters:(NSString *)characters charactersIgnoringModifiers:(NSString *)charactersIgnoringModifiers modifierFlags:(UIKeyModifierFlags)modifierFlags;
@end

NS_ASSUME_NONNULL_END
