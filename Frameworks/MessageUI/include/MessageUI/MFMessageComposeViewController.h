#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// What became of a message.
typedef NS_ENUM(NSInteger, MessageComposeResult) {
    /// It was thrown away.
    MessageComposeResultCancelled,
    /// It is on its way.
    MessageComposeResultSent,
    /// It could not be sent.
    MessageComposeResultFailed
} API_AVAILABLE(ios(4.0));

/// The key of an attachment's URL in `attachments`.
extern NSString *const MFMessageComposeViewControllerAttachmentURL;
/// The key of the name an attachment is shown with in `attachments`.
extern NSString *const MFMessageComposeViewControllerAttachmentAlternateFilename;
/// Posted when messages can or can no longer be sent. It is never posted here.
extern NSString *const MFMessageComposeViewControllerTextMessageAvailabilityDidChangeNotification API_AVAILABLE(ios(5.0));
/// The key of whether messages can be sent in that notification.
extern NSString *const MFMessageComposeViewControllerTextMessageAvailabilityKey API_AVAILABLE(ios(5.0));

@class MSMessage;
@protocol MFMessageComposeViewControllerDelegate;

/// Shows a message to finish and send. Nothing here sends messages, which `canSendText` says; a controller that is made all the same is
/// empty.
API_AVAILABLE(ios(4.0))
@interface MFMessageComposeViewController : UINavigationController {
}
/// Whether messages can be sent. They can't.
+ (BOOL)canSendText;
/// Whether messages can have a subject. They can't.
+ (BOOL)canSendSubject API_AVAILABLE(ios(7.0));
/// Whether messages can have files. They can't.
+ (BOOL)canSendAttachments API_AVAILABLE(ios(7.0));
/// Whether files of a type can be sent. None can.
+ (BOOL)isSupportedAttachmentUTI:(NSString *)uti API_AVAILABLE(ios(7.0));
/// What hears how it ended.
@property (nonatomic, nullable, weak) id<MFMessageComposeViewControllerDelegate> messageComposeDelegate;
/// Keeps the user from adding files.
- (void)disableUserAttachments API_AVAILABLE(ios(7.0));
/// The numbers and addresses the message goes to.
@property (nonatomic, nullable, copy) NSArray<NSString *> *recipients;
/// The text.
@property (nonatomic, nullable, copy) NSString *body;
/// The subject.
@property (nonatomic, nullable, copy) NSString *subject API_AVAILABLE(ios(7.0));
/// The files that were added, as dictionaries with the keys above.
@property (nonatomic, nullable, readonly, copy) NSArray<NSDictionary *> *attachments API_AVAILABLE(ios(7.0));
/// An interactive message.
@property (nonatomic, nullable, copy) MSMessage *message API_AVAILABLE(ios(10.0)) API_UNAVAILABLE(visionos);
/// Adds a file, which fails here.
- (BOOL)addAttachmentURL:(NSURL *)attachmentURL withAlternateFilename:(nullable NSString *)alternateFilename API_AVAILABLE(ios(7.0));
/// Adds data as a file, which fails here.
- (BOOL)addAttachmentData:(NSData *)attachmentData typeIdentifier:(NSString *)uti filename:(NSString *)filename API_AVAILABLE(ios(7.0));
/// Adds a link to something to work on together, which fails here.
- (BOOL)insertCollaborationItemProvider:(NSItemProvider *)itemProvider API_AVAILABLE(macos(13.0), ios(16.0));
@end

/// What hears how a message ended.
@protocol MFMessageComposeViewControllerDelegate <NSObject>
@required
/// The user is done. The delegate closes the controller.
- (void)messageComposeViewController:(MFMessageComposeViewController *)controller didFinishWithResult:(MessageComposeResult)result;
@end

NS_ASSUME_NONNULL_END
