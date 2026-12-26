#import <Foundation/Foundation.h>
#import <UIKit/UIDropProposal.h>

NS_ASSUME_NONNULL_BEGIN

/// Where dropped text goes.
typedef NS_ENUM(NSUInteger, UITextDropAction) {
    /// To the place it is dropped on, leaving other text alone.
    UITextDropActionInsert = 0,
    /// In place of the selection; where nothing is selected, as an insertion.
    UITextDropActionReplaceSelection,
    /// In place of the whole text.
    UITextDropActionReplaceAll,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextDropProposal.Action);

/// What a person sees while dropped text loads.
typedef NS_ENUM(NSUInteger, UITextDropProgressMode) {
    /// The system's progress view.
    UITextDropProgressModeSystem = 0,
    /// Nothing; the program shows its own.
    UITextDropProgressModeCustom
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextDropProposal.ProgressMode);

/// Who puts dropped text in.
typedef NS_ENUM(NSUInteger, UITextDropPerformer) {
    /// The text view or field.
    UITextDropPerformerView = 0,
    /// The drop delegate, as it is told of the drop.
    UITextDropPerformerDelegate,
} API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_NAME(UITextDropProposal.Performer);

/// What a text would do with a drop.
API_AVAILABLE(ios(11.0)) API_UNAVAILABLE(watchos, tvos) NS_SWIFT_UI_ACTOR
@interface UITextDropProposal : UIDropProposal <NSCopying>
/// Where the text goes; an insertion at first.
@property (nonatomic) UITextDropAction dropAction;
/// What is shown while it loads; the system's progress view at first.
@property (nonatomic) UITextDropProgressMode dropProgressMode;
/// Whether text dropped on the view it is from is moved without loading it or asking the delegates; YES at first.
@property (nonatomic) BOOL useFastSameViewOperations;
/// Who puts the text in; the view at first.
@property (nonatomic) UITextDropPerformer dropPerformer;
@end

NS_ASSUME_NONNULL_END
