#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

@protocol CNChangeHistoryEventVisitor;
@class CNContact;
@class CNGroup;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryEvent : NSObject <NSCopying, NSSecureCoding>
- (void)acceptEventVisitor:(nonnull id<CNChangeHistoryEventVisitor>)visitor;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryDropEverythingEvent : CNChangeHistoryEvent
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryAddContactEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNContact * _Nonnull contact;
@property (readonly, nonatomic, strong, nullable) NSString *containerIdentifier;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryUpdateContactEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNContact * _Nonnull contact;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryDeleteContactEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) NSString * _Nonnull contactIdentifier;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryAddGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNGroup * _Nonnull group;
@property (readonly, nonatomic, strong) NSString * _Nonnull containerIdentifier;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryUpdateGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNGroup * _Nonnull group;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryDeleteGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) NSString * _Nonnull groupIdentifier;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryAddMemberToGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNContact * _Nonnull member;
@property (readonly, nonatomic, strong) CNGroup * _Nonnull group;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryRemoveMemberFromGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNContact * _Nonnull member;
@property (readonly, nonatomic, strong) CNGroup * _Nonnull group;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryAddSubgroupToGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNGroup * _Nonnull subgroup;
@property (readonly, nonatomic, strong) CNGroup * _Nonnull group;
@end

API_AVAILABLE(macos(10.15), ios(13.0), watchos(6.0))
@interface CNChangeHistoryRemoveSubgroupFromGroupEvent : CNChangeHistoryEvent
@property (readonly, nonatomic, strong) CNGroup * _Nonnull subgroup;
@property (readonly, nonatomic, strong) CNGroup * _Nonnull group;
@end

API_AVAILABLE(ios(13.0), macos(10.15), watchos(6.0))
@protocol CNChangeHistoryEventVisitor <NSObject>
- (void)visitDropEverythingEvent:(nonnull CNChangeHistoryDropEverythingEvent *)event;
- (void)visitAddContactEvent:(nonnull CNChangeHistoryAddContactEvent *)event;
- (void)visitUpdateContactEvent:(nonnull CNChangeHistoryUpdateContactEvent *)event;
- (void)visitDeleteContactEvent:(nonnull CNChangeHistoryDeleteContactEvent *)event;
@optional
- (void)visitAddGroupEvent:(nonnull CNChangeHistoryAddGroupEvent *)event;
- (void)visitUpdateGroupEvent:(nonnull CNChangeHistoryUpdateGroupEvent *)event;
- (void)visitDeleteGroupEvent:(nonnull CNChangeHistoryDeleteGroupEvent *)event;
- (void)visitAddMemberToGroupEvent:(nonnull CNChangeHistoryAddMemberToGroupEvent *)event;
- (void)visitRemoveMemberFromGroupEvent:(nonnull CNChangeHistoryRemoveMemberFromGroupEvent *)event;
- (void)visitAddSubgroupToGroupEvent:(nonnull CNChangeHistoryAddSubgroupToGroupEvent *)event;
- (void)visitRemoveSubgroupFromGroupEvent:(nonnull CNChangeHistoryRemoveSubgroupFromGroupEvent *)event;
@end

#ifdef __cplusplus
}
#endif
