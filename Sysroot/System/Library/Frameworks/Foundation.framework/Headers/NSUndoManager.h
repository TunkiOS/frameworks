/* Changes that can be taken back, and made again. See NSUndoManager in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_UNDOMANAGER_H
#define _SYSROOT_NS_UNDOMANAGER_H

#include <Foundation/NSNotification.h>
#include <Foundation/NSObject.h>
#include <Foundation/NSRunLoop.h>

@class NSArray<ObjectType>, NSString;

NS_ASSUME_NONNULL_BEGIN

/* What more can be said of a change. */
typedef NSString *NSUndoManagerUserInfoKey NS_TYPED_EXTENSIBLE_ENUM NS_SWIFT_NAME(UndoManager.UserInfoKey);

/* The place among a run loop's observers where a group ends by itself. */
static const NSUInteger NSUndoCloseGroupingRunLoopOrdering = 350000;

FOUNDATION_EXPORT NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UndoManager)
@interface NSUndoManager : NSObject

/* Recording how to undo a change: call the method on what this returns
 * instead of on the target, or give a selector or a block. */
- (id)prepareWithInvocationTarget:(id)target;
- (void)registerUndoWithTarget:(id)target selector:(SEL)selector object:(nullable id)object;
- (void)registerUndoWithTarget:(id)target handler:(void (NS_SWIFT_UI_ACTOR ^)(id target))handler
    NS_SWIFT_NAME(__registerUndoWithTarget(_:handler:));
- (void)removeAllActions;
- (void)removeAllActionsWithTarget:(id)target;
- (void)disableUndoRegistration;
- (void)enableUndoRegistration;
@property (readonly, getter=isUndoRegistrationEnabled) BOOL undoRegistrationEnabled;

/* Changes undone as one. */
- (void)beginUndoGrouping;
- (void)endUndoGrouping;
@property (readonly) NSInteger groupingLevel;
@property BOOL groupsByEvent;
@property (copy) NSArray<NSRunLoopMode> *runLoopModes;
/* Groups kept; 0 for all. */
@property NSUInteger levelsOfUndo;

- (void)undo;
/* The last group alone, inside one that is not ended. */
- (void)undoNestedGroup;
- (void)redo;
@property (readonly) BOOL canUndo;
@property (readonly) BOOL canRedo;
@property (readonly) NSUInteger undoCount;
@property (readonly) NSUInteger redoCount;
@property (readonly, getter=isUndoing) BOOL undoing;
@property (readonly, getter=isRedoing) BOOL redoing;

/* What the menu calls the change. */
- (void)setActionName:(NSString *)name __attribute__((__swift_attr__("@_disfavoredOverload")));
@property (readonly, copy) NSString *undoActionName;
@property (readonly, copy) NSString *redoActionName;
@property (readonly, copy) NSString *undoMenuItemTitle;
@property (readonly, copy) NSString *redoMenuItemTitle;
- (NSString *)undoMenuTitleForUndoActionName:(NSString *)name;
- (NSString *)redoMenuTitleForUndoActionName:(NSString *)name;

/* A change that is not worth asking to save. */
- (void)setActionIsDiscardable:(BOOL)discardable;
@property (readonly) BOOL undoActionIsDiscardable;
@property (readonly) BOOL redoActionIsDiscardable;

/* The app's own notes on a change. */
- (void)setActionUserInfoValue:(nullable id)value forKey:(NSUndoManagerUserInfoKey)key;
- (nullable id)undoActionUserInfoValueForKey:(NSUndoManagerUserInfoKey)key;
- (nullable id)redoActionUserInfoValueForKey:(NSUndoManagerUserInfoKey)key;

@end

/* In the last notification below: whether the group is discardable. */
FOUNDATION_EXPORT NSString *const NSUndoManagerGroupIsDiscardableKey;

/* What the manager does, told before or after. */
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerCheckpointNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerWillUndoChangeNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerDidUndoChangeNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerWillRedoChangeNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerDidRedoChangeNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerDidOpenUndoGroupNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerWillCloseUndoGroupNotification;
FOUNDATION_EXPORT const NSNotificationName NSUndoManagerDidCloseUndoGroupNotification;

NS_ASSUME_NONNULL_END

#endif
