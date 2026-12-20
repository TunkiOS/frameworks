#import <Foundation/Foundation.h>

NSErrorDomain const BGTaskSchedulerErrorDomain = @"BGTaskSchedulerErrorDomain";
#import <BackgroundTasks/BGTaskRequest.h>

#if TARGET_OS_IOS || TARGET_OS_MACCATALYST
@interface BGTaskRequest (ProtectionStorage)
- (nullable NSString *)_bgFileProtectionValue;
- (void)_bgSetFileProtectionValue:(nullable NSString *)value;
@end

@implementation BGHealthResearchTaskRequest

- (NSFileProtectionType)protectionTypeOfRequiredData {
    return [self _bgFileProtectionValue];
}

- (void)setProtectionTypeOfRequiredData:(NSFileProtectionType)value {
    [self _bgSetFileProtectionValue:value];
}

@end
#endif
