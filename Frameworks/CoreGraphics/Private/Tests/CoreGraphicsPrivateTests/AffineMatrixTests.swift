import CoreGraphicsPrivate
import Testing

private typealias Matrix = AffineMatrix<Double>

@Test func affineComposition() {
    let translation = Matrix.translation(x: 3, y: 4)
    let scale = Matrix.scale(x: 2, y: 3)
    let result = translation.followed(by: scale)
    #expect(result.point(x: 1, y: 2) == (8, 18))
    #expect(result.vector(x: 1, y: 2) == (2, 6))
    #expect(result.followed(by: result.inverse) == .identity)
    #expect(Matrix.scale(x: 0, y: 1).inverse == Matrix.scale(x: 0, y: 1))
    #expect(result.bounds(x: 2, y: 2, width: -1, height: -2) == (8, 12, 2, 6))
}

@Test func affineDecomposition() {
    let matrix = Matrix(a: 1, b: 2, c: 3, d: 4, tx: 5, ty: 6)
    let parts = matrix.components
    #expect(abs(parts.scaleX + 5.0.squareRoot()) < 1e-10)
    #expect(abs(parts.shear + 5.5) < 1e-10)
    #expect(abs(parts.translationX - 5) < 1e-10)
    #expect(abs(parts.translationY - 6) < 1e-10)
    let recombined = parts.matrix
    #expect(abs(recombined.a - matrix.a) < 1e-10)
    #expect(abs(recombined.b - matrix.b) < 1e-10)
    #expect(abs(recombined.c - matrix.c) < 1e-10)
    #expect(abs(recombined.d - matrix.d) < 1e-10)
}
