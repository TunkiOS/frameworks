/* What a printer can do, read from its PostScript Printer Description. See
 * "PPD API" at https://www.cups.org/doc/api-ppd.html. */
#ifndef _SYSROOT_CUPS_PPD_H
#define _SYSROOT_CUPS_PPD_H

#include <stddef.h>
#include <stdio.h>
#include <sys/cdefs.h>

#define PPD_VERSION 4.3

/* Room for a line, a keyword and a text in a file, with the zero. */
#define PPD_MAX_LINE 256
#define PPD_MAX_NAME 41
#define PPD_MAX_TEXT 81

/* A list and a file of CUPS's own, and what it keeps for a file. */
typedef struct _cups_array_s cups_array_t;
typedef struct _cups_file_s cups_file_t;
typedef struct _ppd_cache_s _ppd_cache_t;

/* What comes of reading a file, and how strictly it is read. */
typedef enum ppd_status_e {
    PPD_OK = 0,
    PPD_FILE_OPEN_ERROR,
    PPD_NULL_FILE,
    PPD_ALLOC_ERROR,
    PPD_MISSING_PPDADOBE4,
    PPD_MISSING_VALUE,
    PPD_INTERNAL_ERROR,
    PPD_BAD_OPEN_GROUP,
    PPD_NESTED_OPEN_GROUP,
    PPD_BAD_OPEN_UI,
    PPD_NESTED_OPEN_UI,
    PPD_BAD_ORDER_DEPENDENCY,
    PPD_BAD_UI_CONSTRAINTS,
    PPD_MISSING_ASTERISK,
    PPD_LINE_TOO_LONG,
    PPD_ILLEGAL_CHARACTER,
    PPD_ILLEGAL_MAIN_KEYWORD,
    PPD_ILLEGAL_OPTION_KEYWORD,
    PPD_ILLEGAL_TRANSLATION,
    PPD_ILLEGAL_WHITESPACE,
    PPD_BAD_CUSTOM_PARAM,
    PPD_MISSING_OPTION_KEYWORD,
    PPD_BAD_VALUE,
    PPD_MISSING_CLOSE_GROUP,
    PPD_BAD_CLOSE_UI,
    PPD_MISSING_CLOSE_UI,
    PPD_MAX_STATUS
} ppd_status_t;
typedef enum ppd_conform_e {
    PPD_CONFORM_RELAXED,
    PPD_CONFORM_STRICT
} ppd_conform_t;

/* A printer's colours. */
typedef enum ppd_cs_e {
    PPD_CS_CMYK = -4,
    PPD_CS_CMY,
    PPD_CS_GRAY = 1,
    PPD_CS_RGB = 3,
    PPD_CS_RGBK,
    PPD_CS_N
} ppd_cs_t;

/* An option: how it is chosen, where its code goes in a job, and what there
 * is to choose from. */
typedef enum ppd_ui_e {
    PPD_UI_BOOLEAN,
    PPD_UI_PICKONE,
    PPD_UI_PICKMANY
} ppd_ui_t;
typedef enum ppd_section_e {
    PPD_ORDER_ANY,
    PPD_ORDER_DOCUMENT,
    PPD_ORDER_EXIT,
    PPD_ORDER_JCL,
    PPD_ORDER_PAGE,
    PPD_ORDER_PROLOG
} ppd_section_t;
typedef struct ppd_option_s ppd_option_t;
typedef struct ppd_choice_s {
    char marked;
    char choice[PPD_MAX_NAME];
    char text[PPD_MAX_TEXT];
    char *code;
    ppd_option_t *option;
} ppd_choice_t;
struct ppd_option_s {
    char conflicted;
    char keyword[PPD_MAX_NAME];
    char defchoice[PPD_MAX_NAME];
    char text[PPD_MAX_TEXT];
    ppd_ui_t ui;
    ppd_section_t section;
    float order;
    int num_choices;
    ppd_choice_t *choices;
};

/* Options that are shown together. */
typedef struct ppd_group_s {
    char text[PPD_MAX_TEXT - PPD_MAX_NAME];
    char name[PPD_MAX_NAME];
    int num_options;
    ppd_option_t *options;
    int num_subgroups;
    struct ppd_group_s *subgroups;
} ppd_group_t;

/* Two choices that do not go together. */
typedef struct ppd_const_s {
    char option1[PPD_MAX_NAME];
    char choice1[PPD_MAX_NAME];
    char option2[PPD_MAX_NAME];
    char choice2[PPD_MAX_NAME];
} ppd_const_t;

/* Any other keyword of the file. */
typedef struct ppd_attr_s {
    char name[PPD_MAX_NAME];
    char spec[PPD_MAX_NAME];
    char text[PPD_MAX_TEXT];
    char *value;
} ppd_attr_t;

/* A size of paper, and the part that can be printed on, in points. */
typedef struct ppd_size_s {
    int marked;
    char name[PPD_MAX_NAME];
    float width;
    float length;
    float left;
    float bottom;
    float right;
    float top;
} ppd_size_t;

/* A language beside PostScript, and a colour correction. */
typedef struct ppd_emul_s {
    char name[PPD_MAX_NAME];
    char *start;
    char *stop;
} ppd_emul_t;
typedef struct ppd_profile_s {
    char resolution[PPD_MAX_NAME];
    char media_type[PPD_MAX_NAME];
    float density;
    float gamma;
    float matrix[3][3];
} ppd_profile_t;

/* An option whose value is typed in, and each part of that. */
typedef enum ppd_cptype_e {
    PPD_CUSTOM_UNKNOWN = -1,
    PPD_CUSTOM_CURVE,
    PPD_CUSTOM_INT,
    PPD_CUSTOM_INVCURVE,
    PPD_CUSTOM_PASSCODE,
    PPD_CUSTOM_PASSWORD,
    PPD_CUSTOM_POINTS,
    PPD_CUSTOM_REAL,
    PPD_CUSTOM_STRING
} ppd_cptype_t;
typedef union ppd_cplimit_u {
    float custom_curve;
    int custom_int;
    float custom_invcurve;
    int custom_passcode;
    int custom_password;
    float custom_points;
    float custom_real;
    int custom_string;
} ppd_cplimit_t;
typedef union ppd_cpvalue_u {
    float custom_curve;
    int custom_int;
    float custom_invcurve;
    char *custom_passcode;
    char *custom_password;
    float custom_points;
    float custom_real;
    char *custom_string;
} ppd_cpvalue_t;
typedef struct ppd_cparam_s {
    char name[PPD_MAX_NAME];
    char text[PPD_MAX_TEXT];
    int order;
    ppd_cptype_t type;
    ppd_cplimit_t minimum;
    ppd_cplimit_t maximum;
    ppd_cpvalue_t current;
} ppd_cparam_t;
typedef struct ppd_coption_s {
    char keyword[PPD_MAX_NAME];
    ppd_option_t *option;
    int marked;
    cups_array_t *params;
} ppd_coption_t;

/* The whole file. The members from sorted_attrs on are CUPS's own. */
typedef struct ppd_file_s {
    int language_level;
    int color_device;
    int variable_sizes;
    int accurate_screens;
    int contone_only;
    int landscape;
    int model_number;
    int manual_copies;
    int throughput;
    ppd_cs_t colorspace;
    char *patches;
    int num_emulations;
    ppd_emul_t *emulations;
    char *jcl_begin;
    char *jcl_ps;
    char *jcl_end;
    char *lang_encoding;
    char *lang_version;
    char *modelname;
    char *ttrasterizer;
    char *manufacturer;
    char *product;
    char *nickname;
    char *shortnickname;
    int num_groups;
    ppd_group_t *groups;
    int num_sizes;
    ppd_size_t *sizes;
    float custom_min[2];
    float custom_max[2];
    float custom_margins[4];
    int num_consts;
    ppd_const_t *consts;
    int num_fonts;
    char **fonts;
    int num_profiles;
    ppd_profile_t *profiles;
    int num_filters;
    char **filters;
    int flip_duplex;
    char *protocols;
    char *pcfilename;
    int num_attrs;
    int cur_attr;
    ppd_attr_t **attrs;
    cups_array_t *sorted_attrs;
    cups_array_t *options;
    cups_array_t *coptions;
    cups_array_t *marked;
    cups_array_t *cups_uiconstraints;
    _ppd_cache_t *cache;
} ppd_file_t;

__BEGIN_DECLS

/* Reading a file, and why it failed. */
ppd_file_t *ppdOpen(FILE *);
ppd_file_t *ppdOpen2(cups_file_t *);
ppd_file_t *ppdOpenFd(int descriptor);
ppd_file_t *ppdOpenFile(const char *path);
void ppdClose(ppd_file_t *);
void ppdSetConformance(ppd_conform_t);
ppd_status_t ppdLastError(int *line);
const char *ppdErrorString(ppd_status_t);

/* Its texts in the user's language. */
int ppdLocalize(ppd_file_t *);
ppd_attr_t *ppdLocalizeAttr(ppd_file_t *, const char *keyword, const char *spec);
const char *ppdLocalizeIPPReason(ppd_file_t *, const char *reason, const char *scheme, char *text, size_t size);
const char *ppdLocalizeMarkerName(ppd_file_t *, const char *name);

/* Looking for keywords, options and choices. */
ppd_attr_t *ppdFindAttr(ppd_file_t *, const char *name, const char *spec);
ppd_attr_t *ppdFindNextAttr(ppd_file_t *, const char *name, const char *spec);
ppd_option_t *ppdFindOption(ppd_file_t *, const char *keyword);
ppd_option_t *ppdFirstOption(ppd_file_t *);
ppd_option_t *ppdNextOption(ppd_file_t *);
ppd_choice_t *ppdFindChoice(ppd_option_t *, const char *choice);
ppd_coption_t *ppdFindCustomOption(ppd_file_t *, const char *keyword);
ppd_cparam_t *ppdFindCustomParam(ppd_coption_t *, const char *name);
ppd_cparam_t *ppdFirstCustomParam(ppd_coption_t *);
ppd_cparam_t *ppdNextCustomParam(ppd_coption_t *);

/* Choosing, and which choices conflict. */
void ppdMarkDefaults(ppd_file_t *);
int ppdMarkOption(ppd_file_t *, const char *keyword, const char *choice);
int ppdIsMarked(ppd_file_t *, const char *keyword, const char *choice);
ppd_choice_t *ppdFindMarkedChoice(ppd_file_t *, const char *keyword);
int ppdConflicts(ppd_file_t *);
int ppdInstallableConflict(ppd_file_t *, const char *option, const char *choice);

/* Paper; a null name is the size chosen. */
ppd_size_t *ppdPageSize(ppd_file_t *, const char *name);
float ppdPageWidth(ppd_file_t *, const char *name);
float ppdPageLength(ppd_file_t *, const char *name);
int ppdPageSizeLimits(ppd_file_t *, ppd_size_t *minimum, ppd_size_t *maximum);

/* The code of what is chosen, for a job. */
int ppdCollect(ppd_file_t *, ppd_section_t, ppd_choice_t ***);
int ppdCollect2(ppd_file_t *, ppd_section_t, float order, ppd_choice_t ***);
int ppdEmit(ppd_file_t *, FILE *, ppd_section_t);
int ppdEmitAfterOrder(ppd_file_t *, FILE *, ppd_section_t, int limit, float order);
int ppdEmitFd(ppd_file_t *, int descriptor, ppd_section_t);
char *ppdEmitString(ppd_file_t *, ppd_section_t, float order);
int ppdEmitJCL(ppd_file_t *, FILE *, int job, const char *user, const char *title);
int ppdEmitJCLEnd(ppd_file_t *, FILE *);

__END_DECLS

#endif
