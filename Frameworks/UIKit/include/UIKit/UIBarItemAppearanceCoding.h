#import <Foundation/Foundation.h>
#import <UIKit/UIBarAppearance.h>

NS_ASSUME_NONNULL_BEGIN

/// Archiving a bar button item appearance: its style and the values changed from the style's.
@interface UIBarButtonItemAppearance (UIBarItemAppearanceCoding) <NSSecureCoding>
/// Appearances can be read from secure archives.
@property (class, readonly) BOOL supportsSecureCoding;
/// Writes the style and the changed values.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

/// Archiving a tab bar item appearance: its style and the values changed from the style's.
@interface UITabBarItemAppearance (UIBarItemAppearanceCoding) <NSSecureCoding>
/// Appearances can be read from secure archives.
@property (class, readonly) BOOL supportsSecureCoding;
/// Writes the style and the changed values.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
