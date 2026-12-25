/* Fields of an interface media word, for <net/if_media.h>. */
#ifndef _SYSROOT_MACROS_NET_IF_MEDIA_H_
#define _SYSROOT_MACROS_NET_IF_MEDIA_H_

/* A media word is a type, a subtype, options and an instance, each in its
   own bits, which the masks give. */
#define IFM_TYPE(x) ((x) & IFM_NMASK)
#define IFM_SUBTYPE(x) ((x) & IFM_TMASK)
#define IFM_TYPE_OPTIONS(x) ((x) & IFM_OMASK)
#define IFM_OPTIONS(x) ((x) & (IFM_OMASK | IFM_GMASK))
#define IFM_INST(x) (((x) & IFM_IMASK) >> IFM_ISHIFT)
/* Subtypes have run out of the five bits first given them: the bits of a
   subtype's number above those go apart, in IFM_TMASK_EXT. */
#define IFM_X(x) (((x) & IFM_TMASK_COMPAT) | (((x) << IFM_TMASK_EXT_SHIFT) & IFM_TMASK_EXT))
#define IFM_X_SUBTYPE(x) IFM_X(x)

#define IFM_MAKEWORD(type, subtype, options, instance) \
    ((type) | (subtype) | (options) | ((instance) << IFM_ISHIFT))

#endif
