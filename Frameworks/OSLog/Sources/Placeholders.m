// Placeholder bodies for what OSLog declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OSLog/OSLog.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OSLog: %s is not implemented\n", name);
    abort();
}


@implementation OSLogEntry
- (NSString *)composedMessage { Stop(__func__); }
- (NSDate *)date { Stop(__func__); }
- (OSLogEntryStoreCategory)storeCategory { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation OSLogEntryActivity
- (os_activity_id_t)parentActivityIdentifier { Stop(__func__); }
- (os_activity_id_t)activityIdentifier { Stop(__func__); }
- (NSString *)process { Stop(__func__); }
- (pid_t)processIdentifier { Stop(__func__); }
- (NSString *)sender { Stop(__func__); }
- (uint64_t)threadIdentifier { Stop(__func__); }
@end

@implementation OSLogEntryBoundary
@end

@implementation OSLogEntryLog
- (OSLogEntryLogLevel)level { Stop(__func__); }
- (os_activity_id_t)activityIdentifier { Stop(__func__); }
- (NSString *)process { Stop(__func__); }
- (pid_t)processIdentifier { Stop(__func__); }
- (NSString *)sender { Stop(__func__); }
- (uint64_t)threadIdentifier { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (NSArray<OSLogMessageComponent *> *)components { Stop(__func__); }
- (NSString *)formatString { Stop(__func__); }
- (NSString *)subsystem { Stop(__func__); }
@end

@implementation OSLogEntrySignpost
- (os_signpost_id_t)signpostIdentifier { Stop(__func__); }
- (NSString *)signpostName { Stop(__func__); }
- (OSLogEntrySignpostType)signpostType { Stop(__func__); }
- (os_activity_id_t)activityIdentifier { Stop(__func__); }
- (NSString *)process { Stop(__func__); }
- (pid_t)processIdentifier { Stop(__func__); }
- (NSString *)sender { Stop(__func__); }
- (uint64_t)threadIdentifier { Stop(__func__); }
- (NSString *)category { Stop(__func__); }
- (NSArray<OSLogMessageComponent *> *)components { Stop(__func__); }
- (NSString *)formatString { Stop(__func__); }
- (NSString *)subsystem { Stop(__func__); }
@end

@implementation OSLogEnumerator
@end

@implementation OSLogMessageComponent
- (NSString *)formatSubstring { Stop(__func__); }
- (NSString *)placeholder { Stop(__func__); }
- (OSLogMessageComponentArgumentCategory)argumentCategory { Stop(__func__); }
- (NSData *)argumentDataValue { Stop(__func__); }
- (double)argumentDoubleValue { Stop(__func__); }
- (int64_t)argumentInt64Value { Stop(__func__); }
- (NSNumber *)argumentNumberValue { Stop(__func__); }
- (NSString *)argumentStringValue { Stop(__func__); }
- (uint64_t)argumentUInt64Value { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation OSLogPosition
@end

@implementation OSLogStore
+ (nullable instancetype)localStoreAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)storeWithScope:(OSLogStoreScope)scope error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
+ (nullable instancetype)storeWithURL:(nonnull NSURL *)url error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull instancetype)init { Stop(__func__); }
- (nullable OSLogEnumerator *)entriesEnumeratorWithOptions:(OSLogEnumeratorOptions)options position:(nullable OSLogPosition *)position predicate:(nullable NSPredicate *)predicate error:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nullable OSLogEnumerator *)entriesEnumeratorAndReturnError:(NSError * _Nullable * _Nullable)error { Stop(__func__); }
- (nonnull OSLogPosition *)positionWithDate:(nonnull NSDate *)date { Stop(__func__); }
- (nonnull OSLogPosition *)positionWithTimeIntervalSinceEnd:(NSTimeInterval)seconds { Stop(__func__); }
- (nonnull OSLogPosition *)positionWithTimeIntervalSinceLatestBoot:(NSTimeInterval)seconds { Stop(__func__); }
@end
