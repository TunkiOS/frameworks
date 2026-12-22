#pragma once
#include <os/availability.h>
#import <FileProviderUI/FPUIBase.h>
#import <AppKit/AppKit.h>
#import <FileProvider/FileProvider.h>
#import <FileProviderUI/FPUIActionExtensionContext.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(11.0), macos(10.15)) API_UNAVAILABLE(macCatalyst)
@interface FPUIActionExtensionViewController : NSViewController
@property (readonly, nonatomic, strong) FPUIActionExtensionContext * _Nonnull extensionContext;
- (void)prepareForError:(nonnull NSError *)error __attribute__((swift_name("prepare(forError:)")));
- (void)prepareForActionWithIdentifier:(nonnull NSString *)actionIdentifier itemIdentifiers:(nonnull NSArray<NSFileProviderItemIdentifier> *)itemIdentifiers __attribute__((swift_name("prepare(forAction:itemIdentifiers:)")));
@end

#ifdef __cplusplus
}
#endif
