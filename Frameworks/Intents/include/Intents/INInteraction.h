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

enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0)) INIntentHandlingStatus : NSInteger {
    INIntentHandlingStatusUnspecified = 0,
    INIntentHandlingStatusReady,
    INIntentHandlingStatusInProgress,
    INIntentHandlingStatusSuccess,
    INIntentHandlingStatusFailure,
    INIntentHandlingStatusDeferredToApplication,
    INIntentHandlingStatusUserConfirmationRequired API_AVAILABLE(ios(12.0), watchos(5.0))
};
enum __attribute__((enum_extensibility(open))) INInteractionDirection : NSInteger;
typedef enum INInteractionDirection INInteractionDirection;

enum API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0)) INInteractionDirection : NSInteger {
    INInteractionDirectionUnspecified = 0,
    INInteractionDirectionOutgoing,
    INInteractionDirectionIncoming
};

API_AVAILABLE(ios(10.0), macos(11.0), watchos(3.2), tvos(14.0))
@interface INInteraction : NSObject <NSSecureCoding, NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithIntent:(nonnull INIntent *)intent response:(nullable INIntentResponse *)response __attribute__((objc_designated_initializer));
- (void)donateInteractionWithCompletion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("donate(completion:)")));
+ (void)deleteAllInteractionsWithCompletion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("deleteAll(completion:)")));
+ (void)deleteInteractionsWithIdentifiers:(nonnull NSArray<NSString *> *)identifiers completion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("delete(with:completion:)")));
+ (void)deleteInteractionsWithGroupIdentifier:(nonnull NSString *)groupIdentifier completion:(void (^ _Nullable)(NSError * _Nullable))completion __attribute__((swift_name("delete(with:completion:)")));
@property (readonly, copy, atomic) INIntent * _Nonnull intent;
@property (readonly, copy, atomic, nullable) INIntentResponse *intentResponse;
@property (readonly, atomic) INIntentHandlingStatus intentHandlingStatus;
@property (assign, atomic) INInteractionDirection direction;
@property (copy, atomic, nullable) NSDateInterval *dateInterval;
@property (copy, atomic) NSString * _Nonnull identifier;
@property (copy, atomic, nullable) NSString *groupIdentifier;
@end

#ifdef __cplusplus
}
#endif
