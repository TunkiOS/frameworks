#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Security/SecKeychain.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFKeychainSavePanel : NSSavePanel {
@private
    id _reserved_SFKeychainSavePanel;
}
+ (SFKeychainSavePanel *)sharedKeychainSavePanel API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSInteger)runModalForDirectory:(NSString *)path file:(NSString *)name API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)setPassword:(NSString *)password API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (SecKeychainRef)keychain API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (NSError *)error API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
- (void)beginSheetForDirectory:(NSString *)path file:(NSString *)name modalForWindow:(NSWindow *)docWindow modalDelegate:(id)delegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo API_UNAVAILABLE(ios, tvos, watchos, macCatalyst);
@end

#ifdef __cplusplus
}
#endif
