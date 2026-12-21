#import <Foundation/Foundation.h>
#import <AppKit/AppKitPlaceholderTypes.h>

NS_ASSUME_NONNULL_BEGIN

/// What an object of the user interface answers to be told apart from others of its kind.
@protocol NSUserInterfaceItemIdentification
@required
/// A name that tells the object apart, used to save and restore its state.
@property (nullable, copy) NSUserInterfaceItemIdentifier identifier;
@end

NS_ASSUME_NONNULL_END
