// Placeholder bodies for what vecLib declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <vecLib/vecLib.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "vecLib: %s is not implemented\n", name);
    abort();
}

void _SparseDestroyOpaqueSymbolic(SparseOpaqueSymbolicFactorization * _Nonnull toFree) { Stop(__func__); }
SparseAttributes_t _SparseFromAttributeComplex(SparseAttributesComplex_t K) { Stop(__func__); }
SparseKind_t _SparseFromKindComplex(SparseKind_t K) { Stop(__func__); }
SparseMatrixStructure _SparseFromStructureComplex(SparseMatrixStructureComplex K) { Stop(__func__); }
SparseSymbolicFactorOptions _SparseGetOptionsFromSymbolicFactor(SparseOpaqueSymbolicFactorization * _Nonnull factor) { Stop(__func__); }
void _SparseRetainSymbolic(SparseOpaqueSymbolicFactorization * _Nonnull symbolicFactor) { Stop(__func__); }
SparseOpaqueSymbolicFactorization _SparseSymbolicFactorLU(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options) { Stop(__func__); }
SparseOpaqueSymbolicFactorization _SparseSymbolicFactorQR(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options) { Stop(__func__); }
SparseOpaqueSymbolicFactorization _SparseSymbolicFactorSymmetric(SparseFactorization_t factorType, const SparseMatrixStructure * _Nonnull Matrix, const SparseSymbolicFactorOptions * _Nonnull options) { Stop(__func__); }
SparseAttributesComplex_t _SparseToAttributeComplex(SparseAttributes_t K) { Stop(__func__); }
SparseKind_t _SparseToKindComplex(SparseKind_t K) { Stop(__func__); }
SparseMatrixStructureComplex _SparseToStructureComplex(SparseMatrixStructure K) { Stop(__func__); }
void _SparseTrap(void) { Stop(__func__); }
