#pragma once
#include <os/availability.h>
#include <stdint.h>
#include <mach/message.h>

typedef uint64_t OSObjectRef;

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kIORPCVersion190615 = (mach_msg_id_t)1302509196,
    kIORPCVersion190615Reply = (mach_msg_id_t)1302509197
};

enum {
    kIORPCMessageRemote = 1,
    kIORPCMessageLocalHost = 2,
    kIORPCMessageKernel = 4,
    kIORPCMessageOneway = 8,
    kIORPCMessageObjectRefs = 16,
    kIORPCMessageOnqueue = 32,
    kIORPCMessageError = 64,
    kIORPCMessageSimpleReply = 128,
    kIORPCMessageDeepSerialization = 256
};

enum {
    kIORPCMessageIDKernel = (1ULL << 63)
};

struct IORPCMessageMach {
    mach_msg_header_t msgh;
    mach_msg_body_t msgh_body;
    mach_msg_port_descriptor_t objects[0];
};
typedef struct IORPCMessageMach IORPCMessageMach;

#pragma pack(push, 4)
struct IORPCMessage {
    uint64_t msgid;
    uint64_t flags;
    uint64_t objectRefs;
    OSObjectRef objects[0];
};
#pragma pack(pop)
typedef struct IORPCMessage IORPCMessage;
extern IORPCMessage *IORPCMessageFromMach(IORPCMessageMach *msg, bool reply);

#pragma pack(push, 4)
struct IORPCMessageErrorReturnContent {
    IORPCMessage hdr;
    kern_return_t result;
    uint32_t pad;
};
#pragma pack(pop)
typedef struct IORPCMessageErrorReturnContent IORPCMessageErrorReturnContent;

#pragma pack(push, 4)
struct IORPCMessageErrorReturn {
    IORPCMessageMach mach;
    IORPCMessageErrorReturnContent content;
};
#pragma pack(pop)

struct IORPC {
    IORPCMessageMach *message;
    IORPCMessageMach *reply;
    uint32_t sendSize;
    uint32_t replySize;
};
typedef struct IORPC IORPC;

enum {
    kOSClassCanRemote = 1
};

struct OSClassDescription {
    uint32_t descriptionSize;
    char name[96];
    char superName[96];
    uint32_t methodOptionsSize;
    uint32_t methodOptionsOffset;
    uint32_t metaMethodOptionsSize;
    uint32_t metaMethodOptionsOffset;
    uint32_t queueNamesSize;
    uint32_t queueNamesOffset;
    uint32_t methodNamesSize;
    uint32_t methodNamesOffset;
    uint32_t metaMethodNamesSize;
    uint32_t metaMethodNamesOffset;
    uint64_t flags;
    uint64_t resv1[8];
    uint64_t methodOptions[0];
    uint64_t metaMethodOptions[0];
    char dispatchNames[0];
    char methodNames[0];
    char metaMethodNames[0];
};

#ifdef __cplusplus
}
#endif
