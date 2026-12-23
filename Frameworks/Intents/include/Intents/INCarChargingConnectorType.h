#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Intents/IntentsDefines.h>

/// The kinds of plugs for charging.
typedef NSString *INCarChargingConnectorType __attribute__((swift_wrapper(enum))) __attribute__((swift_name("INCar.ChargingConnectorType")));

#ifdef __cplusplus
extern "C" {
#endif

/// The plug J1772.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeJ1772 __attribute__((swift_name("INCarChargingConnectorType.j1772"))) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug CCS1.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeCCS1 __attribute__((swift_name("INCarChargingConnectorType.ccs1"))) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug CCS2.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeCCS2 __attribute__((swift_name("INCarChargingConnectorType.ccs2"))) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug CHAdeMO.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeCHAdeMO __attribute__((swift_name("INCarChargingConnectorType.chaDeMo"))) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug GBTAC.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeGBTAC __attribute__((swift_name("INCarChargingConnectorType.gbtAC"))) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug GBTDC.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeGBTDC __attribute__((swift_name("INCarChargingConnectorType.gbtDC"))) API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug Tesla.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeTesla API_DEPRECATED("No longer supported.", ios(14.0, 17.4), watchos(7.0, 10.4)) API_UNAVAILABLE(macos, tvos);
/// The plug Mennekes.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeMennekes API_AVAILABLE(ios(14.0), watchos(7.0)) API_UNAVAILABLE(macos, tvos);
/// The plug NACSDC.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeNACSDC __attribute__((swift_name("INCarChargingConnectorType.nacsDC"))) API_AVAILABLE(ios(17.4), watchos(10.4)) API_UNAVAILABLE(macos, tvos);
/// The plug NACSAC.
__attribute__((visibility("default"))) extern const INCarChargingConnectorType INCarChargingConnectorTypeNACSAC __attribute__((swift_name("INCarChargingConnectorType.nacsAC"))) API_AVAILABLE(ios(17.4), watchos(10.4)) API_UNAVAILABLE(macos, tvos);

#ifdef __cplusplus
}
#endif
