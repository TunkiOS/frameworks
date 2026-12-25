/* Function-like macros of <AvailabilityInternal.h>: the pieces that turn a
   platform(version...) argument into one clang availability attribute. */
#ifndef _SYSROOT_MACROS_AVAILABILITYINTERNAL_H_
#define _SYSROOT_MACROS_AVAILABILITYINTERNAL_H_

/* A plain deprecation with an explanation. */
#define __AVAILABILITY_INTERNAL_DEPRECATED_MSG(_msg) __attribute__((deprecated(_msg)))

/* Turns its argument, after expansion, into a string literal. */
#define __API_RANGE_STRINGIFY(x) __API_RANGE_STRINGIFY2(x)
#define __API_RANGE_STRINGIFY2(x) #x

/* Always true: this compiler takes every form the headers offer. */
#define __swift_compiler_version_at_least(...) 1

/* One platform's clauses of the availability attribute. A platform argument
   such as macos(10.12) is glued to one of these prefixes, which makes it a
   call: (introduced), (introduced, deprecated) or (introduced, deprecated,
   obsoleted). */
#define __API_AVAILABLE_PLATFORM_macos(x) macos,introduced=x
#define __API_DEPRECATED_PLATFORM_macos(x,y) macos,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_macos(x,y,z) macos,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_macosx(x) macos,introduced=x
#define __API_DEPRECATED_PLATFORM_macosx(x,y) macos,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_macosx(x,y,z) macos,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_macOSApplicationExtension(x) macOSApplicationExtension,introduced=x
#define __API_DEPRECATED_PLATFORM_macOSApplicationExtension(x,y) macOSApplicationExtension,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_macOSApplicationExtension(x,y,z) macOSApplicationExtension,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_ios(x) ios,introduced=x
#define __API_DEPRECATED_PLATFORM_ios(x,y) ios,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_ios(x,y,z) ios,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_iOSApplicationExtension(x) iOSApplicationExtension,introduced=x
#define __API_DEPRECATED_PLATFORM_iOSApplicationExtension(x,y) iOSApplicationExtension,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_iOSApplicationExtension(x,y,z) iOSApplicationExtension,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_macCatalyst(x) macCatalyst,introduced=x
#define __API_DEPRECATED_PLATFORM_macCatalyst(x,y) macCatalyst,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_macCatalyst(x,y,z) macCatalyst,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_macCatalystApplicationExtension(x) macCatalystApplicationExtension,introduced=x
#define __API_DEPRECATED_PLATFORM_macCatalystApplicationExtension(x,y) macCatalystApplicationExtension,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_macCatalystApplicationExtension(x,y,z) macCatalystApplicationExtension,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_watchos(x) watchos,introduced=x
#define __API_DEPRECATED_PLATFORM_watchos(x,y) watchos,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_watchos(x,y,z) watchos,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_watchOSApplicationExtension(x) watchOSApplicationExtension,introduced=x
#define __API_DEPRECATED_PLATFORM_watchOSApplicationExtension(x,y) watchOSApplicationExtension,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_watchOSApplicationExtension(x,y,z) watchOSApplicationExtension,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_tvos(x) tvos,introduced=x
#define __API_DEPRECATED_PLATFORM_tvos(x,y) tvos,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_tvos(x,y,z) tvos,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_tvOSApplicationExtension(x) tvOSApplicationExtension,introduced=x
#define __API_DEPRECATED_PLATFORM_tvOSApplicationExtension(x,y) tvOSApplicationExtension,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_tvOSApplicationExtension(x,y,z) tvOSApplicationExtension,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_driverkit(x) driverkit,introduced=x
#define __API_DEPRECATED_PLATFORM_driverkit(x,y) driverkit,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_driverkit(x,y,z) driverkit,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_visionos(x) visionos,introduced=x
#define __API_DEPRECATED_PLATFORM_visionos(x,y) visionos,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_visionos(x,y,z) visionos,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_visionOSApplicationExtension(x) visionOSApplicationExtension,introduced=x
#define __API_DEPRECATED_PLATFORM_visionOSApplicationExtension(x,y) visionOSApplicationExtension,introduced=x,deprecated=y
#define __API_OBSOLETED_PLATFORM_visionOSApplicationExtension(x,y,z) visionOSApplicationExtension,introduced=x,deprecated=y,obsoleted=z
#define __API_AVAILABLE_PLATFORM_anyappleos(x) anyAppleOS,introduced=x
#define __API_DEPRECATED_PLATFORM_anyappleos(x,y) anyAppleOS,introduced=x,deprecated=y

/* One attribute from one platform argument: available, deprecated with a
   message or a replacement, obsoleted with a message or a replacement,
   unavailable. */
#define __sysroot_av_attr(...) __attribute__((availability(__VA_ARGS__)))
#define __API_A(x) __sysroot_av_attr(__API_AVAILABLE_PLATFORM_##x)
#define __API_D(msg,x) __sysroot_av_attr(__API_DEPRECATED_PLATFORM_##x,message=msg)
#define __API_DR(rep,x) __sysroot_av_attr(__API_DEPRECATED_PLATFORM_##x,replacement=rep)
#define __API_O(msg,x) __sysroot_av_attr(__API_OBSOLETED_PLATFORM_##x,message=msg)
#define __API_OR(rep,x) __sysroot_av_attr(__API_OBSOLETED_PLATFORM_##x,replacement=rep)
#define __API_U(x) __sysroot_av_attr(__API_UNAVAILABLE_PLATFORM_##x)

/* The same attributes for a region: each adds its attribute to the group
   that the region's opening "#pragma clang attribute push" started, for
   every kind of declaration in __API_APPLY_TO. */
#define __sysroot_av_region(...) _Pragma(__API_RANGE_STRINGIFY(clang attribute (__sysroot_av_attr(__VA_ARGS__), apply_to = __API_APPLY_TO)))
#define __sysroot_av_open _Pragma("clang attribute push")
#define __API_A_BEGIN(x) __sysroot_av_region(__API_AVAILABLE_PLATFORM_##x)
#define __API_D_BEGIN(msg,x) __sysroot_av_region(__API_DEPRECATED_PLATFORM_##x,message=msg)
#define __API_DR_BEGIN(rep,x) __sysroot_av_region(__API_DEPRECATED_PLATFORM_##x,replacement=rep)
#define __sysroot_av_o_begin(msg,x) __sysroot_av_region(__API_OBSOLETED_PLATFORM_##x,message=msg)
#define __API_OR_BEGIN(rep,x) __sysroot_av_region(__API_OBSOLETED_PLATFORM_##x,replacement=rep)
#define __API_U_BEGIN(x) __sysroot_av_region(__API_UNAVAILABLE_PLATFORM_##x)

/* Applying a two-argument macro m(c, platform) to each of 1 to 16 platform
   arguments, with the same first argument c every time.
   __sysroot_av_each_N handles exactly N; __sysroot_av_each counts them. */
#define __sysroot_av_each_1(m,c,a) m(c,a)
#define __sysroot_av_each_2(m,c,a,...) m(c,a) __sysroot_av_each_1(m,c,__VA_ARGS__)
#define __sysroot_av_each_3(m,c,a,...) m(c,a) __sysroot_av_each_2(m,c,__VA_ARGS__)
#define __sysroot_av_each_4(m,c,a,...) m(c,a) __sysroot_av_each_3(m,c,__VA_ARGS__)
#define __sysroot_av_each_5(m,c,a,...) m(c,a) __sysroot_av_each_4(m,c,__VA_ARGS__)
#define __sysroot_av_each_6(m,c,a,...) m(c,a) __sysroot_av_each_5(m,c,__VA_ARGS__)
#define __sysroot_av_each_7(m,c,a,...) m(c,a) __sysroot_av_each_6(m,c,__VA_ARGS__)
#define __sysroot_av_each_8(m,c,a,...) m(c,a) __sysroot_av_each_7(m,c,__VA_ARGS__)
#define __sysroot_av_each_9(m,c,a,...) m(c,a) __sysroot_av_each_8(m,c,__VA_ARGS__)
#define __sysroot_av_each_10(m,c,a,...) m(c,a) __sysroot_av_each_9(m,c,__VA_ARGS__)
#define __sysroot_av_each_11(m,c,a,...) m(c,a) __sysroot_av_each_10(m,c,__VA_ARGS__)
#define __sysroot_av_each_12(m,c,a,...) m(c,a) __sysroot_av_each_11(m,c,__VA_ARGS__)
#define __sysroot_av_each_13(m,c,a,...) m(c,a) __sysroot_av_each_12(m,c,__VA_ARGS__)
#define __sysroot_av_each_14(m,c,a,...) m(c,a) __sysroot_av_each_13(m,c,__VA_ARGS__)
#define __sysroot_av_each_15(m,c,a,...) m(c,a) __sysroot_av_each_14(m,c,__VA_ARGS__)
#define __sysroot_av_each_16(m,c,a,...) m(c,a) __sysroot_av_each_15(m,c,__VA_ARGS__)
#define __sysroot_av_nth(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,n,...) n
#define __sysroot_av_count(...) __sysroot_av_nth(__VA_ARGS__,16,15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0)
#define __sysroot_av_glue(a,b) __sysroot_av_glue2(a,b)
#define __sysroot_av_glue2(a,b) a##b
#define __sysroot_av_each(m,c,...) __sysroot_av_glue(__sysroot_av_each_,__sysroot_av_count(__VA_ARGS__))(m,c,__VA_ARGS__)

/* The one-argument macros above, in the two-argument shape the loop calls. */
#define __sysroot_av_a(c,x) __API_A(x)
#define __sysroot_av_u(c,x) __API_U(x)
#define __sysroot_av_a_begin(c,x) __API_A_BEGIN(x)
#define __sysroot_av_u_begin(c,x) __API_U_BEGIN(x)

/* Fixed-count forms: NAME<k> takes k+1 platform arguments (after the message
   or replacement, where there is one) and gives one attribute for each. The
   _BEGIN forms only add to an open region; they do not open it. */
#define __API_AVAILABLE0(arg0) __sysroot_av_each_1(__sysroot_av_a,~,arg0)
#define __API_AVAILABLE1(arg0,arg1) __sysroot_av_each_2(__sysroot_av_a,~,arg0,arg1)
#define __API_AVAILABLE2(arg0,arg1,arg2) __sysroot_av_each_3(__sysroot_av_a,~,arg0,arg1,arg2)
#define __API_AVAILABLE3(arg0,arg1,arg2,arg3) __sysroot_av_each_4(__sysroot_av_a,~,arg0,arg1,arg2,arg3)
#define __API_AVAILABLE4(arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4)
#define __API_AVAILABLE5(arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_AVAILABLE6(arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_AVAILABLE7(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_AVAILABLE8(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_AVAILABLE9(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_AVAILABLE10(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_AVAILABLE11(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_AVAILABLE12(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_AVAILABLE13(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_AVAILABLE14(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_AVAILABLE15(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__sysroot_av_a,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_AVAILABLE_BEGIN0(arg0) __sysroot_av_each_1(__sysroot_av_a_begin,~,arg0)
#define __API_AVAILABLE_BEGIN1(arg0,arg1) __sysroot_av_each_2(__sysroot_av_a_begin,~,arg0,arg1)
#define __API_AVAILABLE_BEGIN2(arg0,arg1,arg2) __sysroot_av_each_3(__sysroot_av_a_begin,~,arg0,arg1,arg2)
#define __API_AVAILABLE_BEGIN3(arg0,arg1,arg2,arg3) __sysroot_av_each_4(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3)
#define __API_AVAILABLE_BEGIN4(arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4)
#define __API_AVAILABLE_BEGIN5(arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_AVAILABLE_BEGIN6(arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_AVAILABLE_BEGIN7(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_AVAILABLE_BEGIN8(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_AVAILABLE_BEGIN9(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_AVAILABLE_BEGIN10(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_AVAILABLE_BEGIN11(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_AVAILABLE_BEGIN12(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_AVAILABLE_BEGIN13(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_AVAILABLE_BEGIN14(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_AVAILABLE_BEGIN15(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__sysroot_av_a_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_DEPRECATED_MSG0(msg,arg0) __sysroot_av_each_1(__API_D,msg,arg0)
#define __API_DEPRECATED_MSG1(msg,arg0,arg1) __sysroot_av_each_2(__API_D,msg,arg0,arg1)
#define __API_DEPRECATED_MSG2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_D,msg,arg0,arg1,arg2)
#define __API_DEPRECATED_MSG3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_D,msg,arg0,arg1,arg2,arg3)
#define __API_DEPRECATED_MSG4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_D,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_DEPRECATED_MSG5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_DEPRECATED_MSG6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_DEPRECATED_MSG7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_DEPRECATED_MSG8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_DEPRECATED_MSG9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_DEPRECATED_MSG10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_DEPRECATED_MSG11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_DEPRECATED_MSG12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_DEPRECATED_MSG13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_DEPRECATED_MSG14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_DEPRECATED_MSG15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_D,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_DEPRECATED_BEGIN0(msg,arg0) __sysroot_av_each_1(__API_D_BEGIN,msg,arg0)
#define __API_DEPRECATED_BEGIN1(msg,arg0,arg1) __sysroot_av_each_2(__API_D_BEGIN,msg,arg0,arg1)
#define __API_DEPRECATED_BEGIN2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_D_BEGIN,msg,arg0,arg1,arg2)
#define __API_DEPRECATED_BEGIN3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3)
#define __API_DEPRECATED_BEGIN4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_DEPRECATED_BEGIN5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_DEPRECATED_BEGIN6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_DEPRECATED_BEGIN7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_DEPRECATED_BEGIN8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_DEPRECATED_BEGIN9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_DEPRECATED_BEGIN10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_DEPRECATED_BEGIN11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_DEPRECATED_BEGIN12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_DEPRECATED_BEGIN13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_DEPRECATED_BEGIN14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_DEPRECATED_BEGIN15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_D_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_DEPRECATED_REP0(msg,arg0) __sysroot_av_each_1(__API_DR,msg,arg0)
#define __API_DEPRECATED_REP1(msg,arg0,arg1) __sysroot_av_each_2(__API_DR,msg,arg0,arg1)
#define __API_DEPRECATED_REP2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_DR,msg,arg0,arg1,arg2)
#define __API_DEPRECATED_REP3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_DR,msg,arg0,arg1,arg2,arg3)
#define __API_DEPRECATED_REP4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_DR,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_DEPRECATED_REP5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_DEPRECATED_REP6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_DEPRECATED_REP7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_DEPRECATED_REP8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_DEPRECATED_REP9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_DEPRECATED_REP10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_DEPRECATED_REP11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_DEPRECATED_REP12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_DEPRECATED_REP13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_DEPRECATED_REP14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_DEPRECATED_REP15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_DR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN0(msg,arg0) __sysroot_av_each_1(__API_DR_BEGIN,msg,arg0)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN1(msg,arg0,arg1) __sysroot_av_each_2(__API_DR_BEGIN,msg,arg0,arg1)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_DR_BEGIN,msg,arg0,arg1,arg2)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_DR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_OBSOLETED_MSG0(msg,arg0) __sysroot_av_each_1(__API_O,msg,arg0)
#define __API_OBSOLETED_MSG1(msg,arg0,arg1) __sysroot_av_each_2(__API_O,msg,arg0,arg1)
#define __API_OBSOLETED_MSG2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_O,msg,arg0,arg1,arg2)
#define __API_OBSOLETED_MSG3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_O,msg,arg0,arg1,arg2,arg3)
#define __API_OBSOLETED_MSG4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_O,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_OBSOLETED_MSG5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_OBSOLETED_MSG6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_OBSOLETED_MSG7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_OBSOLETED_MSG8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_OBSOLETED_MSG9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_OBSOLETED_MSG10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_OBSOLETED_MSG11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_OBSOLETED_MSG12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_OBSOLETED_MSG13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_OBSOLETED_MSG14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_OBSOLETED_MSG15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_O,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_OBSOLETED_BEGIN0(msg,arg0) __sysroot_av_each_1(__sysroot_av_o_begin,msg,arg0)
#define __API_OBSOLETED_BEGIN1(msg,arg0,arg1) __sysroot_av_each_2(__sysroot_av_o_begin,msg,arg0,arg1)
#define __API_OBSOLETED_BEGIN2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__sysroot_av_o_begin,msg,arg0,arg1,arg2)
#define __API_OBSOLETED_BEGIN3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3)
#define __API_OBSOLETED_BEGIN4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_OBSOLETED_BEGIN5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_OBSOLETED_BEGIN6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_OBSOLETED_BEGIN7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_OBSOLETED_BEGIN8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_OBSOLETED_BEGIN9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_OBSOLETED_BEGIN10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_OBSOLETED_BEGIN11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_OBSOLETED_BEGIN12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_OBSOLETED_BEGIN13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_OBSOLETED_BEGIN14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_OBSOLETED_BEGIN15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__sysroot_av_o_begin,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_OBSOLETED_REP0(msg,arg0) __sysroot_av_each_1(__API_OR,msg,arg0)
#define __API_OBSOLETED_REP1(msg,arg0,arg1) __sysroot_av_each_2(__API_OR,msg,arg0,arg1)
#define __API_OBSOLETED_REP2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_OR,msg,arg0,arg1,arg2)
#define __API_OBSOLETED_REP3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_OR,msg,arg0,arg1,arg2,arg3)
#define __API_OBSOLETED_REP4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_OR,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_OBSOLETED_REP5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_OBSOLETED_REP6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_OBSOLETED_REP7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_OBSOLETED_REP8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_OBSOLETED_REP9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_OBSOLETED_REP10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_OBSOLETED_REP11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_OBSOLETED_REP12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_OBSOLETED_REP13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_OBSOLETED_REP14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_OBSOLETED_REP15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_OR,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN0(msg,arg0) __sysroot_av_each_1(__API_OR_BEGIN,msg,arg0)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN1(msg,arg0,arg1) __sysroot_av_each_2(__API_OR_BEGIN,msg,arg0,arg1)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN2(msg,arg0,arg1,arg2) __sysroot_av_each_3(__API_OR_BEGIN,msg,arg0,arg1,arg2)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN3(msg,arg0,arg1,arg2,arg3) __sysroot_av_each_4(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN4(msg,arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN5(msg,arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN6(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN7(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN8(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN9(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN10(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN11(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN12(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN13(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN14(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN15(msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__API_OR_BEGIN,msg,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_UNAVAILABLE0(arg0) __sysroot_av_each_1(__sysroot_av_u,~,arg0)
#define __API_UNAVAILABLE1(arg0,arg1) __sysroot_av_each_2(__sysroot_av_u,~,arg0,arg1)
#define __API_UNAVAILABLE2(arg0,arg1,arg2) __sysroot_av_each_3(__sysroot_av_u,~,arg0,arg1,arg2)
#define __API_UNAVAILABLE3(arg0,arg1,arg2,arg3) __sysroot_av_each_4(__sysroot_av_u,~,arg0,arg1,arg2,arg3)
#define __API_UNAVAILABLE4(arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4)
#define __API_UNAVAILABLE5(arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_UNAVAILABLE6(arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_UNAVAILABLE7(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_UNAVAILABLE8(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_UNAVAILABLE9(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_UNAVAILABLE10(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_UNAVAILABLE11(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_UNAVAILABLE12(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_UNAVAILABLE13(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_UNAVAILABLE14(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_UNAVAILABLE15(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__sysroot_av_u,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)
#define __API_UNAVAILABLE_BEGIN0(arg0) __sysroot_av_each_1(__sysroot_av_u_begin,~,arg0)
#define __API_UNAVAILABLE_BEGIN1(arg0,arg1) __sysroot_av_each_2(__sysroot_av_u_begin,~,arg0,arg1)
#define __API_UNAVAILABLE_BEGIN2(arg0,arg1,arg2) __sysroot_av_each_3(__sysroot_av_u_begin,~,arg0,arg1,arg2)
#define __API_UNAVAILABLE_BEGIN3(arg0,arg1,arg2,arg3) __sysroot_av_each_4(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3)
#define __API_UNAVAILABLE_BEGIN4(arg0,arg1,arg2,arg3,arg4) __sysroot_av_each_5(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4)
#define __API_UNAVAILABLE_BEGIN5(arg0,arg1,arg2,arg3,arg4,arg5) __sysroot_av_each_6(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5)
#define __API_UNAVAILABLE_BEGIN6(arg0,arg1,arg2,arg3,arg4,arg5,arg6) __sysroot_av_each_7(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6)
#define __API_UNAVAILABLE_BEGIN7(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7) __sysroot_av_each_8(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7)
#define __API_UNAVAILABLE_BEGIN8(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8) __sysroot_av_each_9(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8)
#define __API_UNAVAILABLE_BEGIN9(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9) __sysroot_av_each_10(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9)
#define __API_UNAVAILABLE_BEGIN10(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10) __sysroot_av_each_11(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10)
#define __API_UNAVAILABLE_BEGIN11(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11) __sysroot_av_each_12(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11)
#define __API_UNAVAILABLE_BEGIN12(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12) __sysroot_av_each_13(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12)
#define __API_UNAVAILABLE_BEGIN13(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13) __sysroot_av_each_14(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13)
#define __API_UNAVAILABLE_BEGIN14(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14) __sysroot_av_each_15(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14)
#define __API_UNAVAILABLE_BEGIN15(arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15) __sysroot_av_each_16(__sysroot_av_u_begin,~,arg0,arg1,arg2,arg3,arg4,arg5,arg6,arg7,arg8,arg9,arg10,arg11,arg12,arg13,arg14,arg15)

/* Selectors: given up to 16 arguments followed by a list of 16 names, give
   the name that lines up with the argument count. */
#define __API_AVAILABLE_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,NAME,...) NAME
#define __API_AVAILABLE_BEGIN_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,NAME,...) NAME
#define __API_DEPRECATED_MSG_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_DEPRECATED_BEGIN_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_DEPRECATED_REP_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_DEPRECATED_WITH_REPLACEMENT_BEGIN_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_OBSOLETED_MSG_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_OBSOLETED_BEGIN_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_OBSOLETED_REP_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_OBSOLETED_WITH_REPLACEMENT_BEGIN_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,_16,NAME,...) NAME
#define __API_UNAVAILABLE_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,NAME,...) NAME
#define __API_UNAVAILABLE_BEGIN_GET_MACRO_93585900(_0,_1,_2,_3,_4,_5,_6,_7,_8,_9,_10,_11,_12,_13,_14,_15,NAME,...) NAME

#endif
