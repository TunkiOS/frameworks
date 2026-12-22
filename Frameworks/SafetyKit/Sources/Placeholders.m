// Placeholder bodies for what SafetyKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <SafetyKit/SafetyKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreLocation\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "SafetyKit: %s is not implemented\n", name);
    abort();
}


@implementation SACrashDetectionEvent
- (NSDate *)date { Stop(__func__); }
- (SACrashDetectionEventResponse)response { Stop(__func__); }
- (CLLocation *)location { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
- (nonnull id)copyWithZone:(nullable NSZone *)zone { Stop(__func__); }
@end

@implementation SACrashDetectionManager
+ (BOOL)isAvailable { Stop(__func__); }
- (SAAuthorizationStatus)authorizationStatus { Stop(__func__); }
- (id<SACrashDetectionDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SACrashDetectionDelegate>)value { Stop(__func__); }
- (void)requestAuthorizationWithCompletionHandler:(nonnull void (^)(SAAuthorizationStatus, NSError * _Nullable))handler { Stop(__func__); }
@end

@implementation SAEmergencyResponseManager
- (id<SAEmergencyResponseDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<SAEmergencyResponseDelegate>)value { Stop(__func__); }
- (void)dialVoiceCallToPhoneNumber:(nonnull NSString *)phoneNumber completionHandler:(nonnull void (^)(BOOL, NSError * _Nullable))handler { Stop(__func__); }
@end
