#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <AppKit/AppKit.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) SCRecordingEditorMode : NSInteger;
typedef enum SCRecordingEditorMode SCRecordingEditorMode;

enum __attribute__((swift_name("SCRecordingEditor.Mode"))) API_AVAILABLE(tvos(27.0)) API_UNAVAILABLE(ios, visionos, macos, macCatalyst) SCRecordingEditorMode : NSInteger {
    SCRecordingEditorModePreview,
    SCRecordingEditorModeShare
};
@class SCRecordingEditor;

API_AVAILABLE(ios(27.0), macCatalyst(27.0), macos(27.0), tvos(27.0), visionos(27.0))
@protocol SCRecordingEditorDelegate <NSObject>
@optional
- (void)recordingEditorDidDismiss:(nonnull SCRecordingEditor *)editor;
- (void)recordingEditor:(nonnull SCRecordingEditor *)editor didFailWithError:(nonnull NSError *)error;
@end

API_AVAILABLE(ios(27.0), visionos(27.0), tvos(27.0), macCatalyst(27.0), macos(27.0))
@interface SCRecordingEditor : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)url __attribute__((objc_designated_initializer));
@property (nonatomic, weak, nullable) id<SCRecordingEditorDelegate> delegate;
- (void)presentFromWindow:(nonnull NSWindow *)window completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(27.0));
- (void)presentFromWindow:(nonnull NSWindow *)window mode:(SCRecordingEditorMode)mode completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
