#pragma once
#include <os/availability.h>
#import <Cocoa/Cocoa.h>
#import <AddressBook/ABPerson.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7)) API_UNAVAILABLE(macCatalyst)
@interface ABPersonView : NSView
@property (assign) BOOL editing;
@property (readwrite, retain) ABPerson *person;
@property (assign) BOOL shouldShowLinkedPeople API_AVAILABLE(macos(10.8));
@end

#ifdef __cplusplus
}
#endif
