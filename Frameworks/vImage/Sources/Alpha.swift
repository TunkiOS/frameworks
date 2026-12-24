import vImagePrivate

@c @implementation
public func vImageAlphaBlend_ARGB8888(_ srcTop: UnsafePointer<vImage_Buffer>, _ srcBottom: UnsafePointer<vImage_Buffer>,
                                      _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blend8(plane(srcTop), plane(srcBottom), plane(dest))
}

@c @implementation
public func vImageAlphaBlend_ARGBFFFF(_ srcTop: UnsafePointer<vImage_Buffer>, _ srcBottom: UnsafePointer<vImage_Buffer>,
                                      _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blendF(plane(srcTop), plane(srcBottom), plane(dest))
}

@c @implementation
public func vImageAlphaBlend_NonpremultipliedToPremultiplied_ARGB8888(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                                      _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                                      _ dest: UnsafePointer<vImage_Buffer>,
                                                                      _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blendOntoPremultiplied8(plane(srcTop), plane(srcBottom), plane(dest))
}

@c @implementation
public func vImageAlphaBlend_NonpremultipliedToPremultiplied_ARGBFFFF(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                                      _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                                      _ dest: UnsafePointer<vImage_Buffer>,
                                                                      _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blendOntoPremultipliedF(plane(srcTop), plane(srcBottom), plane(dest))
}

@c @implementation
public func vImagePremultipliedAlphaBlend_ARGB8888(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                   _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                   _ dest: UnsafePointer<vImage_Buffer>,
                                                   _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultipliedBlend8(plane(srcTop), plane(srcBottom), plane(dest))
}

@c @implementation
public func vImagePremultipliedAlphaBlend_ARGBFFFF(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                   _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                   _ dest: UnsafePointer<vImage_Buffer>,
                                                   _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultipliedBlendF(plane(srcTop), plane(srcBottom), plane(dest))
}

@c @implementation
public func vImagePremultipliedConstAlphaBlend_ARGB8888(_ srcTop: UnsafePointer<vImage_Buffer>, _ constAlpha: Pixel_8,
                                                        _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                        _ dest: UnsafePointer<vImage_Buffer>,
                                                        _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultipliedConstantBlend8(plane(srcTop), alpha: constAlpha, plane(srcBottom), plane(dest))
}

@c @implementation
public func vImagePremultipliedConstAlphaBlend_ARGBFFFF(_ srcTop: UnsafePointer<vImage_Buffer>, _ constAlpha: Pixel_F,
                                                        _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                        _ dest: UnsafePointer<vImage_Buffer>,
                                                        _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultipliedConstantBlendF(plane(srcTop), alpha: constAlpha, plane(srcBottom), plane(dest))
}

@c @implementation
public func vImagePremultipliedAlphaBlendMultiply_RGBA8888(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                           _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                           _ dest: UnsafePointer<vImage_Buffer>,
                                                           _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blend(plane(srcTop), plane(srcBottom), plane(dest), mode: .multiply)
}

@c @implementation
public func vImagePremultipliedAlphaBlendScreen_RGBA8888(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                         _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                         _ dest: UnsafePointer<vImage_Buffer>,
                                                         _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blend(plane(srcTop), plane(srcBottom), plane(dest), mode: .screen)
}

@c @implementation
public func vImagePremultipliedAlphaBlendDarken_RGBA8888(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                         _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                         _ dest: UnsafePointer<vImage_Buffer>,
                                                         _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blend(plane(srcTop), plane(srcBottom), plane(dest), mode: .darken)
}

@c @implementation
public func vImagePremultipliedAlphaBlendLighten_RGBA8888(_ srcTop: UnsafePointer<vImage_Buffer>,
                                                          _ srcBottom: UnsafePointer<vImage_Buffer>,
                                                          _ dest: UnsafePointer<vImage_Buffer>,
                                                          _ flags: vImage_Flags) -> vImage_Error {
    Alpha.blend(plane(srcTop), plane(srcBottom), plane(dest), mode: .lighten)
}

@c @implementation
public func vImagePremultiplyData_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ alpha: UnsafePointer<vImage_Buffer>,
                                          _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiplyPlanar8(plane(src), alpha: plane(alpha), plane(dest), forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ alpha: UnsafePointer<vImage_Buffer>,
                                            _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiplyPlanar8(plane(src), alpha: plane(alpha), plane(dest), forward: false)
}

@c @implementation
public func vImagePremultiplyData_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ alpha: UnsafePointer<vImage_Buffer>,
                                          _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiplyPlanarF(plane(src), alpha: plane(alpha), plane(dest), forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ alpha: UnsafePointer<vImage_Buffer>,
                                            _ dest: UnsafePointer<vImage_Buffer>, _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiplyPlanarF(plane(src), alpha: plane(alpha), plane(dest), forward: false)
}

@c @implementation
public func vImagePremultiplyData_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 0, .unsigned16, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_ARGB16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 0, .unsigned16, forward: false)
}

@c @implementation
public func vImagePremultiplyData_RGBA16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 3, .unsigned16, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_RGBA16U(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 3, .unsigned16, forward: false)
}

@c @implementation
public func vImagePremultiplyData_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 0, .float32, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 0, .float32, forward: false)
}

@c @implementation
public func vImagePremultiplyData_RGBAFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 3, .float32, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_RGBAFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                             _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 3, .float32, forward: false)
}

@c @implementation
public func vImagePremultiplyData_RGBA16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 3, .float16, forward: true)
}

@c @implementation
public func vImageUnpremultiplyData_RGBA16F(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                            _ flags: vImage_Flags) -> vImage_Error {
    Alpha.premultiply(plane(src), plane(dest), alphaAt: 3, .float16, forward: false)
}
