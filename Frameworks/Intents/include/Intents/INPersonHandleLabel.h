#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

/// What an address is for.
typedef NSString *INPersonHandleLabel __attribute__((swift_wrapper(struct)));

#ifdef __cplusplus
extern "C" {
#endif

/// The label home.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelHome __attribute__((swift_name("INPersonHandleLabel.home"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label work.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelWork __attribute__((swift_name("INPersonHandleLabel.work"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label i phone.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabeliPhone __attribute__((swift_name("INPersonHandleLabel.iPhone"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label mobile.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelMobile __attribute__((swift_name("INPersonHandleLabel.mobile"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label main.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelMain __attribute__((swift_name("INPersonHandleLabel.main"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label home fax.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelHomeFax __attribute__((swift_name("INPersonHandleLabel.homeFax"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label work fax.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelWorkFax __attribute__((swift_name("INPersonHandleLabel.workFax"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label pager.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelPager __attribute__((swift_name("INPersonHandleLabel.pager"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label other.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelOther __attribute__((swift_name("INPersonHandleLabel.other"))) API_AVAILABLE(ios(10.2), macos(11.0), watchos(3.2)) API_UNAVAILABLE(tvos);
/// The label school.
__attribute__((visibility("default"))) extern const INPersonHandleLabel INPersonHandleLabelSchool __attribute__((swift_name("INPersonHandleLabel.school"))) API_AVAILABLE(ios(14.0), macos(11.0), watchos(7.0)) API_UNAVAILABLE(tvos);

#ifdef __cplusplus
}
#endif
