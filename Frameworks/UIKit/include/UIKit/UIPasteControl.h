#import <Foundation/Foundation.h>
#import <UIKit/UIControl.h>
#import <UIKit/UIButtonConfiguration.h>
#import <UIKit/UIGeometry.h>
#import <UIKit/UIPasteConfiguration.h>

NS_ASSUME_NONNULL_BEGIN

@class UIColor;

/// What a paste control shows.
typedef NS_ENUM(NSUInteger, UIPasteControlDisplayMode) {
    /// An icon and the word Paste.
    UIPasteControlDisplayModeIconAndLabel,
    /// The icon only.
    UIPasteControlDisplayModeIconOnly,
    /// The word only.
    UIPasteControlDisplayModeLabelOnly,
    /// An arrow and the word.
    UIPasteControlDisplayModeArrowAndLabel
} API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPasteControl.DisplayMode);

/// How a paste control looks.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_NAME(UIPasteControl.Configuration) NS_SWIFT_UI_ACTOR
@interface UIPasteControlConfiguration : NSObject <NSSecureCoding>
/// What the control shows; the icon and label at first.
@property (nonatomic, assign) UIPasteControlDisplayMode displayMode;
/// How the corners are rounded; the medium style at first.
@property (nonatomic, assign) UIButtonConfigurationCornerStyle cornerStyle NS_REFINED_FOR_SWIFT;
/// The corner radius, used with the fixed corner style.
@property (nonatomic, assign) CGFloat cornerRadius;
/// Which side of the label the icon sits on.
@property (nonatomic, assign) NSDirectionalRectEdge imagePlacement;
/// The colour of the icon and label; nil for the system's.
@property (nonatomic, nullable, strong) UIColor *baseForegroundColor;
/// The colour behind them; nil for the system's.
@property (nonatomic, nullable, strong) UIColor *baseBackgroundColor;
@end

/// A button the system draws that pastes into its target without asking the
/// user's leave. There is no system pasteboard prompt here, so the control
/// draws nothing and pastes only when sent its action.
API_AVAILABLE(ios(16.0)) API_UNAVAILABLE(tvos, watchos) NS_SWIFT_UI_ACTOR
@interface UIPasteControl : UIControl
/// How the control looks; a copy of the one it was made with.
@property (nonatomic, readonly) UIPasteControlConfiguration *configuration;
/// What the control pastes into; not retained. Its paste configuration is
/// what the control takes.
@property (nonatomic, nullable, weak) id<UIPasteConfigurationSupporting> target;
/// A control that looks as the configuration says.
- (instancetype)initWithConfiguration:(UIPasteControlConfiguration *)configuration NS_DESIGNATED_INITIALIZER;
/// A control read back from an archive.
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_DESIGNATED_INITIALIZER;
/// A control of the frame with the default look.
- (instancetype)initWithFrame:(CGRect)frame NS_DESIGNATED_INITIALIZER;
@end

NS_ASSUME_NONNULL_END
