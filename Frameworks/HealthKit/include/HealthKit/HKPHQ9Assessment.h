#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKScoredAssessment.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKPHQ9AssessmentRisk : NSInteger;
typedef enum HKPHQ9AssessmentRisk HKPHQ9AssessmentRisk;

enum __attribute__((swift_name("HKPHQ9Assessment.Risk"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKPHQ9AssessmentRisk : NSInteger {
    HKPHQ9AssessmentRiskNoneToMinimal = 1,
    HKPHQ9AssessmentRiskMild,
    HKPHQ9AssessmentRiskModerate,
    HKPHQ9AssessmentRiskModeratelySevere,
    HKPHQ9AssessmentRiskSevere
};
enum __attribute__((enum_extensibility(open))) HKPHQ9AssessmentAnswer : NSInteger;
typedef enum HKPHQ9AssessmentAnswer HKPHQ9AssessmentAnswer;

enum __attribute__((swift_name("HKPHQ9Assessment.Answer"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKPHQ9AssessmentAnswer : NSInteger {
    HKPHQ9AssessmentAnswerNotAtAll = 0,
    HKPHQ9AssessmentAnswerSeveralDays,
    HKPHQ9AssessmentAnswerMoreThanHalfTheDays,
    HKPHQ9AssessmentAnswerNearlyEveryDay,
    HKPHQ9AssessmentAnswerPreferNotToAnswer
};
__attribute__((visibility("default"))) extern NSInteger HKMinimumScoreForPHQ9AssessmentRisk(HKPHQ9AssessmentRisk risk) API_UNAVAILABLE(ios, watchos, macCatalyst, macos);
__attribute__((visibility("default"))) extern NSInteger HKMaximumScoreForPHQ9AssessmentRisk(HKPHQ9AssessmentRisk risk) API_UNAVAILABLE(ios, watchos, macCatalyst, macos);

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0))
@interface HKPHQ9Assessment : HKScoredAssessment
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *answers __attribute__((swift_private));
@property (readonly, assign, nonatomic) HKPHQ9AssessmentRisk risk;
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers __attribute__((swift_private));
+ (nonnull instancetype)assessmentWithDate:(nonnull NSDate *)date answers:(nonnull NSArray<NSNumber *> *)answers metadata:(nullable NSDictionary<NSString *,id> *)metadata __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
