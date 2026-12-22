#pragma once
#include <os/availability.h>
#import <Intents/INIntent.h>
#import <Intents/INIntentResolutionResult.h>
#import <Intents/INConditionalOperator.h>
#import <Intents/INMessageAttributeOptions.h>

@class INDateComponentsRange;
@class INDateComponentsRangeResolutionResult;
@class INMessageAttributeOptionsResolutionResult;
@class INPerson;
@class INPersonResolutionResult;
@class INSpeakableString;
@class INSpeakableStringResolutionResult;
@class INStringResolutionResult;

#ifdef __cplusplus
extern "C" {
#endif

/// A request to search for messages.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForMessagesIntent : INIntent
/// Makes one from the given parts.
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients senders:(nullable NSArray<INPerson *> *)senders searchTerms:(nullable NSArray<NSString *> *)searchTerms attributes:(INMessageAttributeOptions)attributes dateTimeRange:(nullable INDateComponentsRange *)dateTimeRange identifiers:(nullable NSArray<NSString *> *)identifiers notificationIdentifiers:(nullable NSArray<NSString *> *)notificationIdentifiers speakableGroupNames:(nullable NSArray<INSpeakableString *> *)speakableGroupNames conversationIdentifiers:(nullable NSArray<NSString *> *)conversationIdentifiers __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(12.0), watchos(5.0), macos(10.14));
/// The recipients.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *recipients;
/// How many of the recipients have to be so.
@property (readonly, assign, atomic) INConditionalOperator recipientsOperator;
/// The senders.
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *senders;
/// How many of the senders have to be so.
@property (readonly, assign, atomic) INConditionalOperator sendersOperator;
/// The search terms.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *searchTerms;
/// How many of the search terms have to be so.
@property (readonly, assign, atomic) INConditionalOperator searchTermsOperator;
/// The attributes.
@property (readonly, assign, atomic) INMessageAttributeOptions attributes;
/// The date time range.
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateTimeRange;
/// The identifiers.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *identifiers;
/// How many of the identifiers have to be so.
@property (readonly, assign, atomic) INConditionalOperator identifiersOperator;
/// The notification identifiers.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *notificationIdentifiers;
/// How many of the notification identifiers have to be so.
@property (readonly, assign, atomic) INConditionalOperator notificationIdentifiersOperator;
/// The speakable group names.
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *speakableGroupNames API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// How many of the speakable group names have to be so.
@property (readonly, assign, atomic) INConditionalOperator speakableGroupNamesOperator API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
/// The conversation identifiers.
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *conversationIdentifiers API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos);
/// How many of the conversation identifiers have to be so.
@property (readonly, assign, atomic) INConditionalOperator conversationIdentifiersOperator API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos);
@end

@class INSearchForMessagesIntentResponse;

/// Something that can search for messages.
API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForMessagesIntentHandling <NSObject>
/// Does it, and calls the block with the answer.
- (void)handleSearchForMessages:(nonnull INSearchForMessagesIntent *)intent completion:(nonnull void (^)(INSearchForMessagesIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
/// Finds out whether it can be done, and calls the block with the answer.
- (void)confirmSearchForMessages:(nonnull INSearchForMessagesIntent *)intent completion:(nonnull void (^)(INSearchForMessagesIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
/// Looks at the recipients, and calls the block with what the app makes of it.
- (void)resolveRecipientsForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveRecipients(for:with:)")));
/// Looks at the senders, and calls the block with what the app makes of it.
- (void)resolveSendersForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveSenders(for:with:)")));
/// Looks at the attributes, and calls the block with what the app makes of it.
- (void)resolveAttributesForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(INMessageAttributeOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAttributes(for:with:)")));
/// Looks at the date time range, and calls the block with what the app makes of it.
- (void)resolveDateTimeRangeForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateTimeRange(for:with:)")));
/// Looks at the group names, and calls the block with what the app makes of it.
- (void)resolveGroupNamesForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveGroupNames(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos);
/// Looks at the speakable group names, and calls the block with what the app makes of it.
- (void)resolveSpeakableGroupNamesForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSpeakableStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveSpeakableGroupNames(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
