/* Changes that can be taken back, and made again. See NSUndoManager in
 * Apple's Foundation documentation. */
#ifndef _SYSROOT_NS_UNDOMANAGER_H
#define _SYSROOT_NS_UNDOMANAGER_H

#include <Foundation/NSObject.h>

@class NSString;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NS_SWIFT_UI_ACTOR NS_SWIFT_NAME(UndoManager)
@interface NSUndoManager : NSObject

/* Recording how to undo a change: call the method on what this returns
 * instead of on the target, or give a selector or a block. */
- (id)prepareWithInvocationTarget:(id)target;
- (void)registerUndoWithTarget:(id)target selector:(SEL)selector object:(nullable id)object;
- (void)registerUndoWithTarget:(id)target handler:(void (NS_SWIFT_UI_ACTOR ^)(id target))handler NS_REFINED_FOR_SWIFT;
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
/* Groups kept; 0 for all. */
@property NSUInteger levelsOfUndo;

- (void)undo;
- (void)redo;
@property (readonly) BOOL canUndo;
@property (readonly) BOOL canRedo;
@property (readonly, getter=isUndoing) BOOL undoing;
@property (readonly, getter=isRedoing) BOOL redoing;

/* What the menu calls the change. */
- (void)setActionName:(NSString *)name;
@property (readonly, copy) NSString *undoActionName;
@property (readonly, copy) NSString *redoActionName;
@property (readonly, copy) NSString *undoMenuItemTitle;
@property (readonly, copy) NSString *redoMenuItemTitle;

@end

NS_ASSUME_NONNULL_END

#endif
