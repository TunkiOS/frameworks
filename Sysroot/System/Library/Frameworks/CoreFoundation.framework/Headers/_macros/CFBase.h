/* Function-like macros of <CoreFoundation/CFBase.h>: what the compiler and Swift
   are told of a type or a function. */
#ifndef _SYSROOT_MACROS_COREFOUNDATION_CFBASE_H_
#define _SYSROOT_MACROS_COREFOUNDATION_CFBASE_H_

/* The Objective-C class a type is toll-free bridged to; and, where only the
   conversions are functions, the class and the methods that convert. */
#define CF_BRIDGED_TYPE(T) __attribute__((objc_bridge(T)))
#define CF_BRIDGED_MUTABLE_TYPE(T) __attribute__((objc_bridge_mutable(T)))
#define CF_RELATED_TYPE(T, C, I) __attribute__((objc_bridge_related(T, C, I)))

/* The declaration's name in Swift; and a function not for async code. */
#define CF_SWIFT_NAME(_name) __attribute__((swift_name(#_name)))
#define CF_SWIFT_UNAVAILABLE_FROM_ASYNC(msg) \
    __attribute__((swift_attr("@_unavailableFromAsync(message: \"" msg "\")")))

/* The typed form of an allocation function, where the allocator has types:
   here it has none (CF_HAS_TYPED_ALLOCATOR). */
#define _CF_TYPED_ALLOC(override, type_param_pos)

/* Between BEGIN and END the declarations are audited for what the one or two
   arguments name (nullability, sendability). */
#define __sysroot_cf_audit(edge, one, two, which, ...) which(edge, one, two)
#define __sysroot_cf_audit_one(edge, one, two) __CF_HEADER_AUDIT_##edge##_##one
#define __sysroot_cf_audit_two(edge, one, two) \
    __CF_HEADER_AUDIT_##edge##_##one __CF_HEADER_AUDIT_##edge##_##two
#define CF_HEADER_AUDIT_BEGIN(...) \
    __sysroot_cf_audit(BEGIN, __VA_ARGS__, __sysroot_cf_audit_two, __sysroot_cf_audit_one, )
#define CF_HEADER_AUDIT_END(...) \
    __sysroot_cf_audit(END, __VA_ARGS__, __sysroot_cf_audit_two, __sysroot_cf_audit_one, )

#endif
