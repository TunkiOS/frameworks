#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKScoredAssessment.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKGAD7AssessmentRisk : NSInteger;
typedef enum HKGAD7AssessmentRisk HKGAD7AssessmentRisk;

enum __attribute__((swift_name("HKGAD7Assessment.Risk"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKGAD7AssessmentRisk : NSInteger {
    HKGAD7AssessmentRiskNoneToMinimal = 1,
    HKGAD7AssessmentRiskMild,
    HKGAD7AssessmentRiskModerate,
    HKGAD7AssessmentRiskSevere
};
enum __attribute__((enum_extensibility(open))) HKGAD7AssessmentAnswer : NSInteger;
typedef enum HKGAD7AssessmentAnswer HKGAD7AssessmentAnswer;

enum __attribute__((swift_name("HKGAD7Assessment.Answer"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKGAD7AssessmentAnswer : NSInteger {
    HKGAD7AssessmentAnswerNotAtAll = 0,
    HKGAD7AssessmentAnswerSeveralDays,
    HKGAD7AssessmentAnswerMoreThanHalfTheDays,
    HKGAD7AssessmentAnswerNearlyEveryDay
};
__attribute__((visibility("default"))) extern NSInteger HKMinimumScoreForGAD7AssessmentRisk(HKGAD7AssessmentRisk risk) API_UNAVAILABLE(ios, watchos, macCatalyst, macos);
__attribute__((visibility("default"))) extern NSInteger HKMaximumScoreForGAD7AssessmentRisk(HKGAD7AssessmentRisk risk) API_UNAVAILABLE(ios, watchos, macCatalyst, macos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0))
@interface HKGAD7Assessment : HKScoredAssessment
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *answers __attribute__((swift_private));
@property (readonly, assign, nonatomic) HKGAD7AssessmentRisk risk;
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers __attribute__((swift_private));
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers metadata:(nullable NSDictionary<NSString *,id> *)metadata __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
