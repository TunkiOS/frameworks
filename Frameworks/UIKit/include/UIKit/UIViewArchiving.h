#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// Writing a view to an archive, under the keys nibs use. A view is read
/// back by `initWithCoder:`.
@interface UIView (UIViewArchiving) <NSCoding>
/// Writes the view's geometry, appearance, subviews and layout values; a
/// value at its default is left out.
- (void)encodeWithCoder:(NSCoder *)coder;
@end

NS_ASSUME_NONNULL_END
