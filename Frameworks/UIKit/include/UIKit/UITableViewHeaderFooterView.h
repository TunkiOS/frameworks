#import <Foundation/Foundation.h>
#import <UIKit/UIView.h>

NS_ASSUME_NONNULL_BEGIN

/// A reusable view for a table section's header or footer: its content goes in `contentView`.
API_AVAILABLE(ios(6.0)) API_UNAVAILABLE(watchos) NS_SWIFT_UI_ACTOR
@interface UITableViewHeaderFooterView : UIView

/// Makes an empty header or footer view, to be reused under an identifier.
- (instancetype)initWithReuseIdentifier:(nullable NSString *)reuseIdentifier NS_DESIGNATED_INITIALIZER;

/// The view the content goes in; it fills the view.
@property (nonatomic, readonly, strong) UIView *contentView;
/// A view behind the content.
@property (nonatomic, strong, nullable) UIView *backgroundView;
/// The identifier the view is reused under.
@property (nonatomic, readonly, copy, nullable) NSString *reuseIdentifier;
/// Called before a table hands the view out again. Subclasses call super.
- (void)prepareForReuse NS_REQUIRES_SUPER;

@end

NS_ASSUME_NONNULL_END
