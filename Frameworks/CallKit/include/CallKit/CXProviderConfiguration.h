#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(11.0), watchos(9.0)) API_UNAVAILABLE(tvos)
@interface CXProviderConfiguration : NSObject <NSCopying>
@property (readonly, copy, nonatomic, nullable) NSString *localizedName API_DEPRECATED("No longer supported.", ios(10.0, 14.0), macCatalyst(13.0, 14.0), macos(11.0, 11.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, strong, nullable) NSString *ringtoneSound;
@property (copy, nonatomic, nullable) NSData *iconTemplateImageData;
@property (nonatomic) NSUInteger maximumCallGroups;
@property (nonatomic) NSUInteger maximumCallsPerCallGroup;
@property (nonatomic) BOOL includesCallsInRecents API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(11.0), watchos(9.0));
@property (nonatomic) BOOL supportsVideo;
@property (nonatomic) BOOL supportsAudioTranslation API_AVAILABLE(ios(26.0));
@property (copy, nonatomic) NSSet<NSNumber *> * _Nonnull supportedHandleTypes;
- (nonnull instancetype)init __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), watchos(9.0)) API_UNAVAILABLE(tvos);
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName API_DEPRECATED("No longer supported.", ios(10.0, 14.0), macCatalyst(13.0, 14.0), macos(11.0, 11.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
