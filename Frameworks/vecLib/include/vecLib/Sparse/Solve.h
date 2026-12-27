#pragma once
#include <os/availability.h>
#include <limits.h>
#include <stdint.h>
#include <stdbool.h>
#include <stdlib.h>
#include <vecLib/cblas.h>
// Accelerate is made of this module, so building it can't import that one.
#if !__building_module(vecLib)
#include <Accelerate/Accelerate.h>
#endif
#include <os/availability.h>

typedef _Complex float __SPARSE_float_complex;
typedef _Complex double __SPARSE_double_complex;
#ifdef __OBJC__

typedef enum : unsigned int {
    SparseOrdinary API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseTriangular API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseUnitTriangular API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseSymmetric API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseHermitian API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) = 7
} SparseKind_t;
#else
typedef unsigned int SparseKind_t;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

enum {
    SparseOrdinary API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseTriangular API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseUnitTriangular API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseSymmetric API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseHermitian API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) = 7
};
#else

typedef enum __attribute__((enum_extensibility(closed))) : unsigned char {
    SparseUpperTriangle API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseLowerTriangle API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1
} SparseTriangle_t;
#endif
#ifndef __OBJC__
typedef unsigned char SparseTriangle_t;

enum __attribute__((enum_extensibility(closed))) SparseTriangle {
    SparseUpperTriangle API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseLowerTriangle API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1
};
#endif

typedef struct {
    bool transpose : 1;
    SparseTriangle_t triangle : 1;
    SparseKind_t kind : 2;
    unsigned int _reserved : 11;
    bool _allocatedBySparse : 1;
} SparseAttributes_t;

typedef struct {
    bool transpose : 1;
    SparseTriangle_t triangle : 1;
    SparseKind_t kind : 3;
    bool conjugate_transpose : 1;
    unsigned int _reserved : 9;
    bool _allocatedBySparse : 1;
} SparseAttributesComplex_t;

typedef struct {
    int rowCount;
    int columnCount;
    long * _Nonnull columnStarts;
    int * _Nonnull rowIndices;
    SparseAttributes_t attributes;
    uint8_t blockSize;
} SparseMatrixStructure;

typedef struct {
    int rowCount;
    int columnCount;
    long * _Nonnull columnStarts;
    int * _Nonnull rowIndices;
    SparseAttributesComplex_t attributes;
    uint8_t blockSize;
} SparseMatrixStructureComplex;

typedef struct {
    SparseMatrixStructure structure;
    double * _Nonnull data;
} SparseMatrix_Double;

typedef struct {
    SparseMatrixStructure structure;
    float * _Nonnull data;
} SparseMatrix_Float;

typedef struct {
    SparseMatrixStructureComplex structure;
    __SPARSE_double_complex * _Nonnull data;
} SparseMatrix_Complex_Double;

typedef struct {
    SparseMatrixStructureComplex structure;
    __SPARSE_float_complex * _Nonnull data;
} SparseMatrix_Complex_Float;

typedef struct {
    int count;
    double * _Nonnull data;
} DenseVector_Double;

typedef struct {
    int count;
    float * _Nonnull data;
} DenseVector_Float;

typedef struct {
    int count;
    __SPARSE_double_complex * _Nonnull data;
} DenseVector_Complex_Double;

typedef struct {
    int count;
    __SPARSE_float_complex * _Nonnull data;
} DenseVector_Complex_Float;

typedef struct {
    int rowCount;
    int columnCount;
    int columnStride;
    SparseAttributes_t attributes;
    double * _Nonnull data;
} DenseMatrix_Double;

typedef struct {
    int rowCount;
    int columnCount;
    int columnStride;
    SparseAttributes_t attributes;
    float * _Nonnull data;
} DenseMatrix_Float;

typedef struct {
    int rowCount;
    int columnCount;
    int columnStride;
    SparseAttributesComplex_t attributes;
    __SPARSE_double_complex * _Nonnull data;
} DenseMatrix_Complex_Double;

typedef struct {
    int rowCount;
    int columnCount;
    int columnStride;
    SparseAttributesComplex_t attributes;
    __SPARSE_float_complex * _Nonnull data;
} DenseMatrix_Complex_Float;
#ifdef __OBJC__

typedef enum : int {
    SparseStatusOK = 0,
    SparseFactorizationFailed = -1,
    SparseMatrixIsSingular = -2,
    SparseInternalError = -3,
    SparseParameterError = -4,
    SparseStatusReleased = -2147483647
} SparseStatus_t;
#else
typedef int SparseStatus_t;

enum {
    SparseStatusOK = 0,
    SparseFactorizationFailed = -1,
    SparseMatrixIsSingular = -2,
    SparseInternalError = -3,
    SparseParameterError = -4,
    SparseStatusReleased = -2147483647
};
#endif
#ifdef __OBJC__

typedef enum : uint8_t {
    SparseFactorizationCholesky API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseFactorizationLDLT API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseFactorizationLDLTUnpivoted API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseFactorizationLDLTSBK API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseFactorizationLDLTTPP API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 4,
    SparseFactorizationQR API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 40,
    SparseFactorizationCholeskyAtA API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 41,
    SparseFactorizationLU API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 80,
    SparseFactorizationLUUnpivoted API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 81,
    SparseFactorizationLUSPP API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 82,
    SparseFactorizationLUTPP API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 83
} SparseFactorization_t;
#else
typedef uint8_t SparseFactorization_t;

enum {
    SparseFactorizationCholesky API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseFactorizationLDLT API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseFactorizationLDLTUnpivoted API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseFactorizationLDLTSBK API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseFactorizationLDLTTPP API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 4,
    SparseFactorizationQR API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 40,
    SparseFactorizationCholeskyAtA API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 41,
    SparseFactorizationLU API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 80,
    SparseFactorizationLUUnpivoted API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 81,
    SparseFactorizationLUSPP API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 82,
    SparseFactorizationLUTPP API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 83
};
#endif
#ifdef __OBJC__

typedef enum : uint32_t {
    SparseDefaultControl = 0
} SparseControl_t;
#else
typedef uint32_t SparseControl_t;

enum {
    SparseDefaultControl = 0
};
#endif
#ifdef __OBJC__

typedef enum : uint8_t {
    SparseOrderDefault API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseOrderUser API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseOrderAMD API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseOrderMetis API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseOrderCOLAMD API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 4,
    SparseOrderMTMetis API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) = 5
} SparseOrder_t;
#else
typedef uint8_t SparseOrder_t;

enum {
    SparseOrderDefault API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseOrderUser API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseOrderAMD API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseOrderMetis API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseOrderCOLAMD API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 4,
    SparseOrderMTMetis API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) = 5
};
#endif
#ifdef __OBJC__

typedef enum : uint8_t {
    SparseScalingDefault API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseScalingUser API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseScalingEquilibriationInf API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseScalingHungarianScalingOnly API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) = 3,
    SparseScalingHungarianScalingAndOrdering API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) = 4
} SparseScaling_t;
#else
typedef uint8_t SparseScaling_t;

enum {
    SparseScalingDefault API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseScalingUser API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseScalingEquilibriationInf API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseScalingHungarianScalingOnly API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) = 3,
    SparseScalingHungarianScalingAndOrdering API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0)) = 4
};
#endif

typedef struct {
    SparseControl_t control;
    SparseOrder_t orderMethod;
    int * _Nullable order;
    int * _Nullable ignoreRowsAndColumns;
    void * _Nullable (* _Nonnull malloc)(size_t);
    void (* _Nonnull free)(void * _Nullable);
    void (* _Nullable reportError)(const char * _Nonnull);
} SparseSymbolicFactorOptions;

typedef struct {
    SparseControl_t control;
    SparseScaling_t scalingMethod;
    void * _Nullable scaling;
    double pivotTolerance;
    double zeroTolerance;
} SparseNumericFactorOptions;

typedef struct {
    SparseStatus_t status;
    int rowCount;
    int columnCount;
    SparseAttributes_t attributes;
    uint8_t blockSize;
    SparseFactorization_t type;
    void * _Nullable factorization;
    size_t workspaceSize_Float;
    size_t workspaceSize_Double;
    size_t factorSize_Float;
    size_t factorSize_Double;
} SparseOpaqueSymbolicFactorization;

typedef struct {
    SparseStatus_t status;
    SparseAttributes_t attributes;
    SparseOpaqueSymbolicFactorization symbolicFactorization;
    bool userFactorStorage;
    void * _Nullable numericFactorization;
    size_t solveWorkspaceRequiredStatic;
    size_t solveWorkspaceRequiredPerRHS;
} SparseOpaqueFactorization_Double;

typedef struct {
    SparseStatus_t status;
    SparseAttributes_t attributes;
    SparseOpaqueSymbolicFactorization symbolicFactorization;
    bool userFactorStorage;
    void * _Nullable numericFactorization;
    size_t solveWorkspaceRequiredStatic;
    size_t solveWorkspaceRequiredPerRHS;
} SparseOpaqueFactorization_Float;

typedef struct {
    SparseStatus_t status;
    SparseAttributesComplex_t attributes;
    SparseOpaqueSymbolicFactorization symbolicFactorization;
    bool userFactorStorage;
    void * _Nullable numericFactorization;
    size_t solveWorkspaceRequiredStatic;
    size_t solveWorkspaceRequiredPerRHS;
} SparseOpaqueFactorization_Complex_Double;

typedef struct {
    SparseStatus_t status;
    SparseAttributesComplex_t attributes;
    SparseOpaqueSymbolicFactorization symbolicFactorization;
    bool userFactorStorage;
    void * _Nullable numericFactorization;
    size_t solveWorkspaceRequiredStatic;
    size_t solveWorkspaceRequiredPerRHS;
} SparseOpaqueFactorization_Complex_Float;
#ifdef __OBJC__

typedef enum : uint8_t {
    SparseSubfactorInvalid API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseSubfactorP API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseSubfactorS API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseSubfactorL API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseSubfactorD API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 4,
    SparseSubfactorPLPS API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 5,
    SparseSubfactorQ API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 6,
    SparseSubfactorR API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 7,
    SparseSubfactorRP API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 8,
    SparseSubfactorSr API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 9,
    SparseSubfactorSc API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 10
} SparseSubfactor_t;
#else
typedef uint8_t SparseSubfactor_t;

enum {
    SparseSubfactorInvalid API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 0,
    SparseSubfactorP API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 1,
    SparseSubfactorS API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 2,
    SparseSubfactorL API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 3,
    SparseSubfactorD API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 4,
    SparseSubfactorPLPS API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 5,
    SparseSubfactorQ API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 6,
    SparseSubfactorR API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 7,
    SparseSubfactorRP API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) = 8,
    SparseSubfactorSr API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 9,
    SparseSubfactorSc API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 10
};
#endif

typedef struct {
    SparseAttributes_t attributes;
    SparseSubfactor_t contents;
    SparseOpaqueFactorization_Double factor;
    size_t workspaceRequiredStatic;
    size_t workspaceRequiredPerRHS;
} SparseOpaqueSubfactor_Double;

typedef struct {
    SparseAttributes_t attributes;
    SparseSubfactor_t contents;
    SparseOpaqueFactorization_Float factor;
    size_t workspaceRequiredStatic;
    size_t workspaceRequiredPerRHS;
} SparseOpaqueSubfactor_Float;

typedef struct {
    SparseAttributesComplex_t attributes;
    SparseSubfactor_t contents;
    SparseOpaqueFactorization_Complex_Double factor;
    size_t workspaceRequiredStatic;
    size_t workspaceRequiredPerRHS;
} SparseOpaqueSubfactor_Complex_Double;

typedef struct {
    SparseAttributesComplex_t attributes;
    SparseSubfactor_t contents;
    SparseOpaqueFactorization_Complex_Float factor;
    size_t workspaceRequiredStatic;
    size_t workspaceRequiredPerRHS;
} SparseOpaqueSubfactor_Complex_Float;
#ifdef __OBJC__

typedef enum : uint8_t {
    SparseUpdatePartialRefactor API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 0
} SparseUpdate_t;
#else
typedef uint8_t SparseUpdate_t;

enum {
    SparseUpdatePartialRefactor API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5)) = 0
};
#endif
__attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) int SparseGetInertia(SparseOpaqueFactorization_Float Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative);
__attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) int SparseGetInertia(SparseOpaqueFactorization_Double Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative);
__attribute__((overloadable)) API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) int SparseGetInertia(SparseOpaqueFactorization_Complex_Float Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative);
__attribute__((overloadable)) API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) int SparseGetInertia(SparseOpaqueFactorization_Complex_Double Factored, int * _Nonnull num_positive, int * _Nonnull num_zero, int * _Nonnull num_negative);
#ifdef __OBJC__

typedef enum : int {
    SparsePreconditionerNone = 0,
    SparsePreconditionerUser = 1,
    SparsePreconditionerDiagonal = 2,
    SparsePreconditionerDiagScaling = 3
} SparsePreconditioner_t;
#else
typedef int SparsePreconditioner_t;

enum {
    SparsePreconditionerNone = 0,
    SparsePreconditionerUser = 1,
    SparsePreconditionerDiagonal = 2,
    SparsePreconditionerDiagScaling = 3
};
#endif

typedef struct {
    SparsePreconditioner_t type;
    void * _Nonnull mem;
    void (* _Nonnull apply)(void * _Nonnull, enum CBLAS_TRANSPOSE, DenseMatrix_Double, DenseMatrix_Double);
} SparseOpaquePreconditioner_Double;

typedef struct {
    SparsePreconditioner_t type;
    void * _Nonnull mem;
    void (* _Nonnull apply)(void * _Nonnull, enum CBLAS_TRANSPOSE, DenseMatrix_Float, DenseMatrix_Float);
} SparseOpaquePreconditioner_Float;

typedef struct {
    SparsePreconditioner_t type;
    void * _Nonnull mem;
    void (* _Nonnull apply)(void * _Nonnull, enum CBLAS_TRANSPOSE, DenseMatrix_Complex_Double, DenseMatrix_Complex_Double);
} SparseOpaquePreconditioner_Complex_Double;

typedef struct {
    SparsePreconditioner_t type;
    void * _Nonnull mem;
    void (* _Nonnull apply)(void * _Nonnull, enum CBLAS_TRANSPOSE, DenseMatrix_Complex_Float, DenseMatrix_Complex_Float);
} SparseOpaquePreconditioner_Complex_Float;
#ifdef __OBJC__

typedef enum : int {
    SparseIterativeConverged = 0,
    SparseIterativeMaxIterations = 1,
    SparseIterativeParameterError = -1,
    SparseIterativeIllConditioned = -2,
    SparseIterativeInternalError = -99
} SparseIterativeStatus_t;
#else
typedef int SparseIterativeStatus_t;

enum {
    SparseIterativeConverged = 0,
    SparseIterativeMaxIterations = 1,
    SparseIterativeParameterError = -1,
    SparseIterativeIllConditioned = -2,
    SparseIterativeInternalError = -99
};
#endif

struct _SparseIterativeMethodBaseOptions {
    void (* _Nullable reportError)(const char * _Nonnull);
};

typedef struct {
    void (* _Nullable reportError)(const char * _Nonnull);
    int maxIterations;
    double atol;
    double rtol;
    void (* _Nullable reportStatus)(const char * _Nonnull);
} SparseCGOptions;
#ifdef __OBJC__

typedef enum : uint8_t {
    SparseVariantDQGMRES = 0,
    SparseVariantGMRES = 1,
    SparseVariantFGMRES = 2
} SparseGMRESVariant_t;
#else
typedef uint8_t SparseGMRESVariant_t;

enum {
    SparseVariantDQGMRES = 0,
    SparseVariantGMRES = 1,
    SparseVariantFGMRES = 2
};
#endif

typedef struct {
    void (* _Nullable reportError)(const char * _Nonnull);
    SparseGMRESVariant_t variant;
    int nvec;
    int maxIterations;
    double atol;
    double rtol;
    void (* _Nullable reportStatus)(const char * _Nonnull);
} SparseGMRESOptions;
#ifdef __OBJC__

typedef enum : int {
    SparseLSMRCTDefault = 0,
    SparseLSMRCTFongSaunders = 1
} SparseLSMRConvergenceTest_t;
#else
typedef int SparseLSMRConvergenceTest_t;

enum {
    SparseLSMRCTDefault = 0,
    SparseLSMRCTFongSaunders = 1
};
#endif

typedef struct {
    void (* _Nullable reportError)(const char * _Nonnull);
    double lambda;
    int nvec;
    SparseLSMRConvergenceTest_t convergenceTest;
    double atol;
    double rtol;
    double btol;
    double conditionLimit;
    int maxIterations;
    void (* _Nullable reportStatus)(const char * _Nonnull);
} SparseLSMROptions;

typedef struct {
    int method;
    union {
        struct _SparseIterativeMethodBaseOptions base;
        SparseCGOptions cg;
        SparseGMRESOptions gmres;
        SparseLSMROptions lsmr;
        char padding[256];
    } options;
} SparseIterativeMethod;

#ifdef __cplusplus
}
#endif

#include <vecLib/Sparse/SolveImplementation.h>
