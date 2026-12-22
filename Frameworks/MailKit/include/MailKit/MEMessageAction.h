#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) MEMessageActionMessageColor : NSInteger;
typedef enum MEMessageActionMessageColor MEMessageActionMessageColor;

enum __attribute__((swift_name("MEMessageAction.MessageColor"))) API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEMessageActionMessageColor : NSInteger {
    MEMessageActionMessageColorNone,
    MEMessageActionMessageColorGreen,
    MEMessageActionMessageColorYellow,
    MEMessageActionMessageColorOrange,
    MEMessageActionMessageColorRed,
    MEMessageActionMessageColorPurple,
    MEMessageActionMessageColorBlue,
    MEMessageActionMessageColorGray
};
enum __attribute__((enum_extensibility(open))) MEMessageActionFlag : NSInteger;
typedef enum MEMessageActionFlag MEMessageActionFlag;

enum __attribute__((swift_name("MEMessageAction.Flag"))) API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos) MEMessageActionFlag : NSInteger {
    MEMessageActionFlagNone,
    MEMessageActionFlagDefaultColor,
    MEMessageActionFlagRed,
    MEMessageActionFlagOrange,
    MEMessageActionFlagYellow,
    MEMessageActionFlagGreen,
    MEMessageActionFlagBlue,
    MEMessageActionFlagPurple,
    MEMessageActionFlagGray
};

API_AVAILABLE(macos(12.0)) API_UNAVAILABLE(ios, watchos, macCatalyst, tvos)
@interface MEMessageAction : NSObject <NSSecureCoding>
@property (readonly, class) MEMessageAction * _Nonnull moveToTrashAction;
@property (readonly, class) MEMessageAction * _Nonnull moveToArchiveAction;
@property (readonly, class) MEMessageAction * _Nonnull moveToJunkAction;
@property (readonly, class) MEMessageAction * _Nonnull markAsReadAction;
@property (readonly, class) MEMessageAction * _Nonnull markAsUnreadAction;
+ (nonnull instancetype)flagActionWithFlag:(MEMessageActionFlag)flag __attribute__((swift_name("flag(_:)")));
+ (nonnull instancetype)setBackgroundColorActionWithColor:(MEMessageActionMessageColor)color __attribute__((swift_name("setBackgroundColor(_:)")));
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
