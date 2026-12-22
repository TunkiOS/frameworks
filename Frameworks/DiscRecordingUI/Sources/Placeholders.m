// Placeholder bodies for what DiscRecordingUI declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <DiscRecordingUI/DiscRecordingUI.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"DiscRecording\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "DiscRecordingUI: %s is not implemented\n", name);
    abort();
}

void DRBurnSessionBeginProgressDialog(DRBurnSessionRef burnSession, CFTypeRef layout, DRBurnSessionProgressDialogOptions *options, DRBurnSessionProgressCallbacks *progressCallbacks) { Stop(__func__); }
DRBurnSessionRef DRBurnSessionCreate(void) { Stop(__func__); }
DRBurnRef DRBurnSessionGetBurn(DRBurnSessionRef burnSession) { Stop(__func__); }
CFTypeID DRBurnSessionGetTypeID(void) { Stop(__func__); }
void DRBurnSessionSetBurn(DRBurnSessionRef burnSession, DRBurnRef burn) { Stop(__func__); }
SInt8 DRBurnSessionSetupDialog(DRBurnSessionRef burnSession, DRBurnSessionSetupDialogOptions *options, DRBurnSessionSetupCallbacks *setupCallbacks) { Stop(__func__); }
void DREraseSessionBeginProgressDialog(DREraseSessionRef eraseSession, DREraseSessionProgressDialogOptions *options, DREraseSessionProgressCallbacks *progressCallbacks) { Stop(__func__); }
DREraseSessionRef DREraseSessionCreate(void) { Stop(__func__); }
DREraseRef DREraseSessionGetErase(DREraseSessionRef eraseSession) { Stop(__func__); }
CFTypeID DREraseSessionGetTypeID(void) { Stop(__func__); }
void DREraseSessionSetErase(DREraseSessionRef eraseSession, DREraseRef erase) { Stop(__func__); }
SInt8 DREraseSessionSetupDialog(DREraseSessionRef eraseSession, DREraseSessionSetupDialogOptions *options, DREraseSessionSetupCallbacks *setupCallbacks) { Stop(__func__); }

@implementation DRBurnProgressPanel
+ (DRBurnProgressPanel *)progressPanel { Stop(__func__); }
- (void)beginProgressSheetForBurn:(DRBurn *)burn layout:(id)layout modalForWindow:(NSWindow *)docWindow { Stop(__func__); }
- (void)beginProgressPanelForBurn:(DRBurn *)burn layout:(id)layout { Stop(__func__); }
- (void)setDescription:(NSString *)description { Stop(__func__); }
- (NSString *)description { Stop(__func__); }
- (void)setVerboseProgressStatus:(BOOL)verbose { Stop(__func__); }
- (BOOL)verboseProgressStatus { Stop(__func__); }
- (void)stopBurn:(id)sender { Stop(__func__); }
@end

@implementation DRBurnSetupPanel
+ (DRBurnSetupPanel *)setupPanel { Stop(__func__); }
- (void)setDefaultButtonTitle:(NSString *)title { Stop(__func__); }
- (void)setCanSelectTestBurn:(BOOL)flag { Stop(__func__); }
- (void)setCanSelectAppendableMedia:(BOOL)flag { Stop(__func__); }
- (DRBurn *)burnObject { Stop(__func__); }
- (void)expand:(id)sender { Stop(__func__); }
- (void)burnSpeed:(id)sender { Stop(__func__); }
- (void)appendable:(id)sender { Stop(__func__); }
- (void)completionAction:(id)sender { Stop(__func__); }
- (void)testBurn:(id)sender { Stop(__func__); }
- (void)verifyBurn:(id)sender { Stop(__func__); }
@end

@implementation DREraseProgressPanel
+ (DREraseProgressPanel *)progressPanel { Stop(__func__); }
- (void)beginProgressSheetForErase:(DRErase *)erase modalForWindow:(NSWindow *)docWindow { Stop(__func__); }
- (void)beginProgressPanelForErase:(DRErase *)erase { Stop(__func__); }
- (void)setDescription:(NSString *)description { Stop(__func__); }
- (NSString *)description { Stop(__func__); }
@end

@implementation DREraseSetupPanel
+ (DREraseSetupPanel *)setupPanel { Stop(__func__); }
- (DRErase *)eraseObject { Stop(__func__); }
- (void)eraseType:(id)sender { Stop(__func__); }
@end

@implementation DRSetupPanel
- (id)initWithNibName:(NSString *)nibName { Stop(__func__); }
- (NSInteger)runSetupPanel { Stop(__func__); }
- (void)beginSetupSheetForWindow:(NSWindow *)owner modalDelegate:(id)modalDelegate didEndSelector:(SEL)didEndSelector contextInfo:(void *)contextInfo { Stop(__func__); }
- (void)ok:(id)sender { Stop(__func__); }
- (void)cancel:(id)sender { Stop(__func__); }
- (void)eject:(id)sender { Stop(__func__); }
- (void)open:(id)sender { Stop(__func__); }
- (void)close:(id)sender { Stop(__func__); }
- (void)deviceSelectionChanged:(DRDevice *)device { Stop(__func__); }
- (BOOL)mediaStateChanged:(NSDictionary *)status { Stop(__func__); }
- (void)setupForDisplay { Stop(__func__); }
@end
