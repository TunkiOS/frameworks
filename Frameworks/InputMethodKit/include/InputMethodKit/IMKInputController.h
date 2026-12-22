#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <Carbon/Carbon.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const NSString *kIMKCommandMenuItemName;
extern const NSString *kIMKCommandClientName;

#ifdef __cplusplus
}
#endif

#import <InputMethodKit/IMKServer.h>

@interface NSObject(IMKServerInput)
- (BOOL)inputText:(NSString *)string key:(NSInteger)keyCode modifiers:(NSUInteger)flags client:(id)sender;
- (BOOL)inputText:(NSString *)string client:(id)sender;
- (BOOL)handleEvent:(NSEvent *)event client:(id)sender;
- (BOOL)didCommandBySelector:(SEL)aSelector client:(id)sender;
- (id)composedString:(id)sender;
- (NSAttributedString *)originalString:(id)sender;
- (void)commitComposition:(id)sender;
- (NSArray *)candidates:(id)sender;
@end

@protocol IMKStateSetting
- (void)activateServer:(id)sender;
- (void)deactivateServer:(id)sender;
- (id)valueForTag:(long)tag client:(id)sender;
- (void)setValue:(id)value forTag:(long)tag client:(id)sender;
- (NSDictionary *)modes:(id)sender;
- (NSUInteger)recognizedEvents:(id)sender;
- (void)showPreferences:(id)sender;
@end

@protocol IMKMouseHandling
- (BOOL)mouseDownOnCharacterIndex:(NSUInteger)index coordinate:(NSPoint)point withModifier:(NSUInteger)flags continueTracking:(BOOL *)keepTracking client:(id)sender;
- (BOOL)mouseUpOnCharacterIndex:(NSUInteger)index coordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender;
- (BOOL)mouseMovedOnCharacterIndex:(NSUInteger)index coordinate:(NSPoint)point withModifier:(NSUInteger)flags client:(id)sender;
@end

@class IMKInputControllerPrivate;

@interface IMKInputController : NSObject <IMKStateSetting, IMKMouseHandling> {
@private
    IMKInputControllerPrivate *_private;
}
- (id)initWithServer:(IMKServer *)server delegate:(id)delegate client:(id)inputClient;
- (void)updateComposition;
- (void)cancelComposition;
- (NSMutableDictionary *)compositionAttributesAtRange:(NSRange)range;
- (NSRange)selectionRange;
- (NSRange)replacementRange;
- (NSDictionary *)markForStyle:(NSInteger)style atRange:(NSRange)range;
- (void)doCommandBySelector:(SEL)aSelector commandDictionary:(NSDictionary *)infoDictionary;
- (void)hidePalettes;
- (NSMenu *)menu;
- (id)delegate;
- (void)setDelegate:(id)newDelegate;
- (IMKServer *)server;
- (id<IMKTextInput,NSObject>)client;
- (void)inputControllerWillClose API_AVAILABLE(macos(10.7));
- (void)annotationSelected:(NSAttributedString *)annotationString forCandidate:(NSAttributedString *)candidateString;
- (void)candidateSelectionChanged:(NSAttributedString *)candidateString;
- (void)candidateSelected:(NSAttributedString *)candidateString;
@end
