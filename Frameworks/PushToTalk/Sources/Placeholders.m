// Placeholder bodies for what PushToTalk declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <PushToTalk/PushToTalk.h>
#import <PushToTalk/PTBase.h>
#import <PushToTalk/PTChannelDescriptor.h>
#import <PushToTalk/PTChannelManager.h>
#import <PushToTalk/PTChannelManagerDelegate.h>
#import <PushToTalk/PTChannelRestorationDelegate.h>
#import <PushToTalk/PTErrors.h>
#import <PushToTalk/PTParticipant.h>
#import <PushToTalk/PTPushResult.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "PushToTalk: %s is not implemented\n", name);
    abort();
}
