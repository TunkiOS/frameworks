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

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@interface INSearchForMessagesIntent : INIntent
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients senders:(nullable NSArray<INPerson *> *)senders searchTerms:(nullable NSArray<NSString *> *)searchTerms attributes:(INMessageAttributeOptions)attributes dateTimeRange:(nullable INDateComponentsRange *)dateTimeRange identifiers:(nullable NSArray<NSString *> *)identifiers notificationIdentifiers:(nullable NSArray<NSString *> *)notificationIdentifiers speakableGroupNames:(nullable NSArray<INSpeakableString *> *)speakableGroupNames conversationIdentifiers:(nullable NSArray<NSString *> *)conversationIdentifiers __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(12.0), watchos(5.0), macos(10.14));
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *recipients;
@property (readonly, assign, atomic) INConditionalOperator recipientsOperator;
@property (readonly, copy, atomic, nullable) NSArray<INPerson *> *senders;
@property (readonly, assign, atomic) INConditionalOperator sendersOperator;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *searchTerms;
@property (readonly, assign, atomic) INConditionalOperator searchTermsOperator;
@property (readonly, assign, atomic) INMessageAttributeOptions attributes;
@property (readonly, copy, atomic, nullable) INDateComponentsRange *dateTimeRange;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *identifiers;
@property (readonly, assign, atomic) INConditionalOperator identifiersOperator;
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *notificationIdentifiers;
@property (readonly, assign, atomic) INConditionalOperator notificationIdentifiersOperator;
@property (readonly, copy, atomic, nullable) NSArray<INSpeakableString *> *speakableGroupNames API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, assign, atomic) INConditionalOperator speakableGroupNamesOperator API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *conversationIdentifiers API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos);
@property (readonly, assign, atomic) INConditionalOperator conversationIdentifiersOperator API_AVAILABLE(ios(12.0), watchos(5.0)) API_UNAVAILABLE(macos);
@end

@class INSearchForMessagesIntentResponse;

API_AVAILABLE(ios(10.0), watchos(3.2)) API_UNAVAILABLE(macos, tvos)
@protocol INSearchForMessagesIntentHandling <NSObject>
- (void)handleSearchForMessages:(nonnull INSearchForMessagesIntent *)intent completion:(nonnull void (^)(INSearchForMessagesIntentResponse * _Nonnull))completion __attribute__((swift_name("handle(intent:completion:)")));
@optional
- (void)confirmSearchForMessages:(nonnull INSearchForMessagesIntent *)intent completion:(nonnull void (^)(INSearchForMessagesIntentResponse * _Nonnull))completion __attribute__((swift_name("confirm(intent:completion:)")));
- (void)resolveRecipientsForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveRecipients(for:with:)")));
- (void)resolveSendersForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INPersonResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveSenders(for:with:)")));
- (void)resolveAttributesForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(INMessageAttributeOptionsResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveAttributes(for:with:)")));
- (void)resolveDateTimeRangeForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(INDateComponentsRangeResolutionResult * _Nonnull))completion __attribute__((swift_name("resolveDateTimeRange(for:with:)")));
- (void)resolveGroupNamesForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveGroupNames(for:with:)"))) API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0)) API_UNAVAILABLE(macos);
- (void)resolveSpeakableGroupNamesForSearchForMessages:(nonnull INSearchForMessagesIntent *)intent withCompletion:(nonnull void (^)(NSArray<INSpeakableStringResolutionResult *> * _Nonnull))completion __attribute__((swift_name("resolveSpeakableGroupNames(for:with:)"))) API_AVAILABLE(ios(11.0), watchos(4.0)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
