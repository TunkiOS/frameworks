#pragma once
#include <os/availability.h>
#import <DiscRecording/DiscRecording.h>
#import <DiscRecordingUI/DRSetupPanel.h>
#import <Availability.h>

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface DREraseSetupPanel : DRSetupPanel {
@private
    NSMatrix *_eraseTypes;
    void *_reservedEraseSetupPanel[2];
    void *_esp_privateStorage;
}
+ (DREraseSetupPanel *)setupPanel API_UNAVAILABLE(ios);
- (DRErase *)eraseObject API_UNAVAILABLE(ios);
- (void)eraseType:(id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
