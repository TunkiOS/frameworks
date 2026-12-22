// Placeholder bodies for what CallKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CallKit/CallKit.h>
#import <CallKit/CXAction.h>
#import <CallKit/CXAnswerCallAction.h>
#import <CallKit/CXBase.h>
#import <CallKit/CXCall.h>
#import <CallKit/CXCallAction.h>
#import <CallKit/CXCallController.h>
#import <CallKit/CXCallDirectory.h>
#import <CallKit/CXCallDirectoryExtensionContext.h>
#import <CallKit/CXCallDirectoryManager.h>
#import <CallKit/CXCallDirectoryProvider.h>
#import <CallKit/CXCallObserver.h>
#import <CallKit/CXCallUpdate.h>
#import <CallKit/CXEndCallAction.h>
#import <CallKit/CXError.h>
#import <CallKit/CXHandle.h>
#import <CallKit/CXPlayDTMFCallAction.h>
#import <CallKit/CXProvider.h>
#import <CallKit/CXProviderConfiguration.h>
#import <CallKit/CXSetGroupCallAction.h>
#import <CallKit/CXSetHeldCallAction.h>
#import <CallKit/CXSetMutedCallAction.h>
#import <CallKit/CXSetTranslatingCallAction.h>
#import <CallKit/CXStartCallAction.h>
#import <CallKit/CXTransaction.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CallKit: %s is not implemented\n", name);
    abort();
}


@implementation CXProviderConfiguration
- (NSString *)localizedName { Stop(__func__); }
- (NSString *)ringtoneSound { Stop(__func__); }
- (void)setRingtoneSound:(NSString *)value { Stop(__func__); }
- (NSData *)iconTemplateImageData { Stop(__func__); }
- (void)setIconTemplateImageData:(NSData *)value { Stop(__func__); }
- (NSUInteger)maximumCallGroups { Stop(__func__); }
- (void)setMaximumCallGroups:(NSUInteger)value { Stop(__func__); }
- (NSUInteger)maximumCallsPerCallGroup { Stop(__func__); }
- (void)setMaximumCallsPerCallGroup:(NSUInteger)value { Stop(__func__); }
- (BOOL)includesCallsInRecents { Stop(__func__); }
- (void)setIncludesCallsInRecents:(BOOL)value { Stop(__func__); }
- (BOOL)supportsVideo { Stop(__func__); }
- (void)setSupportsVideo:(BOOL)value { Stop(__func__); }
- (BOOL)supportsAudioTranslation { Stop(__func__); }
- (void)setSupportsAudioTranslation:(BOOL)value { Stop(__func__); }
- (NSSet<NSNumber *> *)supportedHandleTypes { Stop(__func__); }
- (void)setSupportedHandleTypes:(NSSet<NSNumber *> *)value { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end
