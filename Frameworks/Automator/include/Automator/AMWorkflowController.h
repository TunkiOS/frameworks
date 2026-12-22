#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <AppKit/NSController.h>
#import <Automator/AMAttributesForAnalyzer.h>

@class AMAction;
@class AMWorkflow;
@class AMWorkflowView;
@protocol AMWorkflowControllerDelegate;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface AMWorkflowController : NSController {
@protected
    AMWorkflowView *workflowView;
@private
    AMWorkflow *_workflow;
    id _runner;
    id _runnerInterface;
    id _eventMonitor;
    id<AMWorkflowControllerDelegate> _delegate;
    struct __AMWorkflowControllerFlags {
    NSUInteger shouldRunLocally : 1;
    NSUInteger isRunningLocally : 1;
    NSUInteger shouldDisplayProgressInMenuBar : 1;
    NSUInteger reserved : 29;
} _flags;
    struct __AMWorkflowControllerDelegateRespondTo {
    NSUInteger workflowControllerDidAddWorkflow : 1;
    NSUInteger workflowControllerDidRemoveWorkflow : 1;
    NSUInteger workflowControllerWillRun : 1;
    NSUInteger workflowControllerWillStep : 1;
    NSUInteger workflowControllerWillStop : 1;
    NSUInteger workflowControllerWillPause : 1;
    NSUInteger workflowControllerDidRun : 1;
    NSUInteger workflowControllerDidStep : 1;
    NSUInteger workflowControllerDidStop : 1;
    NSUInteger workflowControllerDidPause : 1;
    NSUInteger workflowControllerWillRunAction : 1;
    NSUInteger workflowControllerDidRunAction : 1;
    NSUInteger workflowControllerDidError : 1;
    NSUInteger workflowControllerDidLogMessageOfTypeFromAction : 1;
    NSUInteger workflowControllerWillRunConversion : 1;
    NSUInteger workflowControllerDidRunConversion : 1;
    NSUInteger workflowControllerDidResumeWithAction : 1;
    NSUInteger reserved : 19;
} _delegateRespondTo;
    id _future;
    id _future2;
    id _future3;
    id _future4;
}
@property (nonatomic, strong, nullable) AMWorkflow *workflow;
@property (nonatomic, strong, nullable) AMWorkflowView *workflowView;
@property (nonatomic, weak, nullable) id<AMWorkflowControllerDelegate> delegate;
@property (readonly, nonatomic) BOOL canRun;
@property (readonly, getter=isRunning, nonatomic) BOOL running;
@property (readonly, getter=isPaused, nonatomic) BOOL paused;
- (void)run:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)stop:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)pause:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)step:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
- (void)reset:(nonnull id)sender __attribute__((ibaction)) API_UNAVAILABLE(ios);
@end

API_UNAVAILABLE(ios)
@protocol AMWorkflowControllerDelegate <NSObject>
@optional
- (void)workflowControllerWillRun:(nonnull AMWorkflowController *)controller API_UNAVAILABLE(ios);
- (void)workflowControllerWillStop:(nonnull AMWorkflowController *)controller API_UNAVAILABLE(ios);
- (void)workflowControllerDidRun:(nonnull AMWorkflowController *)controller API_UNAVAILABLE(ios);
- (void)workflowControllerDidStop:(nonnull AMWorkflowController *)controller API_UNAVAILABLE(ios);
- (void)workflowController:(nonnull AMWorkflowController *)controller willRunAction:(nonnull AMAction *)action API_UNAVAILABLE(ios);
- (void)workflowController:(nonnull AMWorkflowController *)controller didRunAction:(nonnull AMAction *)action API_UNAVAILABLE(ios);
- (void)workflowController:(nonnull AMWorkflowController *)controller didError:(nonnull NSError *)error API_UNAVAILABLE(ios);
@end

@interface NSObject(AMWorkflowControllerDelegate)
- (void)workflowControllerWillRun:(nonnull AMWorkflowController *)controller API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
- (void)workflowControllerWillStop:(nonnull AMWorkflowController *)controller API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
- (void)workflowControllerDidRun:(nonnull AMWorkflowController *)controller API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
- (void)workflowControllerDidStop:(nonnull AMWorkflowController *)controller API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
- (void)workflowController:(nonnull AMWorkflowController *)controller willRunAction:(nonnull AMAction *)action API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
- (void)workflowController:(nonnull AMWorkflowController *)controller didRunAction:(nonnull AMAction *)action API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
- (void)workflowController:(nonnull AMWorkflowController *)controller didError:(nonnull NSError *)error API_DEPRECATED("No longer supported.", macos(10.4, 10.13)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
