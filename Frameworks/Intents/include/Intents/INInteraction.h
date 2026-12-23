#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@class INIntent;
@class INIntentResponse;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) INIntentHandlingStatus : NSInteger;
typedef enum INIntentHandlingStatus INIntentHandlingStatus;

/// How far a request is.
enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0)) INIntentHandlingStatus : NSInteger {
    /// Nothing was said.
    INIntentHandlingStatusUnspecified = 0,
    /// Ready.
    INIntentHandlingStatusReady,
    /// In progress.
    INIntentHandlingStatusInProgress,
    /// Success.
    INIntentHandlingStatusSuccess,
    /// Failure.
    INIntentHandlingStatusFailure,
    /// Deferred to application.
    INIntentHandlingStatusDeferredToApplication,
    /// User confirmation required.
    INIntentHandlingStatusUserConfirmationRequired API_AVAILABLE(ios(12.0), watchos(5.0))
};
enum __attribute__((enum_extensibility(open))) INInteractionDirection : NSInteger;
typedef enum INInteractionDirection INInteractionDirection;

/// Who began something.
enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0)) INInteractionDirection : NSInteger {
    /// Nothing was said.
    INInteractionDirectionUnspecified = 0,
    /// Outgoing.
    INInteractionDirectionOutgoing,
    /// Incoming.
    INInteractionDirectionIncoming
};

/// A request and its answer, to be remembered.
API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INInteraction : NSObject <NSSecureCoding, NSCopying>
/// Makes one with nothing in it.
- (nonnull instancetype)init __attribute__((unavailable));
/// Makes one from the given parts.
- (nonnull instancetype)initWithIntent:(nonnull INIntent *)intent response:(nullable INIntentResponse *)response __attribute__((objc_designated_initializer));
/// Has it remembered.
- (void)donateInteractionWithCompletion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("donate(completion:)")));
/// Has everything of the app forgotten.
+ (void)deleteAllInteractionsWithCompletion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("deleteAll(completion:)")));
/// Has some of them forgotten.
+ (void)deleteInteractionsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("delete(with:completion:)")));
/// Has a group of them forgotten.
+ (void)deleteInteractionsWithGroupIdentifier:(nonnull NSString *)groupIdentifier completion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("delete(with:completion:)")));
/// The request.
@property (readonly, copy, atomic) INIntent * _Nonnull intent;
/// The intent response.
@property (readonly, copy, atomic, nullable) INIntentResponse *intentResponse;
/// The intent handling status.
@property (readonly, atomic) INIntentHandlingStatus intentHandlingStatus;
/// Who began it.
@property (assign, atomic) INInteractionDirection direction;
/// The date interval.
@property (copy, atomic, nullable) NSDateInterval *dateInterval;
/// What tells it from others.
@property (copy, atomic) NSString * _Nonnull identifier;
/// The group identifier.
@property (copy, atomic, nullable) NSString *groupIdentifier;
@end

#ifdef __cplusplus
}
#endif
