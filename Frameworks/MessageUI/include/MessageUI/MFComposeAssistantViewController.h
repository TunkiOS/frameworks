#import <Foundation/Foundation.h>
#import <MessageUI/MFMailDraft.h>
#import <UIKit/UIKit.h>

@class MFComposeAssistantViewController;

NS_ASSUME_NONNULL_BEGIN

/// What gets the draft that a compose assistant makes.
@protocol MFComposeAssistantViewControllerDelegate <NSObject>
/// The assistant has made a draft.
- (void)composeAssistantViewController:(MFComposeAssistantViewController *)controller didComposeDraft:(MFMailDraft *)draft;
@end

/// Helps to write a mail. There is no assistant here, so no draft is ever made.
@interface MFComposeAssistantViewController : UIViewController
/// Makes an assistant that hands its drafts to a delegate.
- (instancetype)initWithDelegate:(id<MFComposeAssistantViewControllerDelegate>)delegate;
@end

NS_ASSUME_NONNULL_END
