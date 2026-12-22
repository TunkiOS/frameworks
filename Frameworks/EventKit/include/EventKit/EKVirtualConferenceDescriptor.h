#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *EKVirtualConferenceRoomTypeIdentifier __attribute__((swift_bridged_typedef)) API_AVAILABLE(macos(12.0), ios(15.0));

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0))
@interface EKVirtualConferenceRoomTypeDescriptor : NSObject
- (nonnull instancetype)initWithTitle:(nonnull NSString *)title identifier:(nonnull EKVirtualConferenceRoomTypeIdentifier)identifier __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSString * _Nonnull title;
@property (readonly, copy, nonatomic) EKVirtualConferenceRoomTypeIdentifier _Nonnull identifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0))
@interface EKVirtualConferenceURLDescriptor : NSObject
- (nonnull instancetype)initWithTitle:(nullable NSString *)title URL:(nonnull NSURL *)URL __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic) NSURL * _Nonnull URL;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(12.0), ios(15.0))
@interface EKVirtualConferenceDescriptor : NSObject
- (nonnull instancetype)initWithTitle:(nullable NSString *)title URLDescriptors:(nonnull NSArray<EKVirtualConferenceURLDescriptor *> *)URLDescriptors conferenceDetails:(nullable NSString *)conferenceDetails __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic, nullable) NSString *title;
@property (readonly, copy, nonatomic) NSArray<EKVirtualConferenceURLDescriptor *> * _Nonnull URLDescriptors;
@property (readonly, copy, nonatomic, nullable) NSString *conferenceDetails;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
