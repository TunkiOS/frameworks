#pragma once
#include <os/availability.h>
#import <CallKit/CXBase.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a program's calls can do and look like.
__attribute__((visibility("default"))) API_AVAILABLE(ios(10.0), macCatalyst(13.0), macos(11.0), watchos(9.0)) API_UNAVAILABLE(tvos)
@interface CXProviderConfiguration : NSObject <NSCopying>
/// The name to show for the program.
@property (readonly, copy, nonatomic, nullable) NSString *localizedName API_DEPRECATED("No longer supported.", ios(10.0, 14.0), macCatalyst(13.0, 14.0), macos(11.0, 11.0)) API_UNAVAILABLE(tvos, watchos);
/// The file of the bundle to ring with.
@property (nonatomic, strong, nullable) NSString *ringtoneSound;
/// The PNG image of the button that opens the program.
@property (copy, nonatomic, nullable) NSData *iconTemplateImageData;
/// How many calls or groups there can be at once. It is 2 at first.
@property (nonatomic) NSUInteger maximumCallGroups;
/// How many calls can be in a group. It is 5 at first.
@property (nonatomic) NSUInteger maximumCallsPerCallGroup;
/// Whether calls are listed among the recent ones. They are at first.
@property (nonatomic) BOOL includesCallsInRecents API_AVAILABLE(ios(11.0), macCatalyst(13.0), macos(11.0), watchos(9.0));
/// Whether calls can have video.
@property (nonatomic) BOOL supportsVideo;
/// Whether calls can be translated.
@property (nonatomic) BOOL supportsAudioTranslation API_AVAILABLE(ios(26.0));
/// The kinds of addresses that can be called.
@property (copy, nonatomic) NSSet<NSNumber *> * _Nonnull supportedHandleTypes;
/// Makes a configuration that uses the name of the program.
- (nonnull instancetype)init __attribute__((objc_designated_initializer)) API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0), watchos(9.0)) API_UNAVAILABLE(tvos);
/// Makes a configuration with a name. `init` has taken its place.
- (nonnull instancetype)initWithLocalizedName:(nonnull NSString *)localizedName API_DEPRECATED("No longer supported.", ios(10.0, 14.0), macCatalyst(13.0, 14.0), macos(11.0, 11.0)) API_UNAVAILABLE(tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
