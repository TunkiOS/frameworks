#pragma once
#include <os/availability.h>
#import <EventKit/EventKitDefines.h>
#import <EventKit/EKObject.h>
#import <EventKit/EKTypes.h>

@class ABPerson;
@class ABAddressBook;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.8))
@interface EKParticipant : EKObject <NSCopying>
@property (readonly, nonatomic) NSURL * _Nonnull URL;
@property (readonly, nonatomic, nullable) NSString *name;
@property (readonly, nonatomic) EKParticipantStatus participantStatus;
@property (readonly, nonatomic) EKParticipantRole participantRole;
@property (readonly, nonatomic) EKParticipantType participantType;
@property (readonly, getter=isCurrentUser, nonatomic) BOOL currentUser API_AVAILABLE(macos(10.9));
@property (readonly, nonatomic) NSPredicate *contactPredicate API_AVAILABLE(macos(10.11));
- (nullable ABPerson *)ABPersonInAddressBook:(nonnull ABAddressBook *)addressBook API_DEPRECATED("No longer supported.", macos(10.8, 10.11));
@end

#ifdef __cplusplus
}
#endif
