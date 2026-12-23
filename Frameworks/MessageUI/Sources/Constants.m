#import <MessageUI/MessageUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");
__asm__(".linker_option \"-framework\", \"UIKit\"");

NSErrorDomain const MFMailComposeErrorDomain = @"MFMailComposeErrorDomain";
NSString *const MFMessageComposeViewControllerAttachmentURL = @"__kMFMessageComposeViewControllerAttachmentURL";
NSString *const MFMessageComposeViewControllerAttachmentAlternateFilename = @"__kMFMessageComposeViewControllerAttachmentAlternateFilename";
NSString *const MFMessageComposeViewControllerTextMessageAvailabilityDidChangeNotification = @"__kMFMessageComposeViewControllerTextMessageAvailabilityDidChangeNotification";
NSString *const MFMessageComposeViewControllerTextMessageAvailabilityKey = @"__kMFMessageComposeViewControllerTextMessageAvailabilityKey";
