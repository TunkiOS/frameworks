#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>
#import <HealthKit/HKSample.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKStateOfMindValenceClassification : NSInteger;
typedef enum HKStateOfMindValenceClassification HKStateOfMindValenceClassification;

enum __attribute__((swift_name("HKStateOfMind.ValenceClassification"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKStateOfMindValenceClassification : NSInteger {
    HKStateOfMindValenceClassificationVeryUnpleasant = 1,
    HKStateOfMindValenceClassificationUnpleasant,
    HKStateOfMindValenceClassificationSlightlyUnpleasant,
    HKStateOfMindValenceClassificationNeutral,
    HKStateOfMindValenceClassificationSlightlyPleasant,
    HKStateOfMindValenceClassificationPleasant,
    HKStateOfMindValenceClassificationVeryPleasant
};
__attribute__((visibility("default"))) extern NSNumber * _Nullable HKStateOfMindValenceClassificationForValence(double valence) __attribute__((swift_private));
enum __attribute__((enum_extensibility(open))) HKStateOfMindLabel : NSInteger;
typedef enum HKStateOfMindLabel HKStateOfMindLabel;

enum __attribute__((swift_name("HKStateOfMind.Label"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKStateOfMindLabel : NSInteger {
    HKStateOfMindLabelAmazed = 1,
    HKStateOfMindLabelAmused,
    HKStateOfMindLabelAngry,
    HKStateOfMindLabelAnxious,
    HKStateOfMindLabelAshamed,
    HKStateOfMindLabelBrave,
    HKStateOfMindLabelCalm,
    HKStateOfMindLabelContent,
    HKStateOfMindLabelDisappointed,
    HKStateOfMindLabelDiscouraged,
    HKStateOfMindLabelDisgusted,
    HKStateOfMindLabelEmbarrassed,
    HKStateOfMindLabelExcited,
    HKStateOfMindLabelFrustrated,
    HKStateOfMindLabelGrateful,
    HKStateOfMindLabelGuilty,
    HKStateOfMindLabelHappy,
    HKStateOfMindLabelHopeless,
    HKStateOfMindLabelIrritated,
    HKStateOfMindLabelJealous,
    HKStateOfMindLabelJoyful,
    HKStateOfMindLabelLonely,
    HKStateOfMindLabelPassionate,
    HKStateOfMindLabelPeaceful,
    HKStateOfMindLabelProud,
    HKStateOfMindLabelRelieved,
    HKStateOfMindLabelSad,
    HKStateOfMindLabelScared,
    HKStateOfMindLabelStressed,
    HKStateOfMindLabelSurprised,
    HKStateOfMindLabelWorried,
    HKStateOfMindLabelAnnoyed,
    HKStateOfMindLabelConfident,
    HKStateOfMindLabelDrained,
    HKStateOfMindLabelHopeful,
    HKStateOfMindLabelIndifferent,
    HKStateOfMindLabelOverwhelmed,
    HKStateOfMindLabelSatisfied
};
enum __attribute__((enum_extensibility(open))) HKStateOfMindAssociation : NSInteger;
typedef enum HKStateOfMindAssociation HKStateOfMindAssociation;

enum __attribute__((swift_name("HKStateOfMind.Association"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKStateOfMindAssociation : NSInteger {
    HKStateOfMindAssociationCommunity = 1,
    HKStateOfMindAssociationCurrentEvents,
    HKStateOfMindAssociationDating,
    HKStateOfMindAssociationEducation,
    HKStateOfMindAssociationFamily,
    HKStateOfMindAssociationFitness,
    HKStateOfMindAssociationFriends,
    HKStateOfMindAssociationHealth,
    HKStateOfMindAssociationHobbies,
    HKStateOfMindAssociationIdentity,
    HKStateOfMindAssociationMoney,
    HKStateOfMindAssociationPartner,
    HKStateOfMindAssociationSelfCare,
    HKStateOfMindAssociationSpirituality,
    HKStateOfMindAssociationTasks,
    HKStateOfMindAssociationTravel,
    HKStateOfMindAssociationWork,
    HKStateOfMindAssociationWeather
};
enum __attribute__((enum_extensibility(open))) HKStateOfMindKind : NSInteger;
typedef enum HKStateOfMindKind HKStateOfMindKind;

enum __attribute__((swift_name("HKStateOfMind.Kind"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0)) HKStateOfMindKind : NSInteger {
    HKStateOfMindKindMomentaryEmotion = 1,
    HKStateOfMindKindDailyMood = 2
};

__attribute__((visibility("default"))) API_AVAILABLE(ios(18.0), watchos(11.0), macCatalyst(18.0), macos(15.0), visionos(2.0))
@interface HKStateOfMind : HKSample <NSSecureCoding, NSCopying>
@property (readonly, assign, nonatomic) HKStateOfMindKind kind;
@property (readonly, assign, nonatomic) double valence;
@property (readonly, assign, nonatomic) HKStateOfMindValenceClassification valenceClassification;
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *labels __attribute__((swift_private));
@property (readonly, copy, nonatomic) NSArray<NSNumber *> *associations __attribute__((swift_private));
+ (nonnull instancetype)stateOfMindWithDate:(nonnull NSDate *)date kind:(HKStateOfMindKind)kind valence:(double)valence labels:(nonnull NSArray<NSNumber *> *)labels associations:(nonnull NSArray<NSNumber *> *)associations __attribute__((swift_private));
+ (nonnull instancetype)stateOfMindWithDate:(nonnull NSDate *)date kind:(HKStateOfMindKind)kind valence:(double)valence labels:(nonnull NSArray<NSNumber *> *)labels associations:(nonnull NSArray<NSNumber *> *)associations metadata:(nullable NSDictionary<NSString *,id> *)metadata __attribute__((swift_private));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
