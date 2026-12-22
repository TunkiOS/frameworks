#pragma once
#include <os/availability.h>
#include <TargetConditionals.h>

#ifdef __cplusplus
extern "C" {
#endif

static const SparseSymbolicFactorOptions _SparseDefaultSymbolicFactorOptions = {.control = SparseDefaultControl, .orderMethod = SparseOrderDefault, .order = ((void *)0), .ignoreRowsAndColumns = ((void *)0), .malloc = malloc, .free = free};
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Double = {.control = SparseDefaultControl, .scalingMethod = SparseScalingDefault, .scaling = ((void *)0), .pivotTolerance = 0.01, .zeroTolerance = 1.0E-4 * 2.2204460492503131E-16};
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Float = {.control = SparseDefaultControl, .scalingMethod = SparseScalingDefault, .scaling = ((void *)0), .pivotTolerance = 0.10000000000000001, .zeroTolerance = 1.0E-4 * 1.1920929E-7F};
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Complex_Double = {.control = SparseDefaultControl, .scalingMethod = SparseScalingDefault, .scaling = ((void *)0), .pivotTolerance = 0.01, .zeroTolerance = 1.0E-4 * 2.2204460492503131E-16};
static const SparseNumericFactorOptions _SparseDefaultNumericFactorOptions_Complex_Float = {.control = SparseDefaultControl, .scalingMethod = SparseScalingDefault, .scaling = ((void *)0), .pivotTolerance = 0.10000000000000001, .zeroTolerance = 1.0E-4 * 1.1920929E-7F};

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

enum {
};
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
