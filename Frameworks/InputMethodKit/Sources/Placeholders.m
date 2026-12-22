// Placeholder bodies for what InputMethodKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <InputMethodKit/InputMethodKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"AppKit\"");
__asm__(".linker_option \"-framework\", \"Carbon\"");
__asm__(".linker_option \"-framework\", \"Cocoa\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "InputMethodKit: %s is not implemented\n", name);
    abort();
}


// The headers only name this protocol.
@protocol IMKServerProxy
@end

@implementation IMKCandidates
- (id)initWithServer:(IMKServer *)server panelType:(IMKCandidatePanelType)panelType { Stop(__func__); }
- (id)initWithServer:(IMKServer *)server panelType:(IMKCandidatePanelType)panelType styleType:(IMKStyleType)style { Stop(__func__); }
- (IMKCandidatePanelType)panelType { Stop(__func__); }
- (void)setPanelType:(IMKCandidatePanelType)panelType { Stop(__func__); }
- (void)show:(IMKCandidatesLocationHint)locationHint { Stop(__func__); }
- (void)hide { Stop(__func__); }
- (BOOL)isVisible { Stop(__func__); }
- (void)updateCandidates { Stop(__func__); }
- (void)showAnnotation:(NSAttributedString *)annotationString { Stop(__func__); }
- (void)showSublist:(NSArray *)candidates subListDelegate:(id)delegate { Stop(__func__); }
- (NSRect)candidateFrame { Stop(__func__); }
- (void)setSelectionKeys:(NSArray *)keyCodes { Stop(__func__); }
- (NSArray *)selectionKeys { Stop(__func__); }
- (void)setSelectionKeysKeylayout:(TISInputSourceRef)layout { Stop(__func__); }
- (TISInputSourceRef)selectionKeysKeylayout { Stop(__func__); }
- (void)setAttributes:(NSDictionary *)attributes { Stop(__func__); }
- (NSDictionary *)attributes { Stop(__func__); }
- (void)setDismissesAutomatically:(BOOL)flag { Stop(__func__); }
- (BOOL)dismissesAutomatically { Stop(__func__); }
- (NSInteger)selectedCandidate { Stop(__func__); }
- (void)setCandidateFrameTopLeft:(NSPoint)point { Stop(__func__); }
- (void)showChild { Stop(__func__); }
- (void)hideChild { Stop(__func__); }
- (void)attachChild:(IMKCandidates *)child toCandidate:(NSInteger)candidateIdentifier type:(IMKStyleType)theType { Stop(__func__); }
- (void)detachChild:(NSInteger)candidateIdentifier { Stop(__func__); }
- (void)setCandidateData:(NSArray *)candidatesArray { Stop(__func__); }
- (BOOL)selectCandidateWithIdentifier:(NSInteger)candidateIdentifier { Stop(__func__); }
- (void)selectCandidate:(NSInteger)candidateIdentifier { Stop(__func__); }
- (void)showCandidates { Stop(__func__); }
- (NSInteger)candidateStringIdentifier:(id)candidateString { Stop(__func__); }
- (NSAttributedString *)selectedCandidateString { Stop(__func__); }
- (NSInteger)candidateIdentifierAtLineNumber:(NSInteger)lineNumber { Stop(__func__); }
- (NSInteger)lineNumberForCandidateWithIdentifier:(NSInteger)candidateIdentifier { Stop(__func__); }
- (void)clearSelection { Stop(__func__); }
@end

@implementation IMKInputController
- (id)initWithServer:(IMKServer *)server delegate:(id)delegate client:(id)inputClient { Stop(__func__); }
- (void)updateComposition { Stop(__func__); }
- (void)cancelComposition { Stop(__func__); }
- (NSMutableDictionary *)compositionAttributesAtRange:(NSRange)range { Stop(__func__); }
- (NSRange)selectionRange { Stop(__func__); }
- (NSRange)replacementRange { Stop(__func__); }
- (NSDictionary *)markForStyle:(NSInteger)style atRange:(NSRange)range { Stop(__func__); }
- (void)doCommandBySelector:(SEL)aSelector commandDictionary:(NSDictionary *)infoDictionary { Stop(__func__); }
- (void)hidePalettes { Stop(__func__); }
- (NSMenu *)menu { Stop(__func__); }
- (id)delegate { Stop(__func__); }
- (void)setDelegate:(id)newDelegate { Stop(__func__); }
- (IMKServer *)server { Stop(__func__); }
- (id<IMKTextInput,NSObject>)client { Stop(__func__); }
- (void)inputControllerWillClose { Stop(__func__); }
- (void)annotationSelected:(NSAttributedString *)annotationString forCandidate:(NSAttributedString *)candidateString { Stop(__func__); }
- (void)candidateSelectionChanged:(NSAttributedString *)candidateString { Stop(__func__); }
- (void)candidateSelected:(NSAttributedString *)candidateString { Stop(__func__); }
- (void)activateServer:(id)sender { Stop(__func__); }
- (void)deactivateServer:(id)sender { Stop(__func__); }
- (id)valueForTag:(long)tag client:(id)sender { Stop(__func__); }
- (void)setValue:(id)value forTag:(long)tag client:(id)sender { Stop(__func__); }
- (NSDictionary *)modes:(id)sender { Stop(__func__); }
- (NSUInteger)recognizedEvents:(id)sender { Stop(__func__); }
- (void)showPreferences:(id)sender { Stop(__func__); }
- (BOOL)mouseDownOnCharacterIndex:(NSUInteger)index coordinate:(NSPoint)point withModifier:(NSUInteger)flags continueTracking:(BOOL *)keepTracking client:(id)sender { Stop(__func__); }
- (BOOL)mouseUpOnCharacterIndex:(NSUInteger)index coordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { Stop(__func__); }
- (BOOL)mouseMovedOnCharacterIndex:(NSUInteger)index coordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender { Stop(__func__); }
@end

@implementation IMKServer
- (id)initWithName:(NSString *)name bundleIdentifier:(NSString *)bundleIdentifier { Stop(__func__); }
- (id)initWithName:(NSString *)name controllerClass:(Class)controllerClassID delegateClass:(Class)delegateClassID { Stop(__func__); }
- (NSBundle *)bundle { Stop(__func__); }
- (BOOL)paletteWillTerminate { Stop(__func__); }
- (BOOL)lastKeyEventWasDeadKey { Stop(__func__); }
@end
