#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) HKActivityMoveMode : NSInteger;
typedef enum HKActivityMoveMode HKActivityMoveMode;

enum API_AVAILABLE(ios(14.0), watchos(7.0), macCatalyst(14.0), macos(13.0)) HKActivityMoveMode : NSInteger {
    HKActivityMoveModeActiveEnergy = 1,
    HKActivityMoveModeAppleMoveTime = 2
};
enum __attribute__((enum_extensibility(open))) HKBiologicalSex : NSInteger;
typedef enum HKBiologicalSex HKBiologicalSex;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKBiologicalSex : NSInteger {
    HKBiologicalSexNotSet = 0,
    HKBiologicalSexFemale = 1,
    HKBiologicalSexMale = 2,
    HKBiologicalSexOther API_AVAILABLE(ios(8.2), watchos(2.0), macCatalyst(13.0), macos(13.0)) = 3
};
enum __attribute__((enum_extensibility(open))) HKBloodType : NSInteger;
typedef enum HKBloodType HKBloodType;

enum API_AVAILABLE(ios(8.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKBloodType : NSInteger {
    HKBloodTypeNotSet = 0,
    HKBloodTypeAPositive = 1,
    HKBloodTypeANegative = 2,
    HKBloodTypeBPositive = 3,
    HKBloodTypeBNegative = 4,
    HKBloodTypeABPositive = 5,
    HKBloodTypeABNegative = 6,
    HKBloodTypeOPositive = 7,
    HKBloodTypeONegative = 8
};
enum __attribute__((enum_extensibility(open))) HKFitzpatrickSkinType : NSInteger;
typedef enum HKFitzpatrickSkinType HKFitzpatrickSkinType;

enum API_AVAILABLE(ios(9.0), watchos(2.0), macCatalyst(13.0), macos(13.0)) HKFitzpatrickSkinType : NSInteger {
    HKFitzpatrickSkinTypeNotSet = 0,
    HKFitzpatrickSkinTypeI = 1,
    HKFitzpatrickSkinTypeII = 2,
    HKFitzpatrickSkinTypeIII = 3,
    HKFitzpatrickSkinTypeIV = 4,
    HKFitzpatrickSkinTypeV = 5,
    HKFitzpatrickSkinTypeVI = 6
};
enum __attribute__((enum_extensibility(open))) HKReferenceSex : NSInteger;
typedef enum HKReferenceSex HKReferenceSex;

enum API_AVAILABLE(ios(27.3), watchos(27.3), macCatalyst(27.3), macos(27.3), visionos(27.3)) HKReferenceSex : NSInteger {
    HKReferenceSexNotSet = 0,
    HKReferenceSexFemale = 1,
    HKReferenceSexMale = 2
};
enum __attribute__((enum_extensibility(open))) HKWheelchairUse : NSInteger;
typedef enum HKWheelchairUse HKWheelchairUse;

enum API_AVAILABLE(ios(10.0), watchos(3.0), macCatalyst(13.0), macos(13.0)) HKWheelchairUse : NSInteger {
    HKWheelchairUseNotSet = 0,
    HKWheelchairUseNo = 1,
    HKWheelchairUseYes = 2
};

#ifdef __cplusplus
}
#endif
