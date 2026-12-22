#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) PKContentVersion : NSInteger;
typedef enum PKContentVersion PKContentVersion API_AVAILABLE(ios(17.0), macos(14.0));

enum PKContentVersion : NSInteger {
    PKContentVersion1 __attribute__((swift_name("version1"))) = 1,
    PKContentVersion2 __attribute__((swift_name("version2"))),
    PKContentVersion3 __attribute__((swift_name("version3"))) API_AVAILABLE(ios(17.5), macos(14.5)),
    PKContentVersion4 __attribute__((swift_name("version4"))) API_AVAILABLE(ios(26.0), macos(26.0), visionos(26.0)),
    PKContentVersion5 __attribute__((swift_name("version5"))) API_AVAILABLE(ios(27.0), macos(27.0), visionos(27.0)),
    PKContentVersionLatest = 5
};

#ifdef __cplusplus
}
#endif
