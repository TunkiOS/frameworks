/* Function-like macros of <ConditionalMacros.h>: how the classic Mac OS
   interfaces spell function declarations, for a compiler with one calling
   convention. */
#ifndef _SYSROOT_MACROS_CONDITIONALMACROS_H_
#define _SYSROOT_MACROS_CONDITIONALMACROS_H_

/* A four-character constant, already in the right byte order. */
#define FOUR_CHAR_CODE(x) (x)

/* The start of a function declaration returning _type. Every calling
   convention the names tell apart is the C one here. */
#define EXTERN_API(_type) extern _type
#define EXTERN_API_C(_type) extern _type
#define EXTERN_API_STDCALL(_type) extern _type
#define EXTERN_API_C_STDCALL(_type) extern _type

/* The start of a function definition returning _type. */
#define DEFINE_API(_type) _type
#define DEFINE_API_C(_type) _type
#define DEFINE_API_STDCALL(_type) _type
#define DEFINE_API_C_STDCALL(_type) _type

/* A pointer to a function returning _type, named _name; the parameter list
   follows the macro. */
#define CALLBACK_API(_type,_name) _type (*_name)
#define CALLBACK_API_C(_type,_name) _type (*_name)
#define CALLBACK_API_STDCALL(_type,_name) _type (*_name)
#define CALLBACK_API_C_STDCALL(_type,_name) _type (*_name)

/* Inline 68K instruction words after a declaration: nothing on this target. */
#define ONEWORDINLINE(w1)
#define TWOWORDINLINE(w1,w2)
#define THREEWORDINLINE(w1,w2,w3)
#define FOURWORDINLINE(w1,w2,w3,w4)
#define FIVEWORDINLINE(w1,w2,w3,w4,w5)
#define SIXWORDINLINE(w1,w2,w3,w4,w5,w6)
#define SEVENWORDINLINE(w1,w2,w3,w4,w5,w6,w7)
#define EIGHTWORDINLINE(w1,w2,w3,w4,w5,w6,w7,w8)
#define NINEWORDINLINE(w1,w2,w3,w4,w5,w6,w7,w8,w9)
#define TENWORDINLINE(w1,w2,w3,w4,w5,w6,w7,w8,w9,w10)
#define ELEVENWORDINLINE(w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11)
#define TWELVEWORDINLINE(w1,w2,w3,w4,w5,w6,w7,w8,w9,w10,w11,w12)

#endif
