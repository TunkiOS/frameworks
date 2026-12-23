#import <MessageUI/MFMessageComposeViewController+UPI.h>
#import <MessageUI/MessageUI.h>

// Nothing here sends messages. A message keeps its text and who it is for, which programs can read back.

@implementation MFMessageComposeViewController

+ (BOOL)canSendText { return NO; }
+ (BOOL)canSendSubject { return NO; }
+ (BOOL)canSendAttachments { return NO; }
+ (BOOL)isSupportedAttachmentUTI:(NSString *)uti { return NO; }

- (void)disableUserAttachments {}
- (BOOL)addAttachmentURL:(NSURL *)attachmentURL withAlternateFilename:(NSString *)alternateFilename { return NO; }
- (BOOL)addAttachmentData:(NSData *)attachmentData typeIdentifier:(NSString *)uti filename:(NSString *)filename { return NO; }
- (BOOL)insertCollaborationItemProvider:(NSItemProvider *)itemProvider { return NO; }

@end

@implementation MFMessageComposeViewController (UPI)

- (void)setUPIVerificationCodeSendCompletion:(void (^)(BOOL didSend))completion {}

@end
