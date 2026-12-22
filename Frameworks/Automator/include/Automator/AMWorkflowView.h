#pragma once
#include <os/availability.h>
#import <AppKit/AppKit.h>
#import <Automator/AMAttributesForAnalyzer.h>

@class AMWorkflow;
@class AMWorkflowController;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface AMWorkflowView : NSView {
@private
    AMWorkflowController *_workflowController;
    NSMutableArray *_actionViewControllers;
    NSArray *_draggedActionViews;
    NSString *_messageString;
    id _unused;
    id _variablesEditorController;
    id _showWhenRunController;
    struct __AMWorkflowViewFlags {
    NSUInteger ignoreSubviewFrameChanges : 1;
    NSUInteger editingEnabled : 1;
    NSUInteger reserved : 30;
} _flags;
    NSUInteger _draggingIndex;
    NSRect _selectionRect;
    id _future[4];
}
@property (getter=isEditable, atomic) BOOL editable;
@property (nonatomic, weak, nullable) AMWorkflowController *workflowController;
@end

#ifdef __cplusplus
}
#endif
