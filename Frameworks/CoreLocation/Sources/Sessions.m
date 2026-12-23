#import <CoreLocation/CoreLocation.h>
#import <TargetConditionals.h>

// Service sessions and background activity sessions, which macOS doesn't have.

#if TARGET_OS_IPHONE

/// The reasons there is no location, as the bits CoreLocationPrivate's Diagnostics has.
enum {
    DeniedReason = 1,
    DeniedGloballyReason = 2,
    RestrictedReason = 4,
    RequestInProgressReason = 8,
};

#define HIDDEN __attribute__((visibility("hidden")))
/// Calls the handler on the service's queue with the reasons there are, then again when the authorization changes,
/// until the token it returns is released.
extern HIDDEN id CLSessionObserve(void (^handler)(NSInteger reasons)) NS_RETURNS_RETAINED;
/// Asks for authorization when a session needs some.
extern HIDDEN void CLSessionRequest(NSInteger requirement);
extern HIDDEN BOOL CLSessionIsAlways(void);

@implementation CLServiceSessionDiagnostic {
@public
    NSInteger _reasons;
    BOOL _alwaysDenied;
}

- (BOOL)authorizationDenied { return (_reasons & DeniedReason) != 0; }
- (BOOL)authorizationDeniedGlobally { return (_reasons & DeniedGloballyReason) != 0; }
- (BOOL)authorizationRestricted { return (_reasons & RestrictedReason) != 0; }
- (BOOL)authorizationRequestInProgress { return (_reasons & RequestInProgressReason) != 0; }
- (BOOL)insufficientlyInUse { return NO; }
- (BOOL)serviceSessionRequired { return NO; }
// Programs that may know the location know it exactly.
- (BOOL)fullAccuracyDenied { return NO; }
- (BOOL)alwaysAuthorizationDenied { return _alwaysDenied; }

@end

@implementation CLServiceSession {
    id _observation;
}

+ (CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)requirement {
    CLSessionRequest(requirement);
    return (id)[(NSObject *)[self alloc] init];
}

+ (CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)requirement
                                              queue:(dispatch_queue_t)queue
                                            handler:(void (^)(CLServiceSessionDiagnostic *))handler {
    CLServiceSession *session = [self sessionRequiringAuthorization:requirement];
    session->_observation = CLSessionObserve(^(NSInteger reasons) {
        CLServiceSessionDiagnostic *diagnostic = [CLServiceSessionDiagnostic new];
        diagnostic->_reasons = reasons;
        diagnostic->_alwaysDenied = requirement == CLServiceSessionAuthorizationRequirementAlways && !CLSessionIsAlways()
            && (reasons & RequestInProgressReason) == 0;
        dispatch_async(queue, ^{ handler(diagnostic); });
    });
    return session;
}

+ (CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)requirement
                             fullAccuracyPurposeKey:(NSString *)purposeKey {
    return [self sessionRequiringAuthorization:requirement];
}

+ (CLServiceSession *)sessionRequiringAuthorization:(CLServiceSessionAuthorizationRequirement)requirement
                             fullAccuracyPurposeKey:(NSString *)purposeKey
                                              queue:(dispatch_queue_t)queue
                                            handler:(void (^)(CLServiceSessionDiagnostic *))handler {
    return [self sessionRequiringAuthorization:requirement queue:queue handler:handler];
}

- (void)invalidate { _observation = nil; }

@end

@implementation CLBackgroundActivitySessionDiagnostic {
@public
    NSInteger _reasons;
}

- (BOOL)authorizationDenied { return (_reasons & DeniedReason) != 0; }
- (BOOL)authorizationDeniedGlobally { return (_reasons & DeniedGloballyReason) != 0; }
- (BOOL)authorizationRestricted { return (_reasons & RestrictedReason) != 0; }
- (BOOL)authorizationRequestInProgress { return (_reasons & RequestInProgressReason) != 0; }
- (BOOL)insufficientlyInUse { return NO; }
- (BOOL)serviceSessionRequired { return NO; }

@end

@implementation CLBackgroundActivitySession {
    id _observation;
}

+ (instancetype)backgroundActivitySession { return (id)[(NSObject *)[self alloc] init]; }

+ (instancetype)backgroundActivitySessionWithQueue:(dispatch_queue_t)queue
                                           handler:(void (^)(CLBackgroundActivitySessionDiagnostic *))handler {
    CLBackgroundActivitySession *session = [self backgroundActivitySession];
    session->_observation = CLSessionObserve(^(NSInteger reasons) {
        CLBackgroundActivitySessionDiagnostic *diagnostic = [CLBackgroundActivitySessionDiagnostic new];
        diagnostic->_reasons = reasons;
        dispatch_async(queue, ^{ handler(diagnostic); });
    });
    return session;
}

- (void)invalidate { _observation = nil; }

@end

#endif
