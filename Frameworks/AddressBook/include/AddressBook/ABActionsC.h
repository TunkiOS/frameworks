#pragma once
#include <os/availability.h>
#include <AddressBook/ABAddressBookC.h>
#include <CoreFoundation/CoreFoundation.h>

typedef CFStringRef (*ABActionGetPropertyCallback)(void);
typedef CFStringRef (*ABActionCopyTitleCallback)(ABPersonRef, CFStringRef);
typedef Boolean (*ABActionEnabledCallback)(ABPersonRef, CFStringRef);
typedef void (*ABActionSelectedCallback)(ABPersonRef, CFStringRef);

typedef struct {
    CFIndex version;
    ABActionGetPropertyCallback property;
    ABActionCopyTitleCallback title;
    ABActionEnabledCallback enabled;
    ABActionSelectedCallback selected;
} ABActionCallbacks;
