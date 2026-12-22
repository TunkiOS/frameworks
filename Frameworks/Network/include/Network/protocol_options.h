#pragma once
#include <os/availability.h>
#include <Network/nw_object.h>
#include <stdint.h>
#include <stdbool.h>
#include <stdlib.h>
#ifdef __OBJC__

@protocol OS_nw_protocol_definition <NSObject>
@end

typedef NSObject<OS_nw_protocol_definition> *nw_protocol_definition_t __attribute__((objc_independent_class));
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__
struct nw_protocol_definition;
typedef struct nw_protocol_definition *nw_protocol_definition_t;
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) bool nw_protocol_definition_is_equal(nw_protocol_definition_t _Nonnull definition1, nw_protocol_definition_t _Nonnull definition2);
#ifdef __OBJC__

@protocol OS_nw_protocol_options <NSObject>
@end

typedef NSObject<OS_nw_protocol_options> *nw_protocol_options_t __attribute__((objc_independent_class));
#else
struct nw_protocol_options;
typedef struct nw_protocol_options *nw_protocol_options_t;
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_options_copy_definition(nw_protocol_options_t _Nonnull options);
#ifdef __OBJC__

@protocol OS_nw_protocol_metadata <NSObject>
@end

typedef NSObject<OS_nw_protocol_metadata> *nw_protocol_metadata_t __attribute__((objc_independent_class));
#else
struct nw_protocol_metadata;
typedef struct nw_protocol_metadata *nw_protocol_metadata_t;
#endif
API_AVAILABLE(macos(10.14), ios(12.0), watchos(5.0), tvos(12.0)) nw_protocol_definition_t _Nonnull nw_protocol_metadata_copy_definition(nw_protocol_metadata_t _Nonnull metadata);

#ifdef __cplusplus
}
#endif
