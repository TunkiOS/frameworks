// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

sparse_status sparse_commit(void *A) { Stop(__func__); }
double sparse_elementwise_norm_double(sparse_matrix_double A, sparse_norm norm) { Stop(__func__); }
double sparse_elementwise_norm_double_complex(sparse_matrix_double_complex A, sparse_norm norm) { Stop(__func__); }
float sparse_elementwise_norm_float(sparse_matrix_float A, sparse_norm norm) { Stop(__func__); }
float sparse_elementwise_norm_float_complex(sparse_matrix_float_complex A, sparse_norm norm) { Stop(__func__); }
sparse_status sparse_extract_block_double(sparse_matrix_double A, sparse_index bi, sparse_index bj, sparse_dimension row_stride, sparse_dimension col_stride, double *restrict val) { Stop(__func__); }
sparse_status sparse_extract_block_double_complex(sparse_matrix_double_complex A, sparse_index bi, sparse_index bj, sparse_dimension row_stride, sparse_dimension col_stride, _Complex double *restrict val) { Stop(__func__); }
sparse_status sparse_extract_block_float(sparse_matrix_float A, sparse_index bi, sparse_index bj, sparse_dimension row_stride, sparse_dimension col_stride, float *restrict val) { Stop(__func__); }
sparse_status sparse_extract_block_float_complex(sparse_matrix_float_complex A, sparse_index bi, sparse_index bj, sparse_dimension row_stride, sparse_dimension col_stride, _Complex float *restrict val) { Stop(__func__); }
sparse_status sparse_extract_sparse_column_double(sparse_matrix_double A, sparse_index column, sparse_index row_start, sparse_index *row_end, sparse_dimension nz, double *restrict val, sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_extract_sparse_column_double_complex(sparse_matrix_double_complex A, sparse_index column, sparse_index row_start, sparse_index *row_end, sparse_dimension nz, _Complex double *restrict val, sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_extract_sparse_column_float(sparse_matrix_float A, sparse_index column, sparse_index row_start, sparse_index *row_end, sparse_dimension nz, float *restrict val, sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_extract_sparse_column_float_complex(sparse_matrix_float_complex A, sparse_index column, sparse_index row_start, sparse_index *row_end, sparse_dimension nz, _Complex float *restrict val, sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_extract_sparse_row_double(sparse_matrix_double A, sparse_index row, sparse_index column_start, sparse_index *column_end, sparse_dimension nz, double *restrict val, sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_extract_sparse_row_double_complex(sparse_matrix_double_complex A, sparse_index row, sparse_index column_start, sparse_index *column_end, sparse_dimension nz, _Complex double *restrict val, sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_extract_sparse_row_float(sparse_matrix_float A, sparse_index row, sparse_index column_start, sparse_index *column_end, sparse_dimension nz, float *restrict val, sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_extract_sparse_row_float_complex(sparse_matrix_float_complex A, sparse_index row, sparse_index column_start, sparse_index *column_end, sparse_dimension nz, _Complex float *restrict val, sparse_index *restrict jndx) { Stop(__func__); }
long sparse_get_block_dimension_for_col(void *A, sparse_index j) { Stop(__func__); }
long sparse_get_block_dimension_for_row(void *A, sparse_index i) { Stop(__func__); }
long sparse_get_matrix_nonzero_count(void *A) { Stop(__func__); }
long sparse_get_matrix_nonzero_count_for_column(void *A, sparse_index j) { Stop(__func__); }
long sparse_get_matrix_nonzero_count_for_row(void *A, sparse_index i) { Stop(__func__); }
sparse_dimension sparse_get_matrix_number_of_columns(void *A) { Stop(__func__); }
sparse_dimension sparse_get_matrix_number_of_rows(void *A) { Stop(__func__); }
long sparse_get_matrix_property(void *A, sparse_matrix_property pname) { Stop(__func__); }
long sparse_get_vector_nonzero_count_double(sparse_dimension N, const double *restrict x, sparse_stride incx) { Stop(__func__); }
long sparse_get_vector_nonzero_count_double_complex(sparse_dimension N, const _Complex double *restrict x, sparse_stride incx) { Stop(__func__); }
long sparse_get_vector_nonzero_count_float(sparse_dimension N, const float *restrict x, sparse_stride incx) { Stop(__func__); }
long sparse_get_vector_nonzero_count_float_complex(sparse_dimension N, const _Complex float *restrict x, sparse_stride incx) { Stop(__func__); }
double sparse_inner_product_dense_double(sparse_dimension nz, const double *restrict x, const sparse_index *restrict indx, const double *restrict y, sparse_stride incy) { Stop(__func__); }
_Complex double sparse_inner_product_dense_double_complex(sparse_dimension nz, const _Complex double *restrict x, const sparse_index *restrict indx, const _Complex double *restrict y, sparse_stride incy) { Stop(__func__); }
float sparse_inner_product_dense_float(sparse_dimension nz, const float *restrict x, const sparse_index *restrict indx, const float *restrict y, sparse_stride incy) { Stop(__func__); }
_Complex float sparse_inner_product_dense_float_complex(sparse_dimension nz, const _Complex float *restrict x, const sparse_index *restrict indx, const _Complex float *restrict y, sparse_stride incy) { Stop(__func__); }
double sparse_inner_product_sparse_double(sparse_dimension nzx, sparse_dimension nzy, const double *restrict x, const sparse_index *restrict indx, const double *restrict y, const sparse_index *restrict indy) { Stop(__func__); }
_Complex double sparse_inner_product_sparse_double_complex(sparse_dimension nzx, sparse_dimension nzy, const _Complex double *restrict x, const sparse_index *restrict indx, const _Complex double *restrict y, const sparse_index *restrict indy) { Stop(__func__); }
float sparse_inner_product_sparse_float(sparse_dimension nzx, sparse_dimension nzy, const float *restrict x, const sparse_index *restrict indx, const float *restrict y, const sparse_index *restrict indy) { Stop(__func__); }
_Complex float sparse_inner_product_sparse_float_complex(sparse_dimension nzx, sparse_dimension nzy, const _Complex float *restrict x, const sparse_index *restrict indx, const _Complex float *restrict y, const sparse_index *restrict indy) { Stop(__func__); }
sparse_status sparse_insert_block_double(sparse_matrix_double A, const double *restrict val, sparse_dimension row_stride, sparse_dimension col_stride, sparse_index bi, sparse_index bj) { Stop(__func__); }
sparse_status sparse_insert_block_double_complex(sparse_matrix_double_complex A, const _Complex double *restrict val, sparse_dimension row_stride, sparse_dimension col_stride, sparse_index bi, sparse_index bj) { Stop(__func__); }
sparse_status sparse_insert_block_float(sparse_matrix_float A, const float *restrict val, sparse_dimension row_stride, sparse_dimension col_stride, sparse_index bi, sparse_index bj) { Stop(__func__); }
sparse_status sparse_insert_block_float_complex(sparse_matrix_float_complex A, const _Complex float *restrict val, sparse_dimension row_stride, sparse_dimension col_stride, sparse_index bi, sparse_index bj) { Stop(__func__); }
sparse_status sparse_insert_col_double(sparse_matrix_double A, sparse_index j, sparse_dimension nz, const double *restrict val, const sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_insert_col_double_complex(sparse_matrix_double_complex A, sparse_index j, sparse_dimension nz, const _Complex double *restrict val, const sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_insert_col_float(sparse_matrix_float A, sparse_index j, sparse_dimension nz, const float *restrict val, const sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_insert_col_float_complex(sparse_matrix_float_complex A, sparse_index j, sparse_dimension nz, const _Complex float *restrict val, const sparse_index *restrict indx) { Stop(__func__); }
sparse_status sparse_insert_entries_double(sparse_matrix_double A, sparse_dimension N, const double *restrict val, const sparse_index *restrict indx, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_entries_double_complex(sparse_matrix_double_complex A, sparse_dimension N, const _Complex double *restrict val, const sparse_index *restrict indx, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_entries_float(sparse_matrix_float A, sparse_dimension N, const float *restrict val, const sparse_index *restrict indx, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_entries_float_complex(sparse_matrix_float_complex A, sparse_dimension N, const _Complex float *restrict val, const sparse_index *restrict indx, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_entry_double(sparse_matrix_double A, double val, sparse_index i, sparse_index j) { Stop(__func__); }
sparse_status sparse_insert_entry_double_complex(sparse_matrix_double_complex A, _Complex double val, sparse_index i, sparse_index j) { Stop(__func__); }
sparse_status sparse_insert_entry_float(sparse_matrix_float A, float val, sparse_index i, sparse_index j) { Stop(__func__); }
sparse_status sparse_insert_entry_float_complex(sparse_matrix_float_complex A, _Complex float val, sparse_index i, sparse_index j) { Stop(__func__); }
sparse_status sparse_insert_row_double(sparse_matrix_double A, sparse_index i, sparse_dimension nz, const double *restrict val, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_row_double_complex(sparse_matrix_double_complex A, sparse_index i, sparse_dimension nz, const _Complex double *restrict val, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_row_float(sparse_matrix_float A, sparse_index i, sparse_dimension nz, const float *restrict val, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_status sparse_insert_row_float_complex(sparse_matrix_float_complex A, sparse_index i, sparse_dimension nz, const _Complex float *restrict val, const sparse_index *restrict jndx) { Stop(__func__); }
sparse_matrix_double sparse_matrix_block_create_double(sparse_dimension Mb, sparse_dimension Nb, sparse_dimension k, sparse_dimension l) { Stop(__func__); }
sparse_matrix_double_complex sparse_matrix_block_create_double_complex(sparse_dimension Mb, sparse_dimension Nb, sparse_dimension k, sparse_dimension l) { Stop(__func__); }
sparse_matrix_float sparse_matrix_block_create_float(sparse_dimension Mb, sparse_dimension Nb, sparse_dimension k, sparse_dimension l) { Stop(__func__); }
sparse_matrix_float_complex sparse_matrix_block_create_float_complex(sparse_dimension Mb, sparse_dimension Nb, sparse_dimension k, sparse_dimension l) { Stop(__func__); }
sparse_matrix_double sparse_matrix_create_double(sparse_dimension M, sparse_dimension N) { Stop(__func__); }
sparse_matrix_double_complex sparse_matrix_create_double_complex(sparse_dimension M, sparse_dimension N) { Stop(__func__); }
sparse_matrix_float sparse_matrix_create_float(sparse_dimension M, sparse_dimension N) { Stop(__func__); }
sparse_matrix_float_complex sparse_matrix_create_float_complex(sparse_dimension M, sparse_dimension N) { Stop(__func__); }
sparse_status sparse_matrix_destroy(void *A) { Stop(__func__); }
sparse_status sparse_matrix_product_dense_double(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, sparse_dimension n, double alpha, sparse_matrix_double A, const double *restrict B, sparse_dimension ldb, double *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_dense_double_complex(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, sparse_dimension n, _Complex double alpha, sparse_matrix_double_complex A, const _Complex double *restrict B, sparse_dimension ldb, _Complex double *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_dense_float(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, sparse_dimension n, float alpha, sparse_matrix_float A, const float *restrict B, sparse_dimension ldb, float *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_dense_float_complex(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, sparse_dimension n, _Complex float alpha, sparse_matrix_float_complex A, const _Complex float *restrict B, sparse_dimension ldb, _Complex float *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_sparse_double(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, double alpha, sparse_matrix_double A, sparse_matrix_double B, double *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_sparse_double_complex(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, _Complex double alpha, sparse_matrix_double_complex A, sparse_matrix_double_complex B, _Complex double *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_sparse_float(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, float alpha, sparse_matrix_float A, sparse_matrix_float B, float *restrict C, sparse_dimension ldc) { Stop(__func__); }
sparse_status sparse_matrix_product_sparse_float_complex(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transa, _Complex float alpha, sparse_matrix_float_complex A, sparse_matrix_float_complex B, _Complex float *restrict C, sparse_dimension ldc) { Stop(__func__); }
double sparse_matrix_trace_double(sparse_matrix_double A, sparse_index offset) { Stop(__func__); }
_Complex double sparse_matrix_trace_double_complex(sparse_matrix_double_complex A, sparse_index offset) { Stop(__func__); }
float sparse_matrix_trace_float(sparse_matrix_float A, sparse_index offset) { Stop(__func__); }
_Complex float sparse_matrix_trace_float_complex(sparse_matrix_float_complex A, sparse_index offset) { Stop(__func__); }
sparse_status sparse_matrix_triangular_solve_dense_double(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transt, sparse_dimension nrhs, double alpha, sparse_matrix_double T, double *restrict B, sparse_dimension ldb) { Stop(__func__); }
sparse_status sparse_matrix_triangular_solve_dense_double_complex(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transt, sparse_dimension nrhs, _Complex double alpha, sparse_matrix_double_complex T, _Complex double *restrict B, sparse_dimension ldb) { Stop(__func__); }
sparse_status sparse_matrix_triangular_solve_dense_float(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transt, sparse_dimension nrhs, float alpha, sparse_matrix_float T, float *restrict B, sparse_dimension ldb) { Stop(__func__); }
sparse_status sparse_matrix_triangular_solve_dense_float_complex(enum CBLAS_ORDER order, enum CBLAS_TRANSPOSE transt, sparse_dimension nrhs, _Complex float alpha, sparse_matrix_float_complex T, _Complex float *restrict B, sparse_dimension ldb) { Stop(__func__); }
sparse_matrix_double sparse_matrix_variable_block_create_double(sparse_dimension Mb, sparse_dimension Nb, const sparse_dimension *K, const sparse_dimension *L) { Stop(__func__); }
sparse_matrix_double_complex sparse_matrix_variable_block_create_double_complex(sparse_dimension Mb, sparse_dimension Nb, const sparse_dimension *K, const sparse_dimension *L) { Stop(__func__); }
sparse_matrix_float sparse_matrix_variable_block_create_float(sparse_dimension Mb, sparse_dimension Nb, const sparse_dimension *K, const sparse_dimension *L) { Stop(__func__); }
sparse_matrix_float_complex sparse_matrix_variable_block_create_float_complex(sparse_dimension Mb, sparse_dimension Nb, const sparse_dimension *K, const sparse_dimension *L) { Stop(__func__); }
sparse_status sparse_matrix_vector_product_dense_double(enum CBLAS_TRANSPOSE transa, double alpha, sparse_matrix_double A, const double *restrict x, sparse_stride incx, double *restrict y, sparse_stride incy) { Stop(__func__); }
sparse_status sparse_matrix_vector_product_dense_double_complex(enum CBLAS_TRANSPOSE transa, _Complex double alpha, sparse_matrix_double_complex A, const _Complex double *restrict x, sparse_stride incx, _Complex double *restrict y, sparse_stride incy) { Stop(__func__); }
sparse_status sparse_matrix_vector_product_dense_float(enum CBLAS_TRANSPOSE transa, float alpha, sparse_matrix_float A, const float *restrict x, sparse_stride incx, float *restrict y, sparse_stride incy) { Stop(__func__); }
sparse_status sparse_matrix_vector_product_dense_float_complex(enum CBLAS_TRANSPOSE transa, _Complex float alpha, sparse_matrix_float_complex A, const _Complex float *restrict x, sparse_stride incx, _Complex float *restrict y, sparse_stride incy) { Stop(__func__); }
double sparse_operator_norm_double(sparse_matrix_double A, sparse_norm norm) { Stop(__func__); }
double sparse_operator_norm_double_complex(sparse_matrix_double_complex A, sparse_norm norm) { Stop(__func__); }
float sparse_operator_norm_float(sparse_matrix_float A, sparse_norm norm) { Stop(__func__); }
float sparse_operator_norm_float_complex(sparse_matrix_float_complex A, sparse_norm norm) { Stop(__func__); }
sparse_status sparse_outer_product_dense_double(sparse_dimension M, sparse_dimension N, sparse_dimension nz, double alpha, const double *restrict x, sparse_stride incx, const double *restrict y, const sparse_index *restrict indy, sparse_matrix_double *restrict C) { Stop(__func__); }
sparse_status sparse_outer_product_dense_double_complex(sparse_dimension M, sparse_dimension N, sparse_dimension nz, _Complex double alpha, const _Complex double *restrict x, sparse_stride incx, const _Complex double *restrict y, const sparse_index *restrict indy, sparse_matrix_double_complex *restrict C) { Stop(__func__); }
sparse_status sparse_outer_product_dense_float(sparse_dimension M, sparse_dimension N, sparse_dimension nz, float alpha, const float *restrict x, sparse_stride incx, const float *restrict y, const sparse_index *restrict indy, sparse_matrix_float *restrict C) { Stop(__func__); }
sparse_status sparse_outer_product_dense_float_complex(sparse_dimension M, sparse_dimension N, sparse_dimension nz, _Complex float alpha, const _Complex float *restrict x, sparse_stride incx, const _Complex float *restrict y, const sparse_index *restrict indy, sparse_matrix_float_complex *restrict C) { Stop(__func__); }
long sparse_pack_vector_double(sparse_dimension N, sparse_dimension nz, const double *restrict x, sparse_stride incx, double *restrict y, sparse_index *restrict indy) { Stop(__func__); }
long sparse_pack_vector_double_complex(sparse_dimension N, sparse_dimension nz, const _Complex double *restrict x, sparse_stride incx, _Complex double *restrict y, sparse_index *restrict indy) { Stop(__func__); }
long sparse_pack_vector_float(sparse_dimension N, sparse_dimension nz, const float *restrict x, sparse_stride incx, float *restrict y, sparse_index *restrict indy) { Stop(__func__); }
long sparse_pack_vector_float_complex(sparse_dimension N, sparse_dimension nz, const _Complex float *restrict x, sparse_stride incx, _Complex float *restrict y, sparse_index *restrict indy) { Stop(__func__); }
sparse_status sparse_permute_cols_double(sparse_matrix_double A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_cols_double_complex(sparse_matrix_double_complex A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_cols_float(sparse_matrix_float A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_cols_float_complex(sparse_matrix_float_complex A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_rows_double(sparse_matrix_double A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_rows_double_complex(sparse_matrix_double_complex A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_rows_float(sparse_matrix_float A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_permute_rows_float_complex(sparse_matrix_float_complex A, const sparse_index *restrict perm) { Stop(__func__); }
sparse_status sparse_set_matrix_property(void *A, sparse_matrix_property pname) { Stop(__func__); }
void sparse_unpack_vector_double(sparse_dimension N, sparse_dimension nz, bool zero, const double *restrict x, const sparse_index *restrict indx, double *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_unpack_vector_double_complex(sparse_dimension N, sparse_dimension nz, bool zero, const _Complex double *restrict x, const sparse_index *restrict indx, _Complex double *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_unpack_vector_float(sparse_dimension N, sparse_dimension nz, bool zero, const float *restrict x, const sparse_index *restrict indx, float *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_unpack_vector_float_complex(sparse_dimension N, sparse_dimension nz, bool zero, const _Complex float *restrict x, const sparse_index *restrict indx, _Complex float *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_vector_add_with_scale_dense_double(sparse_dimension nz, double alpha, const double *restrict x, const sparse_index *restrict indx, double *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_vector_add_with_scale_dense_double_complex(sparse_dimension nz, _Complex double alpha, const _Complex double *restrict x, const sparse_index *restrict indx, _Complex double *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_vector_add_with_scale_dense_float(sparse_dimension nz, float alpha, const float *restrict x, const sparse_index *restrict indx, float *restrict y, sparse_stride incy) { Stop(__func__); }
void sparse_vector_add_with_scale_dense_float_complex(sparse_dimension nz, _Complex float alpha, const _Complex float *restrict x, const sparse_index *restrict indx, _Complex float *restrict y, sparse_stride incy) { Stop(__func__); }
double sparse_vector_norm_double(sparse_dimension nz, const double *restrict x, const sparse_index *restrict indx, sparse_norm norm) { Stop(__func__); }
double sparse_vector_norm_double_complex(sparse_dimension nz, const _Complex double *restrict x, const sparse_index *restrict indx, sparse_norm norm) { Stop(__func__); }
float sparse_vector_norm_float(sparse_dimension nz, const float *restrict x, const sparse_index *restrict indx, sparse_norm norm) { Stop(__func__); }
float sparse_vector_norm_float_complex(sparse_dimension nz, const _Complex float *restrict x, const sparse_index *restrict indx, sparse_norm norm) { Stop(__func__); }
sparse_status sparse_vector_triangular_solve_dense_double(enum CBLAS_TRANSPOSE transt, double alpha, sparse_matrix_double T, double *restrict x, sparse_stride incx) { Stop(__func__); }
sparse_status sparse_vector_triangular_solve_dense_double_complex(enum CBLAS_TRANSPOSE transt, _Complex double alpha, sparse_matrix_double_complex T, _Complex double *restrict x, sparse_stride incx) { Stop(__func__); }
sparse_status sparse_vector_triangular_solve_dense_float(enum CBLAS_TRANSPOSE transt, float alpha, sparse_matrix_float T, float *restrict x, sparse_stride incx) { Stop(__func__); }
sparse_status sparse_vector_triangular_solve_dense_float_complex(enum CBLAS_TRANSPOSE transt, _Complex float alpha, sparse_matrix_float_complex T, _Complex float *restrict x, sparse_stride incx) { Stop(__func__); }
