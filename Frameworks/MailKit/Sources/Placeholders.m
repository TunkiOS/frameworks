// Placeholder bodies for what MailKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <MailKit/MailKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "MailKit: %s is not implemented\n", name);
    abort();
}


@implementation MEAddressAnnotation
+ (nonnull MEAddressAnnotation *)errorWithLocalizedDescription:(nonnull NSString *)localizedDescription { Stop(__func__); }
+ (nonnull MEAddressAnnotation *)warningWithLocalizedDescription:(nonnull NSString *)localizedDescription { Stop(__func__); }
+ (nonnull MEAddressAnnotation *)successWithLocalizedDescription:(nonnull NSString *)localizedDescription { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEComposeContext
- (NSUUID *)contextID { Stop(__func__); }
- (MEMessage *)originalMessage { Stop(__func__); }
- (MEComposeUserAction)action { Stop(__func__); }
- (BOOL)isEncrypted { Stop(__func__); }
- (BOOL)shouldEncrypt { Stop(__func__); }
- (BOOL)isSigned { Stop(__func__); }
- (BOOL)shouldSign { Stop(__func__); }
@end

@implementation MEComposeSession
- (NSUUID *)sessionID { Stop(__func__); }
- (MEMessage *)mailMessage { Stop(__func__); }
- (MEComposeContext *)composeContext { Stop(__func__); }
- (void)reloadSession { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEDecodedMessage
- (NSData *)rawData { Stop(__func__); }
- (MEMessageSecurityInformation *)securityInformation { Stop(__func__); }
- (NSData *)context { Stop(__func__); }
- (MEDecodedMessageBanner *)banner { Stop(__func__); }
- (nonnull instancetype)initWithData:(nullable NSData *)rawData securityInformation:(nonnull MEMessageSecurityInformation *)securityInformation context:(nullable NSData *)context { Stop(__func__); }
- (nonnull instancetype)initWithData:(nullable NSData *)rawData securityInformation:(nonnull MEMessageSecurityInformation *)securityInformation context:(nullable NSData *)context banner:(nullable MEDecodedMessageBanner *)banner { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEDecodedMessageBanner
- (NSString *)title { Stop(__func__); }
- (NSString *)primaryActionTitle { Stop(__func__); }
- (BOOL)isDismissable { Stop(__func__); }
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title primaryActionTitle:(nonnull NSString *)primaryActionTitle dismissable:(BOOL)dismissable { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MEEmailAddress
- (NSString *)rawString { Stop(__func__); }
- (NSString *)addressString { Stop(__func__); }
- (nonnull instancetype)initWithRawString:(nonnull NSString *)rawString { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation MEEncodedOutgoingMessage
- (nonnull instancetype)initWithRawData:(nonnull NSData *)rawData isSigned:(BOOL)isSigned isEncrypted:(BOOL)isEncrypted { Stop(__func__); }
- (NSData *)rawData { Stop(__func__); }
- (BOOL)isSigned { Stop(__func__); }
- (BOOL)isEncrypted { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEExtensionManager
+ (void)reloadContentBlockerWithIdentifier:(nonnull NSString *)identifier completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
+ (void)reloadVisibleMessagesWithCompletionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler { Stop(__func__); }
@end

@implementation MEExtensionViewController
@end

@implementation MEMessage
- (MEMessageState)state { Stop(__func__); }
- (MEMessageEncryptionState)encryptionState { Stop(__func__); }
- (NSString *)subject { Stop(__func__); }
- (MEEmailAddress *)fromAddress { Stop(__func__); }
- (NSArray<MEEmailAddress *> *)toAddresses { Stop(__func__); }
- (NSArray<MEEmailAddress *> *)ccAddresses { Stop(__func__); }
- (NSArray<MEEmailAddress *> *)bccAddresses { Stop(__func__); }
- (NSArray<MEEmailAddress *> *)replyToAddresses { Stop(__func__); }
- (NSArray<MEEmailAddress *> *)allRecipientAddresses { Stop(__func__); }
- (NSDate *)dateSent { Stop(__func__); }
- (NSDate *)dateReceived { Stop(__func__); }
- (NSDictionary<NSString *,NSArray<NSString *> *> *)headers { Stop(__func__); }
- (NSData *)rawData { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEMessageAction
+ (MEMessageAction *)moveToTrashAction { Stop(__func__); }
+ (MEMessageAction *)moveToArchiveAction { Stop(__func__); }
+ (MEMessageAction *)moveToJunkAction { Stop(__func__); }
+ (MEMessageAction *)markAsReadAction { Stop(__func__); }
+ (MEMessageAction *)markAsUnreadAction { Stop(__func__); }
+ (nonnull instancetype)flagActionWithFlag:(MEMessageActionFlag)flag { Stop(__func__); }
+ (nonnull instancetype)setBackgroundColorActionWithColor:(MEMessageActionMessageColor)color { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEMessageActionDecision
+ (MEMessageActionDecision *)invokeAgainWithBody { Stop(__func__); }
+ (nonnull instancetype)decisionApplyingAction:(nonnull MEMessageAction *)action { Stop(__func__); }
+ (nonnull instancetype)decisionApplyingActions:(nonnull NSArray<MEMessageAction *> *)actions { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEMessageEncodingResult
- (MEEncodedOutgoingMessage *)encodedMessage { Stop(__func__); }
- (NSError *)signingError { Stop(__func__); }
- (NSError *)encryptionError { Stop(__func__); }
- (nonnull instancetype)initWithEncodedMessage:(nullable MEEncodedOutgoingMessage *)encodedMessage signingError:(nullable NSError *)signingError encryptionError:(nullable NSError *)encryptionError { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEMessageSecurityInformation
- (NSArray<MEMessageSigner *> *)signers { Stop(__func__); }
- (BOOL)isEncrypted { Stop(__func__); }
- (NSError *)signingError { Stop(__func__); }
- (NSError *)encryptionError { Stop(__func__); }
- (BOOL)shouldBlockRemoteContent { Stop(__func__); }
- (NSString *)localizedRemoteContentBlockingReason { Stop(__func__); }
- (nonnull instancetype)initWithSigners:(nonnull NSArray<MEMessageSigner *> *)signers isEncrypted:(BOOL)isEncrypted signingError:(nullable NSError *)signingError encryptionError:(nullable NSError *)encryptionError { Stop(__func__); }
- (nonnull instancetype)initWithSigners:(nonnull NSArray<MEMessageSigner *> *)signers isEncrypted:(BOOL)isEncrypted signingError:(nullable NSError *)signingError encryptionError:(nullable NSError *)encryptionError shouldBlockRemoteContent:(BOOL)shouldBlockRemoteContent localizedRemoteContentBlockingReason:(nullable NSString *)localizedRemoteContentBlockingReason { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEMessageSigner
- (NSArray<MEEmailAddress *> *)emailAddresses { Stop(__func__); }
- (NSString *)label { Stop(__func__); }
- (NSData *)context { Stop(__func__); }
- (nonnull instancetype)initWithEmailAddresses:(nonnull NSArray<MEEmailAddress *> *)emailAddresses signatureLabel:(nonnull NSString *)label context:(nullable NSData *)context { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation MEOutgoingMessageEncodingStatus
- (BOOL)canSign { Stop(__func__); }
- (BOOL)canEncrypt { Stop(__func__); }
- (NSError *)securityError { Stop(__func__); }
- (NSArray<MEEmailAddress *> *)addressesFailingEncryption { Stop(__func__); }
- (nonnull instancetype)initWithCanSign:(BOOL)canSign canEncrypt:(BOOL)canEncrypt securityError:(nullable NSError *)securityError addressesFailingEncryption:(nonnull NSArray<MEEmailAddress *> *)addressesFailingEncryption { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end
