#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Automator/AMAttributesForAnalyzer.h>

@class NSImage;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) API_UNAVAILABLE(ios) AMLogLevel : NSUInteger;
typedef enum AMLogLevel AMLogLevel API_UNAVAILABLE(ios);

enum API_UNAVAILABLE(ios) AMLogLevel : NSUInteger {
    AMLogLevelDebug API_UNAVAILABLE(ios) = 0,
    AMLogLevelInfo API_UNAVAILABLE(ios) = 1,
    AMLogLevelWarn API_UNAVAILABLE(ios) = 2,
    AMLogLevelError API_UNAVAILABLE(ios) = 3
};

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios)
@interface AMAction : NSObject {
@private
    NSMutableDictionary *_definition;
    NSDictionary *_argumentsWithOutlets;
    NSString *_currentInput;
    NSString *_error;
    NSString *_output;
    id _currentRunner;
    AMAction *_loopParent;
    NSString *_actionDescription;
    NSImage *_icon;
    NSUInteger _relevance;
    BOOL _showsRelevance;
    BOOL _stopped;
    id _future;
    id _future2;
    id _future3;
    id _future4;
}
- (nullable instancetype)initWithDefinition:(NSDictionary<NSString *,id> * _Nullable)dict fromArchive:(BOOL)archived API_UNAVAILABLE(ios);
- (nullable instancetype)initWithContentsOfURL:(nonnull NSURL *)fileURL error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic, strong) NSString *name API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
@property (readonly, nonatomic) BOOL ignoresInput API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
@property (nonatomic, strong, nullable) NSString *selectedInputType API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@property (nonatomic, strong, nullable) NSString *selectedOutputType API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
@property (atomic) CGFloat progressValue API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios);
- (nullable id)runWithInput:(nullable id)input fromAction:(nullable AMAction *)anAction error:(NSDictionary<NSString *,id> * _Nullable * _Nullable)errorInfo API_DEPRECATED("No longer supported.", macos(10.4, 10.4)) API_UNAVAILABLE(ios);
- (nullable id)runWithInput:(nullable id)input error:(NSError * _Nullable * _Nullable)error API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
- (void)runAsynchronouslyWithInput:(nullable id)input API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
- (void)willFinishRunning API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
- (void)didFinishRunningWithError:(nullable NSDictionary<NSString *,id> *)errorInfo API_DEPRECATED("No longer supported.", macos(10.5, 10.5)) API_UNAVAILABLE(ios);
- (void)finishRunningWithError:(nullable NSError *)error API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
@property (nonatomic, strong, nullable) id output API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
- (void)stop API_UNAVAILABLE(ios);
- (void)reset API_UNAVAILABLE(ios);
- (void)writeToDictionary:(nonnull NSMutableDictionary<NSString *,id> *)dictionary API_UNAVAILABLE(ios);
- (void)opened API_UNAVAILABLE(ios);
- (void)activated API_UNAVAILABLE(ios);
- (void)closed API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios);
- (void)updateParameters API_UNAVAILABLE(ios);
- (void)parametersUpdated API_UNAVAILABLE(ios);
- (void)logMessageWithLevel:(AMLogLevel)level format:(nonnull NSString *)format, ... __attribute__((format(NSString, 2, 3))) API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(ios);
@property (readonly, getter=isStopped, nonatomic) BOOL stopped API_UNAVAILABLE(ios);
@end

#ifdef __cplusplus
}
#endif
