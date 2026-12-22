#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreGraphics/CGImage.h>
#import <ClassKit/CLSDefines.h>
#import <ClassKit/CLSObject.h>
#import <ClassKit/CLSProgressReportingCapability.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLSContextType : NSInteger;
typedef enum CLSContextType CLSContextType;

enum API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos) CLSContextType : NSInteger {
    CLSContextTypeNone = 0,
    CLSContextTypeApp,
    CLSContextTypeChapter,
    CLSContextTypeSection,
    CLSContextTypeLevel,
    CLSContextTypePage,
    CLSContextTypeTask,
    CLSContextTypeChallenge,
    CLSContextTypeQuiz,
    CLSContextTypeExercise,
    CLSContextTypeLesson,
    CLSContextTypeBook,
    CLSContextTypeGame,
    CLSContextTypeDocument,
    CLSContextTypeAudio,
    CLSContextTypeVideo,
    CLSContextTypeCourse API_AVAILABLE(ios(13.4), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos),
    CLSContextTypeCustom API_AVAILABLE(ios(13.4), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
};
typedef NSString *CLSContextTopic __attribute__((swift_wrapper(enum))) API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicMath API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicScience API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicLiteracyAndWriting API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicWorldLanguage API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicSocialScience API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicComputerScienceAndEngineering API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicArtsAndMusic API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
__attribute__((visibility("default"))) extern const CLSContextTopic _Nonnull CLSContextTopicHealthAndFitness API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSContext : CLSObject
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, copy, nonatomic) NSArray<NSString *> * _Nonnull identifierPath API_AVAILABLE(ios(13.4), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonatomic) NSString * _Nonnull identifier;
@property (nonatomic, strong, nullable) NSURL *universalLinkURL API_AVAILABLE(ios(11.4), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, assign, nonatomic) CLSContextType type;
@property (copy, nonatomic, nullable) NSString *customTypeName API_AVAILABLE(ios(13.4), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic) NSString * _Nonnull title;
@property (assign, nonatomic) NSInteger displayOrder;
@property (copy, nonatomic, nullable) CLSContextTopic topic;
@property (getter=isAssignable, assign, readwrite, nonatomic) BOOL assignable API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (assign, readwrite, nonatomic) NSRange suggestedAge API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (assign, readwrite, nonatomic) NSRange suggestedCompletionTime API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (readonly, copy, nonatomic) NSSet<CLSProgressReportingCapability *> * _Nonnull progressReportingCapabilities API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (copy, nonatomic, nullable) NSString *summary API_AVAILABLE(ios(13.4), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
@property (nonatomic, nullable) CGImageRef thumbnail API_AVAILABLE(ios(13.4), macCatalyst(14.0), macos(11.0)) API_UNAVAILABLE(tvos, watchos);
- (nonnull instancetype)initWithType:(CLSContextType)type identifier:(nonnull NSString *)identifier title:(nonnull NSString *)title __attribute__((objc_designated_initializer));
@property (readonly, getter=isActive, assign, nonatomic) BOOL active;
- (void)becomeActive;
- (void)resignActive;
- (void)setType:(CLSContextType)type API_AVAILABLE(ios(14), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)addProgressReportingCapabilities:(nonnull NSSet<CLSProgressReportingCapability *> *)capabilities API_AVAILABLE(ios(14), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
- (void)resetProgressReportingCapabilities API_AVAILABLE(ios(14), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos);
@end

@interface CLSContext(Hierarchy)
@property (readonly, nonatomic, weak, nullable) CLSContext *parent;
- (void)removeFromParent;
- (void)addChildContext:(nonnull CLSContext *)child;
- (void)descendantMatchingIdentifierPath:(nonnull NSArray<NSString *> *)identifierPath completion:(nonnull void (^)(CLSContext * _Nullable __strong, NSError * _Nullable))completion;
@property (readonly, copy, nonatomic) NSArray<CLSContext *> * _Nonnull navigationChildContexts API_AVAILABLE(ios(14.5), macCatalyst(14.5), macos(11.3)) API_UNAVAILABLE(tvos, watchos);
- (void)addNavigationChildContext:(nonnull CLSContext *)child API_AVAILABLE(ios(14.5), macos(11.3), macCatalyst(14.5)) API_UNAVAILABLE(watchos, tvos);
- (void)removeNavigationChildContext:(nonnull CLSContext *)child API_AVAILABLE(ios(14.5), macos(11.3), macCatalyst(14.5)) API_UNAVAILABLE(watchos, tvos);
@end

#ifdef __cplusplus
}
#endif
