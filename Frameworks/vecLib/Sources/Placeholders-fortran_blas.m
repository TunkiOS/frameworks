// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

int caxpy_(int *n, void *ca, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
int ccopy_(int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
void cdotc_(void *ret_val, int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
void cdotu_(void *ret_val, int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
int cgbmv_(char *trans, int *m, int *n, int *kl, int *ku, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int cgemm_(char *transa, char *transb, int *m, int *n, int *k, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int cgemv_(char *trans, int *m, int *n, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int cgerc_(int *m, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *a, int *lda) { Stop(__func__); }
int cgeru_(int *m, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *a, int *lda) { Stop(__func__); }
int chbmv_(char *uplo, int *n, int *k, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int chemm_(char *side, char *uplo, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int chemv_(char *uplo, int *n, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int cher2_(char *uplo, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *a, int *lda) { Stop(__func__); }
int cher2k_(char *uplo, char *trans, int *n, int *k, void *alpha, void *a, int *lda, void *b, int *ldb, float *beta, void *c__, int *ldc) { Stop(__func__); }
int cher_(char *uplo, int *n, float *alpha, void *x, int *incx, void *a, int *lda) { Stop(__func__); }
int cherk_(char *uplo, char *trans, int *n, int *k, float *alpha, void *a, int *lda, float *beta, void *c__, int *ldc) { Stop(__func__); }
int chpmv_(char *uplo, int *n, void *alpha, void *ap, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int chpr2_(char *uplo, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *ap) { Stop(__func__); }
int chpr_(char *uplo, int *n, float *alpha, void *x, int *incx, void *ap) { Stop(__func__); }
int crotg_(void *ca, void *cb, float *c, void *cs) { Stop(__func__); }
int cscal_(int *n, void *ca, void *cx, int *incx) { Stop(__func__); }
int csrot_(int *n, void *cx, int *incx, void *cy, int *incy, float *c, float *s) { Stop(__func__); }
int csscal_(int *n, float *sa, void *cx, int *incx) { Stop(__func__); }
int cswap_(int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
int csymm_(char *side, char *uplo, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int csyr2k_(char *uplo, char *trans, int *n, int *k, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int csyrk_(char *uplo, char *trans, int *n, int *k, void *alpha, void *a, int *lda, void *beta, void *c__, int *ldc) { Stop(__func__); }
int ctbmv_(char *uplo, char *trans, char *diag, int *n, int *k, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
int ctbsv_(char *uplo, char *trans, char *diag, int *n, int *k, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
int ctpmv_(char *uplo, char *trans, char *diag, int *n, void *ap, void *x, int *incx) { Stop(__func__); }
int ctpsv_(char *uplo, char *trans, char *diag, int *n, void *ap, void *x, int *incx) { Stop(__func__); }
int ctrmm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb) { Stop(__func__); }
int ctrmv_(char *uplo, char *trans, char *diag, int *n, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
int ctrsm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb) { Stop(__func__); }
int ctrsv_(char *uplo, char *trans, char *diag, int *n, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
double dasum_(int *n, double *dx, int *incx) { Stop(__func__); }
int daxpy_(int *n, double *da, double *dx, int *incx, double *dy, int *incy) { Stop(__func__); }
int dcopy_(int *n, double *dx, int *incx, double *dy, int *incy) { Stop(__func__); }
double ddot_(int *n, double *dx, int *incx, double *dy, int *incy) { Stop(__func__); }
int dgbmv_(char *trans, int *m, int *n, int *kl, int *ku, double *alpha, double *a, int *lda, double *x, int *incx, double *beta, double *y, int *incy) { Stop(__func__); }
int dgemm_(char *transa, char *transb, int *m, int *n, int *k, double *alpha, double *a, int *lda, double *b, int *ldb, double *beta, double *c__, int *ldc) { Stop(__func__); }
int dgemv_(char *trans, int *m, int *n, double *alpha, double *a, int *lda, double *x, int *incx, double *beta, double *y, int *incy) { Stop(__func__); }
int dger_(int *m, int *n, double *alpha, double *x, int *incx, double *y, int *incy, double *a, int *lda) { Stop(__func__); }
double dnrm2_(int *n, double *x, int *incx) { Stop(__func__); }
int drot_(int *n, double *dx, int *incx, double *dy, int *incy, double *c, double *s) { Stop(__func__); }
int drotg_(double *da, double *db, double *c, double *s) { Stop(__func__); }
int drotm_(int *n, double *dx, int *incx, double *dy, int *incy, double *dparam) { Stop(__func__); }
int drotmg_(double *dd1, double *dd2, double *dx1, double *dy1, double *dparam) { Stop(__func__); }
int dsbmv_(char *uplo, int *n, int *k, double *alpha, double *a, int *lda, double *x, int *incx, double *beta, double *y, int *incy) { Stop(__func__); }
int dscal_(int *n, double *da, double *dx, int *incx) { Stop(__func__); }
double dsdot_(int *n, float *sx, int *incx, float *sy, int *incy) { Stop(__func__); }
int dspmv_(char *uplo, int *n, double *alpha, double *ap, double *x, int *incx, double *beta, double *y, int *incy) { Stop(__func__); }
int dspr2_(char *uplo, int *n, double *alpha, double *x, int *incx, double *y, int *incy, double *ap) { Stop(__func__); }
int dspr_(char *uplo, int *n, double *alpha, double *x, int *incx, double *ap) { Stop(__func__); }
int dswap_(int *n, double *dx, int *incx, double *dy, int *incy) { Stop(__func__); }
int dsymm_(char *side, char *uplo, int *m, int *n, double *alpha, double *a, int *lda, double *b, int *ldb, double *beta, double *c__, int *ldc) { Stop(__func__); }
int dsymv_(char *uplo, int *n, double *alpha, double *a, int *lda, double *x, int *incx, double *beta, double *y, int *incy) { Stop(__func__); }
int dsyr2_(char *uplo, int *n, double *alpha, double *x, int *incx, double *y, int *incy, double *a, int *lda) { Stop(__func__); }
int dsyr2k_(char *uplo, char *trans, int *n, int *k, double *alpha, double *a, int *lda, double *b, int *ldb, double *beta, double *c__, int *ldc) { Stop(__func__); }
int dsyr_(char *uplo, int *n, double *alpha, double *x, int *incx, double *a, int *lda) { Stop(__func__); }
int dsyrk_(char *uplo, char *trans, int *n, int *k, double *alpha, double *a, int *lda, double *beta, double *c__, int *ldc) { Stop(__func__); }
int dtbmv_(char *uplo, char *trans, char *diag, int *n, int *k, double *a, int *lda, double *x, int *incx) { Stop(__func__); }
int dtbsv_(char *uplo, char *trans, char *diag, int *n, int *k, double *a, int *lda, double *x, int *incx) { Stop(__func__); }
int dtpmv_(char *uplo, char *trans, char *diag, int *n, double *ap, double *x, int *incx) { Stop(__func__); }
int dtpsv_(char *uplo, char *trans, char *diag, int *n, double *ap, double *x, int *incx) { Stop(__func__); }
int dtrmm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, double *alpha, double *a, int *lda, double *b, int *ldb) { Stop(__func__); }
int dtrmv_(char *uplo, char *trans, char *diag, int *n, double *a, int *lda, double *x, int *incx) { Stop(__func__); }
int dtrsm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, double *alpha, double *a, int *lda, double *b, int *ldb) { Stop(__func__); }
int dtrsv_(char *uplo, char *trans, char *diag, int *n, double *a, int *lda, double *x, int *incx) { Stop(__func__); }
double dzasum_(int *n, void *cx, int *incx) { Stop(__func__); }
double dznrm2_(int *n, void *cx, int *incx) { Stop(__func__); }
int icamax_(int *n, void *cx, int *incx) { Stop(__func__); }
int idamax_(int *n, double *dx, int *incx) { Stop(__func__); }
int isamax_(int *n, float *sx, int *incx) { Stop(__func__); }
int izamax_(int *n, void *cx, int *incx) { Stop(__func__); }
double sasum_(int *n, float *sx, int *incx) { Stop(__func__); }
int saxpy_(int *n, float *da, float *sx, int *incx, float *sy, int *incy) { Stop(__func__); }
double scasum_(int *n, void *cx, int *incx) { Stop(__func__); }
double scnrm2_(int *n, void *cx, int *incx) { Stop(__func__); }
int scopy_(int *n, float *sx, int *incx, float *sy, int *incy) { Stop(__func__); }
double sdot_(int *n, float *sx, int *incx, float *sy, int *incy) { Stop(__func__); }
double sdsdot_(int *n, float *sb, float *sx, int *incx, float *sy, int *incy) { Stop(__func__); }
int sgbmv_(char *trans, int *m, int *n, int *kl, int *ku, float *alpha, float *a, int *lda, float *x, int *incx, float *beta, float *y, int *incy) { Stop(__func__); }
int sgemm_(char *transa, char *transb, int *m, int *n, int *k, float *alpha, float *a, int *lda, float *b, int *ldb, float *beta, float *c__, int *ldc) { Stop(__func__); }
int sgemv_(char *trans, int *m, int *n, float *alpha, float *a, int *lda, float *x, int *incx, float *beta, float *y, int *incy) { Stop(__func__); }
int sger_(int *m, int *n, float *alpha, float *x, int *incx, float *y, int *incy, float *a, int *lda) { Stop(__func__); }
double snrm2_(int *n, float *x, int *incx) { Stop(__func__); }
int srot_(int *n, float *sx, int *incx, float *sy, int *incy, float *c, float *s) { Stop(__func__); }
int srotg_(float *sa, float *sb, float *c, float *s) { Stop(__func__); }
int srotm_(int *n, float *sx, int *incx, float *sy, int *incy, float *param) { Stop(__func__); }
int srotmg_(float *sd1, float *sd2, float *sx1, float *sy1, float *param) { Stop(__func__); }
int ssbmv_(char *uplo, int *n, int *k, float *alpha, float *a, int *lda, float *x, int *incx, float *beta, float *y, int *incy) { Stop(__func__); }
int sscal_(int *n, float *sa, float *sx, int *incx) { Stop(__func__); }
int sspmv_(char *uplo, int *n, float *alpha, float *ap, float *x, int *incx, float *beta, float *y, int *incy) { Stop(__func__); }
int sspr2_(char *uplo, int *n, float *alpha, float *x, int *incx, float *y, int *incy, float *ap) { Stop(__func__); }
int sspr_(char *uplo, int *n, float *alpha, float *x, int *incx, float *ap) { Stop(__func__); }
int sswap_(int *n, float *sx, int *incx, float *sy, int *incy) { Stop(__func__); }
int ssymm_(char *side, char *uplo, int *m, int *n, float *alpha, float *a, int *lda, float *b, int *ldb, float *beta, float *c__, int *ldc) { Stop(__func__); }
int ssymv_(char *uplo, int *n, float *alpha, float *a, int *lda, float *x, int *incx, float *beta, float *y, int *incy) { Stop(__func__); }
int ssyr2_(char *uplo, int *n, float *alpha, float *x, int *incx, float *y, int *incy, float *a, int *lda) { Stop(__func__); }
int ssyr2k_(char *uplo, char *trans, int *n, int *k, float *alpha, float *a, int *lda, float *b, int *ldb, float *beta, float *c__, int *ldc) { Stop(__func__); }
int ssyr_(char *uplo, int *n, float *alpha, float *x, int *incx, float *a, int *lda) { Stop(__func__); }
int ssyrk_(char *uplo, char *trans, int *n, int *k, float *alpha, float *a, int *lda, float *beta, float *c__, int *ldc) { Stop(__func__); }
int stbmv_(char *uplo, char *trans, char *diag, int *n, int *k, float *a, int *lda, float *x, int *incx) { Stop(__func__); }
int stbsv_(char *uplo, char *trans, char *diag, int *n, int *k, float *a, int *lda, float *x, int *incx) { Stop(__func__); }
int stpmv_(char *uplo, char *trans, char *diag, int *n, float *ap, float *x, int *incx) { Stop(__func__); }
int stpsv_(char *uplo, char *trans, char *diag, int *n, float *ap, float *x, int *incx) { Stop(__func__); }
int strmm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, float *alpha, float *a, int *lda, float *b, int *ldb) { Stop(__func__); }
int strmv_(char *uplo, char *trans, char *diag, int *n, float *a, int *lda, float *x, int *incx) { Stop(__func__); }
int strsm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, float *alpha, float *a, int *lda, float *b, int *ldb) { Stop(__func__); }
int strsv_(char *uplo, char *trans, char *diag, int *n, float *a, int *lda, float *x, int *incx) { Stop(__func__); }
int xerbla_(char *srname, int *info) { Stop(__func__); }
int zaxpy_(int *n, void *ca, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
int zcopy_(int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
void zdotc_(void *ret_val, int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
void zdotu_(void *ret_val, int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
int zdrot_(int *n, void *cx, int *incx, void *cy, int *incy, double *c, double *s) { Stop(__func__); }
int zdscal_(int *n, double *sa, void *cx, int *incx) { Stop(__func__); }
int zgbmv_(char *trans, int *m, int *n, int *kl, int *ku, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int zgemm_(char *transa, char *transb, int *m, int *n, int *k, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int zgemv_(char *trans, int *m, int *n, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int zgerc_(int *m, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *a, int *lda) { Stop(__func__); }
int zgeru_(int *m, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *a, int *lda) { Stop(__func__); }
int zhbmv_(char *uplo, int *n, int *k, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int zhemm_(char *side, char *uplo, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int zhemv_(char *uplo, int *n, void *alpha, void *a, int *lda, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int zher2_(char *uplo, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *a, int *lda) { Stop(__func__); }
int zher2k_(char *uplo, char *trans, int *n, int *k, void *alpha, void *a, int *lda, void *b, int *ldb, double *beta, void *c__, int *ldc) { Stop(__func__); }
int zher_(char *uplo, int *n, double *alpha, void *x, int *incx, void *a, int *lda) { Stop(__func__); }
int zherk_(char *uplo, char *trans, int *n, int *k, double *alpha, void *a, int *lda, double *beta, void *c__, int *ldc) { Stop(__func__); }
int zhpmv_(char *uplo, int *n, void *alpha, void *ap, void *x, int *incx, void *beta, void *y, int *incy) { Stop(__func__); }
int zhpr2_(char *uplo, int *n, void *alpha, void *x, int *incx, void *y, int *incy, void *ap) { Stop(__func__); }
int zhpr_(char *uplo, int *n, double *alpha, void *x, int *incx, void *ap) { Stop(__func__); }
int zrotg_(void *ca, void *cb, double *c, void *cs) { Stop(__func__); }
int zscal_(int *n, void *ca, void *cx, int *incx) { Stop(__func__); }
int zswap_(int *n, void *cx, int *incx, void *cy, int *incy) { Stop(__func__); }
int zsymm_(char *side, char *uplo, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int zsyr2k_(char *uplo, char *trans, int *n, int *k, void *alpha, void *a, int *lda, void *b, int *ldb, void *beta, void *c__, int *ldc) { Stop(__func__); }
int zsyrk_(char *uplo, char *trans, int *n, int *k, void *alpha, void *a, int *lda, void *beta, void *c__, int *ldc) { Stop(__func__); }
int ztbmv_(char *uplo, char *trans, char *diag, int *n, int *k, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
int ztbsv_(char *uplo, char *trans, char *diag, int *n, int *k, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
int ztpmv_(char *uplo, char *trans, char *diag, int *n, void *ap, void *x, int *incx) { Stop(__func__); }
int ztpsv_(char *uplo, char *trans, char *diag, int *n, void *ap, void *x, int *incx) { Stop(__func__); }
int ztrmm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb) { Stop(__func__); }
int ztrmv_(char *uplo, char *trans, char *diag, int *n, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
int ztrsm_(char *side, char *uplo, char *transa, char *diag, int *m, int *n, void *alpha, void *a, int *lda, void *b, int *ldb) { Stop(__func__); }
int ztrsv_(char *uplo, char *trans, char *diag, int *n, void *a, int *lda, void *x, int *incx) { Stop(__func__); }
