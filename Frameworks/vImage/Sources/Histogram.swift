import vImagePrivate

@c @implementation
public func vImageHistogramCalculation_Planar8(_ src: UnsafePointer<vImage_Buffer>,
                                               _ histogram: UnsafeMutablePointer<vImagePixelCount>,
                                               _ flags: vImage_Flags) -> vImage_Error {
    Histogram.calculate8(plane(src), into: optional(histogram))
}

@c @implementation
public func vImageHistogramCalculation_ARGB8888(_ src: UnsafePointer<vImage_Buffer>,
                                                _ histogram: UnsafeMutablePointer<UnsafeMutablePointer<vImagePixelCount>?>,
                                                _ flags: vImage_Flags) -> vImage_Error {
    Histogram.calculate8(plane(src), into: optional(UnsafePointer(histogram)))
}

@c @implementation
public func vImageHistogramCalculation_PlanarF(_ src: UnsafePointer<vImage_Buffer>,
                                               _ histogram: UnsafeMutablePointer<vImagePixelCount>,
                                               _ histogram_entries: UInt32, _ minVal: Pixel_F, _ maxVal: Pixel_F,
                                               _ flags: vImage_Flags) -> vImage_Error {
    Histogram.calculateF(plane(src), into: optional(histogram), entries: Int(histogram_entries), least: minVal, greatest: maxVal)
}

@c @implementation
public func vImageHistogramCalculation_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>,
                                                _ histogram: UnsafeMutablePointer<UnsafeMutablePointer<vImagePixelCount>?>,
                                                _ histogram_entries: UInt32, _ minVal: Pixel_F, _ maxVal: Pixel_F,
                                                _ flags: vImage_Flags) -> vImage_Error {
    Histogram.calculateF(plane(src), into: optional(UnsafePointer(histogram)), entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageEqualization_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjust8(.equalize, plane(src), plane(dest), channels: 1, flags: flags)
}

@c @implementation
public func vImageEqualization_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjust8(.equalize, plane(src), plane(dest), channels: 4, flags: flags)
}

@c @implementation
public func vImageEqualization_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ tempBuffer: UnsafeMutableRawPointer!, _ histogram_entries: UInt32,
                                       _ minVal: Pixel_F, _ maxVal: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjustF(.equalize, plane(src), plane(dest), channels: 1, entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageEqualization_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                        _ tempBuffer: UnsafeMutableRawPointer!, _ histogram_entries: UInt32,
                                        _ minVal: Pixel_F, _ maxVal: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjustF(.equalize, plane(src), plane(dest), channels: 4, entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageContrastStretch_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjust8(.stretch, plane(src), plane(dest), channels: 1, flags: flags)
}

@c @implementation
public func vImageContrastStretch_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjust8(.stretch, plane(src), plane(dest), channels: 4, flags: flags)
}

@c @implementation
public func vImageContrastStretch_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                          _ tempBuffer: UnsafeMutableRawPointer!, _ histogram_entries: UInt32,
                                          _ minVal: Pixel_F, _ maxVal: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjustF(.stretch, plane(src), plane(dest), channels: 1, entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageContrastStretch_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                           _ tempBuffer: UnsafeMutableRawPointer!, _ histogram_entries: UInt32,
                                           _ minVal: Pixel_F, _ maxVal: Pixel_F, _ flags: vImage_Flags) -> vImage_Error {
    Histogram.adjustF(.stretch, plane(src), plane(dest), channels: 4, entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageHistogramSpecification_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                                 _ desired_histogram: UnsafePointer<vImagePixelCount>,
                                                 _ flags: vImage_Flags) -> vImage_Error {
    Histogram.specify8(plane(src), plane(dest), wanted: optional(desired_histogram), flags: flags)
}

@c @implementation
public func vImageHistogramSpecification_ARGB8888(_ src: UnsafePointer<vImage_Buffer>,
                                                  _ dest: UnsafePointer<vImage_Buffer>,
                                                  _ desired_histogram: UnsafeMutablePointer<UnsafePointer<vImagePixelCount>?>,
                                                  _ flags: vImage_Flags) -> vImage_Error {
    Histogram.specify8(plane(src), plane(dest), wanted: UnsafePointer(desired_histogram), flags: flags)
}

@c @implementation
public func vImageHistogramSpecification_PlanarF(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                                 _ tempBuffer: UnsafeMutableRawPointer!,
                                                 _ desired_histogram: UnsafePointer<vImagePixelCount>,
                                                 _ histogram_entries: UInt32, _ minVal: Pixel_F, _ maxVal: Pixel_F,
                                                 _ flags: vImage_Flags) -> vImage_Error {
    Histogram.specifyF(plane(src), plane(dest), wanted: desired_histogram, entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageHistogramSpecification_ARGBFFFF(_ src: UnsafePointer<vImage_Buffer>,
                                                  _ dest: UnsafePointer<vImage_Buffer>,
                                                  _ tempBuffer: UnsafeMutableRawPointer!,
                                                  _ desired_histogram: UnsafeMutablePointer<UnsafePointer<vImagePixelCount>?>!,
                                                  _ histogram_entries: UInt32, _ minVal: Pixel_F, _ maxVal: Pixel_F,
                                                  _ flags: vImage_Flags) -> vImage_Error {
    Histogram.specifyF(plane(src), plane(dest), wanted: UnsafePointer(desired_histogram), entries: Int(histogram_entries), least: minVal, greatest: maxVal, flags: flags)
}

@c @implementation
public func vImageTableLookUp_Planar8(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                      _ table: UnsafePointer<Pixel_8>, _ flags: vImage_Flags) -> vImage_Error {
    Histogram.lookup8(plane(src), plane(dest), tables: [table], required: true, flags: flags)
}

@c @implementation
public func vImageTableLookUp_ARGB8888(_ src: UnsafePointer<vImage_Buffer>, _ dest: UnsafePointer<vImage_Buffer>,
                                       _ alphaTable: UnsafePointer<Pixel_8>!, _ redTable: UnsafePointer<Pixel_8>!,
                                       _ greenTable: UnsafePointer<Pixel_8>!, _ blueTable: UnsafePointer<Pixel_8>!,
                                       _ flags: vImage_Flags) -> vImage_Error {
    Histogram.lookup8(plane(src), plane(dest), tables: [alphaTable, redTable, greenTable, blueTable], required: false, flags: flags)
}

@c @implementation
public func vImageInterpolatedLookupTable_PlanarF(_ src: UnsafePointer<vImage_Buffer>,
                                                  _ dest: UnsafePointer<vImage_Buffer>, _ table: UnsafePointer<Pixel_F>,
                                                  _ tableEntries: vImagePixelCount, _ maxFloat: Float, _ minFloat: Float,
                                                  _ flags: vImage_Flags) -> vImage_Error {
    Histogram.interpolatedLookup(plane(src), plane(dest), table: optional(table), entries: Int(bitPattern: tableEntries), greatest: maxFloat, least: minFloat, flags: flags)
}
