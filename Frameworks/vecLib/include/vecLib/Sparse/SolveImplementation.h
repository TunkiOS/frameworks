#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>
#include <float.h>
#include <stdlib.h>

#ifdef __cplusplus
extern "C" {
#endif

// What a factorization takes when it is given no options, as macOS 27.0 has them (Tests/main.m reads them back).
// Members left out are 0: the default control, order and scaling, and nothing of the caller's.

/// Tells a pivot from 0 by the precision of the numbers, and takes it when it is a hundredth of its column.
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Double = {
    .pivotTolerance = 1 / 100.0,
    .zeroTolerance = DBL_EPSILON / 10000,
};

/// The same for complex numbers.
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Complex_Double = {
    .pivotTolerance = 1 / 100.0,
    .zeroTolerance = DBL_EPSILON / 10000,
};

/// In single precision a pivot has to be a tenth of its column.
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Float = {
    .pivotTolerance = 1 / 10.0,
    .zeroTolerance = FLT_EPSILON / 10000.0,
};

/// The same for complex numbers.
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Complex_Float = {
    .pivotTolerance = 1 / 10.0,
    .zeroTolerance = FLT_EPSILON / 10000.0,
};

/// Orders the matrix as the library sees fit, with memory of the C library.
static const SparseSymbolicFactorOptions _SparseDefaultSymbolicFactorOptions = {
    .malloc = malloc,
    .free = free,
};

#ifdef __cplusplus
}
#endif

#include <stdlib.h>
#include <stdio.h>
#include <os/log.h>
#ifdef __OBJC__

typedef enum : int {
    _SparseMethodCG = 0,
    _SparseMethodGMRES = 1,
    _SparseMethodLSMR = 2
} _SparseIterativeMethod_t;
#else
typedef int _SparseIterativeMethod_t;
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifndef __OBJC__

enum {
    _SparseMethodCG = 0,
    _SparseMethodGMRES = 1,
    _SparseMethodLSMR = 2
};
typedef int _SparseIterativeMethod_t;

#endif
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern SparseOpaqueSymbolicFactorization _SparseSymbolicFactorSymmetric(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern SparseOpaqueSymbolicFactorization _SparseSymbolicFactorSymmetric(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern SparseOpaqueSymbolicFactorization _SparseSymbolicFactorQR(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern SparseOpaqueSymbolicFactorization _SparseSymbolicFactorQR(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseOpaqueSymbolicFactorization _SparseSymbolicFactorLU(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseOpaqueSymbolicFactorization _SparseSymbolicFactorLU(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern void _SparseRetainSymbolic(SparseOpaqueSymbolicFactorization * _Nonnull symbolicFactor);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern void _SparseRetainSymbolic(SparseOpaqueSymbolicFactorization * _Nonnull symbolicFactor);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern void _SparseDestroyOpaqueSymbolic(SparseOpaqueSymbolicFactorization * _Nonnull toFree);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern void _SparseDestroyOpaqueSymbolic(SparseOpaqueSymbolicFactorization * _Nonnull toFree);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern SparseSymbolicFactorOptions _SparseGetOptionsFromSymbolicFactor(SparseOpaqueSymbolicFactorization * _Nonnull factor);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern SparseSymbolicFactorOptions _SparseGetOptionsFromSymbolicFactor(SparseOpaqueSymbolicFactorization * _Nonnull factor);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern void _SparseTrap(void);
API_AVAILABLE(macos(10.13), ios(11), watchos(4), tvos(11)) extern void _SparseTrap(void);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseKind_t _SparseFromKindComplex(SparseKind_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseKind_t _SparseFromKindComplex(SparseKind_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseKind_t _SparseToKindComplex(SparseKind_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseKind_t _SparseToKindComplex(SparseKind_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseAttributes_t _SparseFromAttributeComplex(SparseAttributesComplex_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseAttributes_t _SparseFromAttributeComplex(SparseAttributesComplex_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseAttributesComplex_t _SparseToAttributeComplex(SparseAttributes_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseAttributesComplex_t _SparseToAttributeComplex(SparseAttributes_t K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseMatrixStructure _SparseFromStructureComplex(SparseMatrixStructureComplex K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseMatrixStructure _SparseFromStructureComplex(SparseMatrixStructureComplex K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseMatrixStructureComplex _SparseToStructureComplex(SparseMatrixStructure K);
API_AVAILABLE(macos(15.5), ios(18.5), watchos(11.5), tvos(18.5), visionos(2.5)) extern SparseMatrixStructureComplex _SparseToStructureComplex(SparseMatrixStructure K);

#define _SPARSE_IMPLEMENTATION_TYPE double
#define _SPARSE_IMPLEMENTATION_TYPE double

#ifdef __cplusplus
}
#endif

#include <vecLib/Sparse/SolveImplementationTyped.h>

#define _SPARSE_IMPLEMENTATION_TYPE float
#define _SPARSE_IMPLEMENTATION_TYPE float
#define _SPARSE_IMPLEMENTATION_TYPE __SPARSE_double_complex
#define _SPARSE_IMPLEMENTATION_TYPE __SPARSE_double_complex
#define _SPARSE_IMPLEMENTATION_TYPE __SPARSE_float_complex
#define _SPARSE_IMPLEMENTATION_TYPE __SPARSE_float_complex
