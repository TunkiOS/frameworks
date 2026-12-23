#import <Foundation/Foundation.h>
#import <UIKit/UITableViewCell.h>
#import <UIKit/UITableViewHeaderFooterView.h>
#import <UIKit/UILabel.h>
#import <UIKit/UIImageView.h>

NS_ASSUME_NONNULL_BEGIN

@class UIFont, UIColor, UIImage;

@interface UITableViewCell (UITableViewCellLabels)
/// The label for the cell's title, in the content view.
@property (nonatomic, readonly, strong, nullable) UILabel *textLabel API_DEPRECATED("Use UIListContentConfiguration instead.", ios(3.0, API_TO_BE_DEPRECATED));
/// The label for the second line or the value, or nil in a cell of the default style.
@property (nonatomic, readonly, strong, nullable) UILabel *detailTextLabel API_DEPRECATED("Use UIListContentConfiguration instead.", ios(3.0, API_TO_BE_DEPRECATED));
/// The image at the cell's leading edge, or nil in a cell of the value2 style.
@property (nonatomic, readonly, strong, nullable) UIImageView *imageView API_DEPRECATED("Use UIListContentConfiguration instead.", ios(3.0, API_TO_BE_DEPRECATED));

@end

/// A cell's properties from before iOS 3, written in Objective-C: Swift on Mac Catalyst does not see them.
@interface UITableViewCell (UITableViewCellDeprecatedLabels)
/// Makes a cell of the default style at a frame.
- (instancetype)initWithFrame:(CGRect)frame reuseIdentifier:(nullable NSString *)reuseIdentifier API_DEPRECATED("", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The title label's text.
@property (nonatomic, copy, nullable) NSString *text API_DEPRECATED("Use the textLabel and detailTextLabel properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The title label's font.
@property (nonatomic, strong, nullable) UIFont *font API_DEPRECATED("Use the textLabel and detailTextLabel properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The title label's alignment.
@property (nonatomic) NSTextAlignment textAlignment API_DEPRECATED("Use the textLabel and detailTextLabel properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// How the title label truncates.
@property (nonatomic) NSLineBreakMode lineBreakMode API_DEPRECATED("Use the textLabel and detailTextLabel properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The title label's color.
@property (nonatomic, strong, nullable) UIColor *textColor API_DEPRECATED("Use the textLabel and detailTextLabel properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The title label's color while selected.
@property (nonatomic, strong, nullable) UIColor *selectedTextColor API_DEPRECATED("Use the textLabel and detailTextLabel properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The image view's image.
@property (nonatomic, strong, nullable) UIImage *image API_DEPRECATED("Use the imageView property instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The image view's image while selected.
@property (nonatomic, strong, nullable) UIImage *selectedImage API_DEPRECATED("Use the imageView property instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The object the edit and accessory actions are sent to; not retained.
@property (nonatomic, assign, nullable) id target API_DEPRECATED("Use the table view delegate instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// Whether the accessory hides while editing; YES by default.
@property (nonatomic) BOOL hidesAccessoryWhenEditing API_DEPRECATED("Use the editingAccessoryType and editingAccessoryView properties instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The action sent when the cell is edited.
@property (nonatomic, nullable) SEL editAction API_DEPRECATED("Use the table view delegate instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
/// The action sent when the accessory is tapped.
@property (nonatomic, nullable) SEL accessoryAction API_DEPRECATED("Use the table view delegate instead", ios(2.0, 3.0)) API_UNAVAILABLE(tvos);
@end

@interface UITableViewHeaderFooterView (UITableViewHeaderFooterViewLabels)
/// The label for the header or footer's text, in the content view.
@property (nonatomic, readonly, strong, nullable) UILabel *textLabel API_DEPRECATED("Use UIListContentConfiguration instead.", ios(6.0, API_TO_BE_DEPRECATED));
/// A second label, in the content view while it has text.
@property (nonatomic, readonly, strong, nullable) UILabel *detailTextLabel API_DEPRECATED("Use UIListContentConfiguration instead.", ios(6.0, API_TO_BE_DEPRECATED));
@end

NS_ASSUME_NONNULL_END
