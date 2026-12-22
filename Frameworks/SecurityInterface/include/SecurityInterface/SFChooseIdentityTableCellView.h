#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13)) API_UNAVAILABLE(ios, tvos, watchos, macCatalyst)
@interface SFChooseIdentityTableCellView : NSTableCellView {
@private
    NSTextField *issuerTextField;
}
@property (assign) NSTextField *issuerTextField API_UNAVAILABLE(ios, macCatalyst, tvos, watchos);
@end

#ifdef __cplusplus
}
#endif
