#pragma once

#include <AttributeGraphCxx/AGAttributeType.h>
#include <AttributeGraphCxx/AGBase.h>

AG_ASSUME_NONNULL_BEGIN

AG_EXTERN_C_BEGIN

typedef struct AGAttributeInfo {
    const AGAttributeType *type;
    const void *body;
} AGAttributeInfo;

AG_EXTERN_C_END

AG_ASSUME_NONNULL_END
