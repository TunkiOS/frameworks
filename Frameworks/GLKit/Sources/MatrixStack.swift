import CoreFoundation
import GLKitPrivate
import ObjectiveC

// GLKMatrixStackRef: a Core Foundation object that is one of ours.

/// The object behind a GLKMatrixStackRef.
final class StackObject: NSObject {
    static let typeID: CFTypeID = 0x474C_0001
    let stack = MatrixStack()

    /// What CFGetTypeID asks an object that isn't Core Foundation's.
    @objc(_cfTypeID) func cfTypeID() -> CFTypeID { StackObject.typeID }
}

extension GLKMatrixStack {
    fileprivate var stack: MatrixStack { unsafeBitCast(self, to: StackObject.self).stack }
}

@_cdecl("GLKMatrixStackCreate") @implementation
public func GLKMatrixStackCreate(_ alloc: CFAllocator?) -> Unmanaged<GLKMatrixStack>? {
    Unmanaged.passRetained(unsafeBitCast(StackObject(), to: GLKMatrixStack.self))
}

@_cdecl("GLKMatrixStackGetTypeID") @implementation
public func GLKMatrixStackGetTypeID() -> CFTypeID { StackObject.typeID }

@_cdecl("GLKMatrixStackPush") @implementation
public func GLKMatrixStackPush(_ stack: GLKMatrixStack) { stack.stack.push() }

@_cdecl("GLKMatrixStackPop") @implementation
public func GLKMatrixStackPop(_ stack: GLKMatrixStack) { stack.stack.pop() }

@_cdecl("GLKMatrixStackSize") @implementation
public func GLKMatrixStackSize(_ stack: GLKMatrixStack) -> Int32 { Int32(stack.stack.count) }

@_cdecl("GLKMatrixStackLoadMatrix4") @implementation
public func GLKMatrixStackLoadMatrix4(_ stack: GLKMatrixStack, _ matrix: GLKMatrix4) { stack.stack.top = Matrix(size: 4, matrix.floats) }

@_cdecl("GLKMatrixStackMultiplyMatrix4") @implementation
public func GLKMatrixStackMultiplyMatrix4(_ stack: GLKMatrixStack, _ matrix: GLKMatrix4) { stack.stack.multiply(Matrix(size: 4, matrix.floats)) }

@_cdecl("GLKMatrixStackMultiplyMatrixStack") @implementation
public func GLKMatrixStackMultiplyMatrixStack(_ stackLeft: GLKMatrixStack, _ stackRight: GLKMatrixStack) {
    stackLeft.stack.multiply(stackRight.stack.top)
}

// MARK: The top matrix

@_cdecl("GLKMatrixStackGetMatrix4") @implementation
public func GLKMatrixStackGetMatrix4(_ stack: GLKMatrixStack) -> GLKMatrix4 { GLKMatrix4(stack.stack.top.floats) }

@_cdecl("GLKMatrixStackGetMatrix3") @implementation
public func GLKMatrixStackGetMatrix3(_ stack: GLKMatrixStack) -> GLKMatrix3 { GLKMatrix3(stack.stack.top.corner(3).floats) }

@_cdecl("GLKMatrixStackGetMatrix2") @implementation
public func GLKMatrixStackGetMatrix2(_ stack: GLKMatrixStack) -> GLKMatrix2 { GLKMatrix2(stack.stack.top.corner(2).floats) }

@_cdecl("GLKMatrixStackGetMatrix4Inverse") @implementation
public func GLKMatrixStackGetMatrix4Inverse(_ stack: GLKMatrixStack) -> GLKMatrix4 { GLKMatrix4Invert(GLKMatrixStackGetMatrix4(stack), nil) }

@_cdecl("GLKMatrixStackGetMatrix4InverseTranspose") @implementation
public func GLKMatrixStackGetMatrix4InverseTranspose(_ stack: GLKMatrixStack) -> GLKMatrix4 {
    GLKMatrix4InvertAndTranspose(GLKMatrixStackGetMatrix4(stack), nil)
}

@_cdecl("GLKMatrixStackGetMatrix3Inverse") @implementation
public func GLKMatrixStackGetMatrix3Inverse(_ stack: GLKMatrixStack) -> GLKMatrix3 { GLKMatrix3Invert(GLKMatrixStackGetMatrix3(stack), nil) }

@_cdecl("GLKMatrixStackGetMatrix3InverseTranspose") @implementation
public func GLKMatrixStackGetMatrix3InverseTranspose(_ stack: GLKMatrixStack) -> GLKMatrix3 {
    GLKMatrix3InvertAndTranspose(GLKMatrixStackGetMatrix3(stack), nil)
}

// MARK: Moving, scaling and turning

@_cdecl("GLKMatrixStackTranslate") @implementation
public func GLKMatrixStackTranslate(_ stack: GLKMatrixStack, _ tx: Float, _ ty: Float, _ tz: Float) {
    stack.stack.multiply(.translation(Double(tx), Double(ty), Double(tz)))
}

@_cdecl("GLKMatrixStackTranslateWithVector3") @implementation
public func GLKMatrixStackTranslateWithVector3(_ stack: GLKMatrixStack, _ translationVector: GLKVector3) {
    let parts = translationVector.floats
    GLKMatrixStackTranslate(stack, parts[0], parts[1], parts[2])
}

@_cdecl("GLKMatrixStackTranslateWithVector4") @implementation
public func GLKMatrixStackTranslateWithVector4(_ stack: GLKMatrixStack, _ translationVector: GLKVector4) {
    let parts = translationVector.floats
    GLKMatrixStackTranslate(stack, parts[0], parts[1], parts[2])
}

@_cdecl("GLKMatrixStackScale") @implementation
public func GLKMatrixStackScale(_ stack: GLKMatrixStack, _ sx: Float, _ sy: Float, _ sz: Float) {
    stack.stack.multiply(.scale(Double(sx), Double(sy), Double(sz)))
}

@_cdecl("GLKMatrixStackScaleWithVector3") @implementation
public func GLKMatrixStackScaleWithVector3(_ stack: GLKMatrixStack, _ scaleVector: GLKVector3) {
    let parts = scaleVector.floats
    GLKMatrixStackScale(stack, parts[0], parts[1], parts[2])
}

@_cdecl("GLKMatrixStackScaleWithVector4") @implementation
public func GLKMatrixStackScaleWithVector4(_ stack: GLKMatrixStack, _ scaleVector: GLKVector4) {
    let parts = scaleVector.floats
    GLKMatrixStackScale(stack, parts[0], parts[1], parts[2])
}

@_cdecl("GLKMatrixStackRotate") @implementation
public func GLKMatrixStackRotate(_ stack: GLKMatrixStack, _ radians: Float, _ x: Float, _ y: Float, _ z: Float) {
    stack.stack.multiply(.rotation(Double(radians), Double(x), Double(y), Double(z)))
}

@_cdecl("GLKMatrixStackRotateWithVector3") @implementation
public func GLKMatrixStackRotateWithVector3(_ stack: GLKMatrixStack, _ radians: Float, _ axisVector: GLKVector3) {
    let parts = axisVector.floats
    GLKMatrixStackRotate(stack, radians, parts[0], parts[1], parts[2])
}

@_cdecl("GLKMatrixStackRotateWithVector4") @implementation
public func GLKMatrixStackRotateWithVector4(_ stack: GLKMatrixStack, _ radians: Float, _ axisVector: GLKVector4) {
    let parts = axisVector.floats
    GLKMatrixStackRotate(stack, radians, parts[0], parts[1], parts[2])
}

@_cdecl("GLKMatrixStackRotateX") @implementation
public func GLKMatrixStackRotateX(_ stack: GLKMatrixStack, _ radians: Float) { GLKMatrixStackRotate(stack, radians, 1, 0, 0) }

@_cdecl("GLKMatrixStackRotateY") @implementation
public func GLKMatrixStackRotateY(_ stack: GLKMatrixStack, _ radians: Float) { GLKMatrixStackRotate(stack, radians, 0, 1, 0) }

@_cdecl("GLKMatrixStackRotateZ") @implementation
public func GLKMatrixStackRotateZ(_ stack: GLKMatrixStack, _ radians: Float) { GLKMatrixStackRotate(stack, radians, 0, 0, 1) }
