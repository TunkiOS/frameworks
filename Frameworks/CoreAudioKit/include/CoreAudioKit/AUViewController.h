#pragma once
#include <os/availability.h>
#import <AudioUnit/AudioUnit.h>
#import <Foundation/NSExtensionRequestHandling.h>
#import <AppKit/AppKit.h>

typedef NSViewController AUViewControllerBase;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.11), ios(9.0)) API_UNAVAILABLE(watchos)
@interface AUViewController : NSViewController <NSExtensionRequestHandling>
@end

API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos)
@interface AUAudioUnitViewConfiguration : NSObject <NSSecureCoding>
- (nonnull instancetype)initWithWidth:(CGFloat)width height:(CGFloat)height hostHasController:(BOOL)hostHasController;
@property (readonly, atomic) CGFloat width;
@property (readonly, atomic) CGFloat height;
@property (readonly, atomic) BOOL hostHasController;
@end

API_AVAILABLE(ios(9.0), macos(10.12)) API_UNAVAILABLE(watchos)
@interface AUAudioUnit(AUAudioUnit_ViewController)
- (void)requestViewControllerWithCompletionHandler:(nonnull void (^)(AUViewControllerBase * _Nullable))completionHandler;
- (nonnull NSIndexSet *)supportedViewConfigurations:(nonnull NSArray<AUAudioUnitViewConfiguration *> *)availableViewConfigurations API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
- (void)selectViewConfiguration:(nonnull AUAudioUnitViewConfiguration *)viewConfiguration API_AVAILABLE(macos(10.13), ios(11.0)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
