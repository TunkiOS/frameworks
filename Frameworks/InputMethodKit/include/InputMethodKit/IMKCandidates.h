#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <InputMethodKit/InputMethodKit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIMKSingleColumnScrollingCandidatePanel = 1,
    kIMKScrollingGridCandidatePanel = 2,
    kIMKSingleRowSteppingCandidatePanel = 3
};
typedef NSUInteger IMKCandidatePanelType;

enum {
    kIMKMain = 0,
    kIMKAnnotation = 1,
    kIMKSubList = 2
};
typedef NSUInteger IMKStyleType;

enum {
    kIMKLocateCandidatesAboveHint = 1,
    kIMKLocateCandidatesBelowHint = 2,
    kIMKLocateCandidatesLeftHint = 3,
    kIMKLocateCandidatesRightHint = 4
};
typedef NSUInteger IMKCandidatesLocationHint;
extern const NSString *IMKCandidatesOpacityAttributeName;
extern const NSString *IMKCandidatesSendServerKeyEventFirst;
@class IMKCandidatesPrivate;
@class IMKServer;

@interface IMKCandidates : NSResponder {
@protected
    IMKCandidatesPrivate *_private;
}
- (id)initWithServer:(IMKServer *)server panelType:(IMKCandidatePanelType)panelType;
- (id)initWithServer:(IMKServer *)server panelType:(IMKCandidatePanelType)panelType styleType:(IMKStyleType)style;
- (IMKCandidatePanelType)panelType;
- (void)setPanelType:(IMKCandidatePanelType)panelType;
- (void)show:(IMKCandidatesLocationHint)locationHint;
- (void)hide;
- (BOOL)isVisible;
- (void)updateCandidates;
- (void)showAnnotation:(NSAttributedString *)annotationString;
- (void)showSublist:(NSArray *)candidates subListDelegate:(id)delegate;
- (NSRect)candidateFrame;
- (void)setSelectionKeys:(NSArray *)keyCodes;
- (NSArray *)selectionKeys;
- (void)setSelectionKeysKeylayout:(TISInputSourceRef)layout;
- (TISInputSourceRef)selectionKeysKeylayout;
- (void)setAttributes:(NSDictionary *)attributes;
- (NSDictionary *)attributes;
- (void)setDismissesAutomatically:(BOOL)flag;
- (BOOL)dismissesAutomatically;
- (NSInteger)selectedCandidate API_AVAILABLE(macos(10.7));
- (void)setCandidateFrameTopLeft:(NSPoint)point API_AVAILABLE(macos(10.7));
- (void)showChild API_AVAILABLE(macos(10.7));
- (void)hideChild API_AVAILABLE(macos(10.7));
- (void)attachChild:(IMKCandidates *)child toCandidate:(NSInteger)candidateIdentifier type:(IMKStyleType)theType API_AVAILABLE(macos(10.7));
- (void)detachChild:(NSInteger)candidateIdentifier API_AVAILABLE(macos(10.7));
- (void)setCandidateData:(NSArray *)candidatesArray API_AVAILABLE(macos(10.7));
- (BOOL)selectCandidateWithIdentifier:(NSInteger)candidateIdentifier API_AVAILABLE(macos(10.7));
- (void)selectCandidate:(NSInteger)candidateIdentifier;
- (void)showCandidates API_AVAILABLE(macos(10.7));
- (NSInteger)candidateStringIdentifier:(id)candidateString API_AVAILABLE(macos(10.7));
- (NSAttributedString *)selectedCandidateString API_AVAILABLE(macos(10.7));
- (NSInteger)candidateIdentifierAtLineNumber:(NSInteger)lineNumber API_AVAILABLE(macos(10.7));
- (NSInteger)lineNumberForCandidateWithIdentifier:(NSInteger)candidateIdentifier API_AVAILABLE(macos(10.7));
- (void)clearSelection API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif
