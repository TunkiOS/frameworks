#pragma once
#include <os/availability.h>
#import <Intents/INSearchForMessagesIntent.h>

@interface INSearchForMessagesIntent(DeprecatedSearchForMessages)
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients senders:(nullable NSArray<INPerson *> *)senders searchTerms:(nullable NSArray<NSString *> *)searchTerms attributes:(INMessageAttributeOptions)attributes dateTimeRange:(nullable INDateComponentsRange *)dateTimeRange identifiers:(nullable NSArray<NSString *> *)identifiers notificationIdentifiers:(nullable NSArray<NSString *> *)notificationIdentifiers groupNames:(nullable NSArray<NSString *> *)groupNames API_DEPRECATED("No longer supported.", ios(10.0, 11.0), watchos(3.2, 4.0), macos(10.12, 10.13));
- (nonnull instancetype)initWithRecipients:(nullable NSArray<INPerson *> *)recipients senders:(nullable NSArray<INPerson *> *)senders searchTerms:(nullable NSArray<NSString *> *)searchTerms attributes:(INMessageAttributeOptions)attributes dateTimeRange:(nullable INDateComponentsRange *)dateTimeRange identifiers:(nullable NSArray<NSString *> *)identifiers notificationIdentifiers:(nullable NSArray<NSString *> *)notificationIdentifiers speakableGroupNames:(nullable NSArray<INSpeakableString *> *)speakableGroupNames API_DEPRECATED("No longer supported.", ios(11.0, 12.0), watchos(4.0, 5.0), macos(10.13, 10.14));
@property (readonly, copy, atomic, nullable) NSArray<NSString *> *groupNames API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(10.12, 10.13), watchos(3.2, 4.0));
@property (readonly, assign, atomic) INConditionalOperator groupNamesOperator API_DEPRECATED("No longer supported.", ios(10.0, 11.0), macos(10.12, 10.13), watchos(3.2, 4.0));
@end
