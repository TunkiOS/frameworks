// Placeholder bodies for what ClassKit declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <ClassKit/ClassKit.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreGraphics\"");
__asm__(".linker_option \"-framework\", \"Foundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "ClassKit: %s is not implemented\n", name);
    abort();
}


@implementation CLSActivity
- (double)progress { Stop(__func__); }
- (void)setProgress:(double)value { Stop(__func__); }
- (NSTimeInterval)duration { Stop(__func__); }
- (__kindof CLSActivityItem *)primaryActivityItem { Stop(__func__); }
- (void)setPrimaryActivityItem:(__kindof CLSActivityItem *)value { Stop(__func__); }
- (void)addProgressRangeFromStart:(double)start toEnd:(double)end { Stop(__func__); }
- (void)addAdditionalActivityItem:(nonnull CLSActivityItem *)activityItem { Stop(__func__); }
- (NSArray<__kindof CLSActivityItem *> *)additionalActivityItems { Stop(__func__); }
- (BOOL)isStarted { Stop(__func__); }
- (void)start { Stop(__func__); }
- (void)stop { Stop(__func__); }
- (void)removeAllActivityItems { Stop(__func__); }
@end

@implementation CLSActivityItem
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
@end

@implementation CLSBinaryItem
- (BOOL)value { Stop(__func__); }
- (void)setValue:(BOOL)value { Stop(__func__); }
- (CLSBinaryValueType)valueType { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title type:(CLSBinaryValueType)valueType { Stop(__func__); }
@end

@implementation CLSContext
- (NSArray<NSString *> *)identifierPath { Stop(__func__); }
- (NSString *)identifier { Stop(__func__); }
- (NSURL *)universalLinkURL { Stop(__func__); }
- (void)setUniversalLinkURL:(NSURL *)value { Stop(__func__); }
- (CLSContextType)type { Stop(__func__); }
- (NSString *)customTypeName { Stop(__func__); }
- (void)setCustomTypeName:(NSString *)value { Stop(__func__); }
- (NSString *)title { Stop(__func__); }
- (void)setTitle:(NSString *)value { Stop(__func__); }
- (NSInteger)displayOrder { Stop(__func__); }
- (void)setDisplayOrder:(NSInteger)value { Stop(__func__); }
- (CLSContextTopic)topic { Stop(__func__); }
- (void)setTopic:(CLSContextTopic)value { Stop(__func__); }
- (BOOL)isAssignable { Stop(__func__); }
- (void)setAssignable:(BOOL)value { Stop(__func__); }
- (NSRange)suggestedAge { Stop(__func__); }
- (void)setSuggestedAge:(NSRange)value { Stop(__func__); }
- (NSRange)suggestedCompletionTime { Stop(__func__); }
- (void)setSuggestedCompletionTime:(NSRange)value { Stop(__func__); }
- (NSSet<CLSProgressReportingCapability *> *)progressReportingCapabilities { Stop(__func__); }
- (NSString *)summary { Stop(__func__); }
- (void)setSummary:(NSString *)value { Stop(__func__); }
- (CGImageRef)thumbnail { Stop(__func__); }
- (void)setThumbnail:(CGImageRef)value { Stop(__func__); }
- (nonnull instancetype)initWithType:(CLSContextType)type identifier:(nonnull NSString *)identifier title:(nonnull NSString *)title { Stop(__func__); }
- (BOOL)isActive { Stop(__func__); }
- (void)becomeActive { Stop(__func__); }
- (void)resignActive { Stop(__func__); }
- (void)setType:(CLSContextType)type { Stop(__func__); }
- (void)addProgressReportingCapabilities:(nonnull NSSet<CLSProgressReportingCapability *> *)capabilities { Stop(__func__); }
- (void)resetProgressReportingCapabilities { Stop(__func__); }
- (CLSActivity *)currentActivity { Stop(__func__); }
- (nonnull CLSActivity *)createNewActivity { Stop(__func__); }
- (CLSContext *)parent { Stop(__func__); }
- (void)removeFromParent { Stop(__func__); }
- (void)addChildContext:(nonnull CLSContext *)child { Stop(__func__); }
- (void)descendantMatchingIdentifierPath:(nonnull NSArray<NSString *> *)identifierPath completion:(nonnull void (^)(CLSContext * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (NSArray<CLSContext *> *)navigationChildContexts { Stop(__func__); }
- (void)addNavigationChildContext:(nonnull CLSContext *)child { Stop(__func__); }
- (void)removeNavigationChildContext:(nonnull CLSContext *)child { Stop(__func__); }
@end

@implementation CLSDataStore
+ (CLSDataStore *)shared { Stop(__func__); }
- (CLSContext *)mainAppContext { Stop(__func__); }
- (CLSContext *)activeContext { Stop(__func__); }
- (CLSActivity *)runningActivity { Stop(__func__); }
- (id<CLSDataStoreDelegate>)delegate { Stop(__func__); }
- (void)setDelegate:(id<CLSDataStoreDelegate>)value { Stop(__func__); }
- (void)saveWithCompletion:(nullable void (^)(NSError * _Nullable))completion { Stop(__func__); }
- (void)completeAllAssignedActivitiesMatching:(nonnull NSArray<NSString *> *)contextPath { Stop(__func__); }
- (void)contextsMatchingPredicate:(nonnull NSPredicate *)predicate completion:(nonnull void (^)(NSArray<CLSContext *> * _Nonnull __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)contextsMatchingIdentifierPath:(nonnull NSArray<NSString *> *)identifierPath completion:(nonnull void (^)(NSArray<CLSContext *> * _Nonnull __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)removeContext:(nonnull CLSContext *)context { Stop(__func__); }
- (void)fetchActivityForURL:(nonnull NSURL *)url completion:(nonnull void (^)(CLSActivity * _Nullable __strong, NSError * _Nullable))completion { Stop(__func__); }
- (void)checkIsAssignedDocument:(nonnull NSURL *)documentURL completion:(nonnull void (^)(BOOL, NSError * _Nullable))completion { Stop(__func__); }
@end

@implementation CLSObject
- (NSDate *)dateCreated { Stop(__func__); }
- (NSDate *)dateLastModified { Stop(__func__); }
- (void)encodeWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
- (nullable instancetype)initWithCoder:(nonnull NSCoder *)coder { Stop(__func__); }
+ (BOOL)supportsSecureCoding { Stop(__func__); }
@end

@implementation CLSProgressReportingCapability
- (CLSProgressReportingCapabilityKind)kind { Stop(__func__); }
- (NSString *)details { Stop(__func__); }
- (nonnull instancetype)initWithKind:(CLSProgressReportingCapabilityKind)kind details:(nullable NSString *)details { Stop(__func__); }
@end

@implementation CLSQuantityItem
- (double)quantity { Stop(__func__); }
- (void)setQuantity:(double)value { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title { Stop(__func__); }
@end

@implementation CLSScoreItem
- (double)score { Stop(__func__); }
- (void)setScore:(double)value { Stop(__func__); }
- (double)maxScore { Stop(__func__); }
- (void)setMaxScore:(double)value { Stop(__func__); }
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title score:(double)score maxScore:(double)maxScore { Stop(__func__); }
@end

@implementation NSUserActivity (ClassKitPlaceholders)
- (BOOL)isClassKitDeepLink { Stop(__func__); }
- (NSArray<NSString *> *)contextIdentifierPath { Stop(__func__); }
@end
