#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Carbon/Carbon.h>

@class IMKInputController;
@protocol IMKServerProxy;

#ifdef __cplusplus
extern "C" {
#endif

extern const NSString *IMKModeDictionary;
extern const NSString *IMKControllerClass;
extern const NSString *IMKDelegateClass;
@class IMKServerPrivate;

@interface IMKServer : NSObject <IMKServerProxy> {
@private
    IMKServerPrivate *_private;
}
- (id)initWithName:(NSString *)name bundleIdentifier:(NSString *)bundleIdentifier;
- (id)initWithName:(NSString *)name controllerClass:(Class)controllerClassID delegateClass:(Class)delegateClassID;
- (NSBundle *)bundle;
- (BOOL)paletteWillTerminate API_AVAILABLE(macos(10.7));
- (BOOL)lastKeyEventWasDeadKey API_AVAILABLE(macos(10.7));
@end

#ifdef __cplusplus
}
#endif
