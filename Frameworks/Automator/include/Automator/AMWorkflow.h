#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Automator/AMAttributesForAnalyzer.h>

@class AMAction;
@class AMWorkflowController;

#ifdef __cplusplus
extern "C" {
#endif

API_UNAVAILABLE(ios)
@interface AMWorkflow : NSObject <NSCopying> {
@private
    NSString *_uuid;
    NSURL *_fileURL;
    NSMutableArray<__kindof AMAction *> *_actions;
    id _connectors;
    AMWorkflowController *_controller;
    id _options;
    id _input;
    id _scriptingRunData;
    id _owningApplication;
    NSDictionary *_savedPropertyList;
    NSArray *_loadingErrors;
    BOOL _isBeingEdited;
    BOOL _hasUnsavedChanges;
    BOOL _isLoading;
    BOOL _workflowIsShared;
    NSUInteger _updateCount;
    id _inputType;
    id _outputType;
    id _future;
    id _future2;
    id _future3;
    id _future4;
}
+ (nullable id)runWorkflowAtURL:(nonnull NSURL *)fileURL withInput:(nullable id)input error:(NSError * _Nullable * _Nullable)error API_UNAVAILABLE(ios);
- (nonnull instancetype)init __attribute__((objc_designated_initializer)) API_UNAVAILABLE(ios);
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError API_UNAVAILABLE(ios);
- (BOOL)writeToURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError API_UNAVAILABLE(ios);
- (BOOL)setValue:(nullable id)value forVariableWithName:(nonnull NSString *)variableName API_UNAVAILABLE(ios);
- (nullable id)valueForVariableWithName:(nonnull NSString *)variableName API_UNAVAILABLE(ios);
- (void)addAction:(nonnull AMAction *)action API_UNAVAILABLE(ios);
- (void)removeAction:(nonnull AMAction *)action API_UNAVAILABLE(ios);
- (void)insertAction:(nonnull AMAction *)action atIndex:(NSUInteger)index API_UNAVAILABLE(ios);
- (void)moveActionAtIndex:(NSUInteger)startIndex toIndex:(NSUInteger)endIndex API_UNAVAILABLE(ios);
@property (readonly, copy, nullable) NSURL *fileURL;
@property (readonly, nonatomic, strong) NSArray<__kindof AMAction *> * _Nonnull actions;
@property (nonatomic, strong, nullable) id input;
@property (readonly, nonatomic, strong, nullable) id output API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
