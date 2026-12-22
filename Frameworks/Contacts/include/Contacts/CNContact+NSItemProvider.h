#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Contacts/CNContact.h>

@interface CNContact(NSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end
