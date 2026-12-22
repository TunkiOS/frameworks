// Placeholder bodies for what CoreAudioKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <CoreAudioKit/CoreAudioKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AVFoundation\"");
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"AudioToolbox\"");
__asm__(".linker_option \"-framework\", \"AudioUnit\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "CoreAudioKit: %s is not implemented\n", name);
    abort();
}


@implementation AUAudioUnitViewConfiguration
- (nonnull instancetype)initWithWidth:(CGFloat)width height:(CGFloat)height hostHasController:(BOOL)hostHasController { Stop(__func__); }
- (CGFloat)width { Stop(__func__); }
- (CGFloat)height { Stop(__func__); }
- (BOOL)hostHasController { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation AUGenericView
- (AudioUnit)audioUnit { Stop(__func__); }
- (BOOL)showsExpertParameters { Stop(__func__); }
- (void)setShowsExpertParameters:(BOOL)value { Stop(__func__); }
- (nonnull AUGenericView *)initWithAudioUnit:(nonnull AudioUnit)au { Stop(__func__); }
- (nonnull AUGenericView *)initWithAudioUnit:(nonnull AudioUnit)inAudioUnit displayFlags:(AUGenericViewDisplayFlags)inFlags { Stop(__func__); }
- (NSDictionary<NSString *,id> *)customViewPersistentData { Stop(__func__); }
- (void)setCustomViewPersistentData:(NSDictionary<NSString *,id> *)value { Stop(__func__); }
@end

@implementation AUGenericViewController
- (AUAudioUnit *)auAudioUnit { Stop(__func__); }
- (void)setAuAudioUnit:(AUAudioUnit *)value { Stop(__func__); }
@end

@implementation AUPannerView
- (AudioUnit)audioUnit { Stop(__func__); }
+ (nonnull AUPannerView *)AUPannerViewWithAudioUnit:(nonnull AudioUnit)au { Stop(__func__); }
@end

@implementation AUViewController
- (void)beginRequestWithExtensionContext:(nonnull NSExtensionContext *)context { Stop(__func__); }
@end

@implementation CABTLEMIDIWindowController
@end

@implementation CAInterDeviceAudioViewController
@end

@implementation CANetworkBrowserWindowController
+ (BOOL)isAVBSupported { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
@end

@implementation AUAudioUnit (CoreAudioKitPlaceholders)
- (void)requestViewControllerWithCompletionHandler:(nonnull void (^)(AUViewControllerBase * _Nullable))completionHandler { Stop(__func__); }
- (nonnull NSIndexSet *)supportedViewConfigurations:(nonnull NSArray<AUAudioUnitViewConfiguration *> *)availableViewConfigurations { Stop(__func__); }
- (void)selectViewConfiguration:(nonnull AUAudioUnitViewConfiguration *)viewConfiguration { Stop(__func__); }
@end
