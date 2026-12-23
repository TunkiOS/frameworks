#import <MessageUI/MessageUI.h>

// There are no mail accounts here, so nobody reads what a mail is given back: it isn't kept.

@implementation MFMailDraft

- (instancetype)initWithSubject:(NSString *)subject body:(NSAttributedString *)body from:(NSString *)from to:(NSArray<NSString *> *)to
                             cc:(NSArray<NSString *> *)cc {
    if ((self = [super init])) {
        _subject = [subject copy];
        _body = [body copy];
        _from = [from copy];
        _to = [to copy];
        _cc = [cc copy];
    }
    return self;
}

@end

@implementation MFComposeAssistantViewController

- (instancetype)initWithDelegate:(id<MFComposeAssistantViewControllerDelegate>)delegate { return [super initWithNibName:nil bundle:nil]; }

@end

@implementation MFMailComposeViewController

+ (BOOL)canSendMail { return NO; }

- (void)setSubject:(NSString *)subject {}
- (void)setToRecipients:(NSArray<NSString *> *)toRecipients {}
- (void)setCcRecipients:(NSArray<NSString *> *)ccRecipients {}
- (void)setBccRecipients:(NSArray<NSString *> *)bccRecipients {}
- (void)setMessageBody:(NSString *)body isHTML:(BOOL)isHTML {}
- (void)addAttachmentData:(NSData *)attachment mimeType:(NSString *)mimeType fileName:(NSString *)filename {}
- (void)setPreferredSendingEmailAddress:(NSString *)emailAddress {}

- (void)insertCollaborationItemProvider:(NSItemProvider *)itemProvider completionHandler:(void (^)(BOOL))completionHandler {
    if (completionHandler) dispatch_async(dispatch_get_main_queue(), ^{ completionHandler(NO); });
}

@end
