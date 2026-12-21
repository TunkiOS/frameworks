/// The flat gray a visual effect view paints for each material, since there is nothing behind a window to blend with.
public enum VisualEffectFill {
    /// The gray, from 0 to 1, a material draws in the light or the dark appearance. The material numbers are those of the public material constants.
    public static func white(material: Int, dark: Bool) -> Double {
        switch material {
        case 4: return dark ? 0.27 : 0.84
        case 3, 10, 7: return dark ? 0.2 : 0.93
        case 5, 6, 17: return dark ? 0.16 : 0.97
        case 13: return 0.2
        case 18, 22: return dark ? 0.12 : 1
        default: return dark ? 0.2 : 0.95
        }
    }
}
