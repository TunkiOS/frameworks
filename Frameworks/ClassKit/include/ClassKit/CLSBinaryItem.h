#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <ClassKit/CLSActivityItem.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) CLSBinaryValueType : NSInteger;
typedef enum CLSBinaryValueType CLSBinaryValueType;

enum API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos) CLSBinaryValueType : NSInteger {
    CLSBinaryValueTypeTrueFalse = 0,
    CLSBinaryValueTypePassFail,
    CLSBinaryValueTypeYesNo,
    CLSBinaryValueTypeCorrectIncorrect API_AVAILABLE(ios(12.2), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
};

API_AVAILABLE(ios(11.3), macos(11.0), macCatalyst(14.0)) API_UNAVAILABLE(watchos, tvos)
@interface CLSBinaryItem : CLSActivityItem
@property (assign, nonatomic) BOOL value;
@property (readonly, assign, nonatomic) CLSBinaryValueType valueType;
- (nonnull instancetype)initWithIdentifier:(nonnull NSString *)identifier title:(nonnull NSString *)title type:(CLSBinaryValueType)valueType __attribute__((objc_designated_initializer));
@end

#ifdef __cplusplus
}
#endif
