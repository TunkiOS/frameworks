/* Function-like macros of <xpc/base.h>: attributes, typed enumerations and
   token helpers of the XPC headers. */
#ifndef _SYSROOT_MACROS_XPC_BASE_H_
#define _SYSROOT_MACROS_XPC_BASE_H_

/* One token made of two; the first form expands its arguments. */
#define XPC_CONCAT_(_A, _B) _A ## _B
#define XPC_CONCAT(_A, _B) XPC_CONCAT_(_A, _B)

/* The attribute named _X, with arguments if there are any. The reserved
   spelling keeps a program's own macro named after an attribute out of it.
   The empty macro at the end makes clang print a type that has the attribute
   with the attribute itself, not the name of the macro that wrote it. */
#define _SYSROOT_XPC_NOTHING
#define XPC_ATTRIBUTE(_X, ...) \
    __attribute__((__ ## _X ## __ __VA_OPT__((__VA_ARGS__)))) _SYSROOT_XPC_NOTHING

/* A declaration's name in Swift, as a string, or the reason it has none. */
#define XPC_SWIFT_NAME(_Name) XPC_ATTRIBUTE(swift_name, _Name)
#define XPC_SWIFT_UNAVAILABLE(msg) \
    __attribute__((__availability__(swift, unavailable, message = msg)))

/* Deprecated, or not to be used at all, with the reason. */
#define XPC_DEPRECATED(_M) XPC_ATTRIBUTE(deprecated, _M)
#define XPC_UNAVAILABLE(m) XPC_ATTRIBUTE(unavailable, m)

/* The parameters (counted from 1) that give the size of the memory returned:
   one, or two to multiply. */
#define XPC_ALLOC_SIZE(...) XPC_ATTRIBUTE(alloc_size, __VA_ARGS__)

/* printf-style checking: positions of the format and of its first argument. */
#define XPC_PRINTF(_M, _N) XPC_ATTRIBUTE(format, __printf__, _M, _N)

/* Diagnose calls as clang does those of a builtin; the variadic part says
   which parameters are the builtin's. */
#define XPC_DIAGNOSE_AS(_Builtin, ...) XPC_ATTRIBUTE(diagnose_as_builtin, _Builtin, __VA_ARGS__)

/* Control never gets here. */
#define _xpc_unreachable() __builtin_unreachable()

/* Enumerations with a fixed underlying type, named _name with _t added; the
   flags form is a set of bits. */
#define XPC_ENUM(_name, _type, ...) \
    typedef enum XPC_ATTRIBUTE(enum_extensibility, closed) : _type { __VA_ARGS__ } _name ## _t
#define XPC_FLAGS_ENUM(_name, _type, ...) \
    typedef enum XPC_ATTRIBUTE(enum_extensibility, closed) XPC_ATTRIBUTE(flag_enum) \
        : _type { __VA_ARGS__ } _name ## _t

/* Pointer bounds: N bytes, or N elements. */
#define XPC_SIZEDBY(N) __sized_by(N)
#define XPC_COUNTEDBY(N) __counted_by(N)

/* A pointer of the type given, with bounds of _size bytes or of one object,
   on the caller's word. Without bounds checking it is only a cast. */
#if __has_feature(bounds_safety)
#define XPC_UNSAFE_FORGE_SIZED_BY(_type, _ptr, _size) \
    __unsafe_forge_bidi_indexable(_type, _ptr, _size)
#define XPC_UNSAFE_FORGE_SINGLE(_type, _ptr) __unsafe_forge_single(_type, _ptr)
#else
#define XPC_UNSAFE_FORGE_SIZED_BY(_type, _ptr, _size) ((_type)(_ptr))
#define XPC_UNSAFE_FORGE_SINGLE(_type, _ptr) ((_type)(_ptr))
#endif

#endif
