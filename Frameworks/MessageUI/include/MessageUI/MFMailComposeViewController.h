#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// What became of a mail.
typedef NS_ENUM(NSInteger, MFMailComposeResult) {
    /// It was thrown away.
    MFMailComposeResultCancelled,
    /// It was kept as a draft.
    MFMailComposeResultSaved,
    /// It is on its way.
    MFMailComposeResultSent,
    /// It could not be kept or sent.
    MFMailComposeResultFailed
} API_AVAILABLE(ios(3.0));

/// The domain of the errors below.
extern NSErrorDomain const MFMailComposeErrorDomain API_AVAILABLE(ios(3.0));

/// Why a mail failed.
typedef NS_ENUM(NSInteger, MFMailComposeErrorCode) {
    /// It could not be kept.
    MFMailComposeErrorCodeSaveFailed,
    /// It could not be sent.
    MFMailComposeErrorCodeSendFailed
} API_AVAILABLE(ios(3.0));

@protocol MFMailComposeViewControllerDelegate;

/// Shows a mail to finish and send. There are no mail accounts here, which `canSendMail` says; a controller that is made all the same
/// is empty.
API_AVAILABLE(ios(3.0))
@interface MFMailComposeViewController : UINavigationController {
@private
    id _internal;
}
/// Whether there is an account to send mail with. There is none.
+ (BOOL)canSendMail;
/// What hears how it ended.
@property (nonatomic, nullable, weak) id<MFMailComposeViewControllerDelegate> mailComposeDelegate;
/// Sets the subject.
- (void)setSubject:(NSString *)subject;
/// Sets the addresses the mail goes to.
- (void)setToRecipients:(nullable NSArray<NSString *> *)toRecipients;
/// Sets the addresses that get a copy.
- (void)setCcRecipients:(nullable NSArray<NSString *> *)ccRecipients;
/// Sets the addresses that get a copy without the others knowing.
- (void)setBccRecipients:(nullable NSArray<NSString *> *)bccRecipients;
/// Sets the text, which is plain or HTML.
- (void)setMessageBody:(NSString *)body isHTML:(BOOL)isHTML;
/// Adds a file.
- (void)addAttachmentData:(NSData *)attachment mimeType:(NSString *)mimeType fileName:(NSString *)filename;
/// Sets the address to send from, if there is an account for it.
- (void)setPreferredSendingEmailAddress:(NSString *)emailAddress API_AVAILABLE(ios(11.0));
/// Adds a link to something to work on together. The block is told NO here.
- (void)insertCollaborationItemProvider:(NSItemProvider *)itemProvider completionHandler:(void (^)(BOOL))completionHandler API_AVAILABLE(ios(18.4));
@end

/// What hears how a mail ended.
@protocol MFMailComposeViewControllerDelegate <NSObject>
@optional
/// The user is done. The delegate closes the controller.
- (void)mailComposeController:(MFMailComposeViewController *)controller didFinishWithResult:(MFMailComposeResult)result error:(nullable NSError *)error;
@end

NS_ASSUME_NONNULL_END
