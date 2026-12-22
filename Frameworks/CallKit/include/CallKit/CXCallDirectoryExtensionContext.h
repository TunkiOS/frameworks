#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>
#import <CallKit/CXCallDirectory.h>

@class CXCallDirectoryExtensionContext;

#ifdef __cplusplus
extern "C" {
#endif

/// Is told if a request fails.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, tvos, watchos)
@protocol CXCallDirectoryExtensionContextDelegate <NSObject>
/// The numbers of an extension were not accepted.
- (void)requestFailedForExtensionContext:(nonnull CXCallDirectoryExtensionContext *)extensionContext withError:(nonnull NSError *)error;
@end

/// Takes the numbers that an extension blocks or knows the names of.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos, tvos)
@interface CXCallDirectoryExtensionContext : NSExtensionContext
/// Is told if the request fails.
@property (nonatomic, weak, nullable) id<CXCallDirectoryExtensionContextDelegate> delegate;
/// Whether only changes since the last time are wanted.
@property (readonly, getter=isIncremental, nonatomic) BOOL incremental API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos);
/// Blocks a number. Numbers must come in ascending order.
- (void)addBlockingEntryWithNextSequentialPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber;
/// No longer blocks a number, if only changes are wanted.
- (void)removeBlockingEntryWithPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos);
/// No longer blocks any number, if only changes are wanted.
- (void)removeAllBlockingEntries API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos);
/// Gives a name to a number. Numbers must come in ascending order.
- (void)addIdentificationEntryWithNextSequentialPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber label:(nonnull NSString *)label;
/// Removes the names of a number, if only changes are wanted.
- (void)removeIdentificationEntryWithPhoneNumber:(CXCallDirectoryPhoneNumber)phoneNumber API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos);
/// Removes all names, if only changes are wanted.
- (void)removeAllIdentificationEntries API_AVAILABLE(ios(11.0), macCatalyst(13.0)) API_UNAVAILABLE(macos, watchos);
/// Says that all numbers were given.
- (void)completeRequestWithCompletionHandler:(nullable void (^)(BOOL))completion;
/// Not for this kind of extension: use the method above.
- (void)completeRequestReturningItems:(nullable NSArray *)items completionHandler:(void (^ _Nullable)(BOOL))completionHandler __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
