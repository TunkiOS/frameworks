// Written for this project: Apple publishes no header for this class. The names and types are those the Objective-C runtime
// lists on macOS 27.0. The alert's type is a TLAlertType of ToneLibrary.
#import <AppKit/AppKit.h>

NS_ASSUME_NONNULL_BEGIN

@class TKTonePickerViewController;

/// Hears what a person picks.
@protocol TKTonePickerViewControllerDelegate <NSObject>
@optional
/// A person picked a tone, or the program did and got another one than that.
- (void)tonePickerViewController:(TKTonePickerViewController *)picker selectedToneWithIdentifier:(nullable NSString *)identifier;
@end

/// What the picker looks like.
typedef NS_ENUM(NSUInteger, TKTonePickerStyle) {
    /// A list.
    TKTonePickerStyleList,
    /// A pop-up button.
    TKTonePickerStylePopUpButton,
};

/// Lets a person pick the tone of an alert, and plays it.
@interface TKTonePickerViewController : NSViewController

/// A picker with the tones for a type of alert.
- (instancetype)initWithAlertType:(NSInteger)alertType style:(TKTonePickerStyle)style;

/// The type of alert.
@property (nonatomic, readonly) NSInteger alertType;
/// What it looks like.
@property (nonatomic, readonly) TKTonePickerStyle style;
/// What the alert is about in more detail.
@property (nonatomic, copy, nullable) NSString *topic;
/// Whether the default tone has a group of its own at the top.
@property (nonatomic) BOOL showsDefault;
/// The default tone. Nil sets it back to the type's.
@property (nonatomic, copy, null_resettable) NSString *defaultToneIdentifier;
/// Whether silence can be picked.
@property (nonatomic) BOOL showsNone;
/// Whether silence is above the tones rather than below.
@property (nonatomic, getter=isNoneAtTop) BOOL noneAtTop;
/// The tone that is picked. Nil stands for the default, unless that has a group of its own.
@property (nonatomic, copy, nullable) NSString *selectedToneIdentifier;
/// Hears what a person picks.
@property (nonatomic, weak, nullable) id<TKTonePickerViewControllerDelegate> delegate;
/// The control that a person picks with.
@property (nonatomic, readonly) NSResponder *tonePickerResponder;

/// Ends the sound of the tone that was picked last.
- (void)stopTonePreview;

@end

NS_ASSUME_NONNULL_END
