#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// An action of the program's own that an element offers assistive
/// technology, run by a block or by a message to a target.
API_AVAILABLE(macos(10.13))
@interface NSAccessibilityCustomAction : NSObject
/// An action that runs a block, which answers whether it succeeded.
- (instancetype)initWithName:(NSString *)name handler:(BOOL(^ _Nullable)(void))handler;
/// An action that sends a message to a target; the message answers
/// whether it succeeded.
- (instancetype)initWithName:(NSString *)name target:(id<NSObject>)target selector:(SEL)selector;
/// The words the user is shown for the action.
@property (copy) NSString *name;
/// The block run, if any.
@property (nullable, copy) BOOL (^handler)(void);
/// The object sent the message, if any; not kept alive by the action.
@property (nullable, weak) id<NSObject> target;
/// The message sent, if any.
@property (nullable) SEL selector;
@end

NS_ASSUME_NONNULL_END
