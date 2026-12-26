// Where FindFolder finds the folders of each type.
//
// The places were observed through FSFindFolder on macOS 27.0 for every type that GetFolderTypes lists; TestFolders in Tests/main.m checks
// some of them.

public enum FolderDomain: Sendable {
    case system, local, network, user
    /// The best of the others for the type: of a volume number too, where that is the one the system started from.
    case any
    case volume
}

public enum FolderPlaces {

    /// The paths of a type in each domain: "~" stands for the user's home folder, and "%" for the user's folder of temporary files.
    struct Row: Sendable {
        var any, system, local, user: String?
        init(_ any: String?, _ system: String?, _ local: String?, _ user: String?) {
            self.any = any
            self.system = system
            self.local = local
            self.user = user
        }
    }

    /// The path of a folder type, whether the folder is there or not; nothing for a type that the domain hasn't.
    public static func path(of type: UInt32, in domain: FolderDomain) -> String? {
        guard let row = rows[type] else { return nil }
        switch domain {
        case .any: return row.any
        case .system: return row.system
        case .local: return row.local
        case .user: return row.user
        case .network: return everywhere.contains(type) ? row.local : nil
        case .volume:
            if atRoot.contains(type) { return "/" }
            return trash.contains(type) ? row.user : type == developer ? nil : row.local
        }
    }

    /// The types there are, in order.
    public static var types: [UInt32] { (Array(rows.keys) + unplaced).sorted() }

    /// The type of the folder at a path.
    public static func type(of path: String, expanded: (String) -> String?) -> UInt32? {
        types.first { type in
            guard let row = rows[type] else { return false }
            return [row.user, row.local, row.system, row.any].contains { $0.flatMap(expanded) == path }
        }
    }

    /// The types that are one folder in every domain.
    private static let everywhere: Set<UInt32> = [0x6375_7372, 0x6D61_6373, 0x6D63_7872, 0x7364_6174, 0x7573_7273, 0x7574_6D70, 0x7861_7070, 0x786C_6962]

    /// The types that are a volume's own top folder.
    private static let atRoot: Set<UInt32> = [0x6474_6F70, 0x726F_6F74, 0x726F_7466]
    private static let trash: Set<UInt32> = [0x7472_7368, 0x656D_7074]
    private static let developer: UInt32 = 0x6465_7666

    static let rows: [UInt32: Row] = [
        // acmp
        0x6163_6D70: Row("/Library/Audio/Plug-Ins/Components", nil, "/Library/Audio/Plug-Ins/Components", "~/Library/Audio/Plug-Ins/Components"),
        // adig
        0x6164_6967: Row("~/Library/Audio/Plug-Ins/Digidesign", nil, nil, "~/Library/Audio/Plug-Ins/Digidesign"),
        // adio
        0x6164_696F: Row("/Library/Audio", "/System/Library/Audio", "/Library/Audio", "~/Library/Audio"),
        // alrt
        0x616C_7274: Row("/Library/Audio/Sounds/Alerts", nil, "/Library/Audio/Sounds/Alerts", "~/Library/Audio/Sounds/Alerts"),
        // aplg
        0x6170_6C67: Row("/Library/Audio/Plug-Ins", "/System/Library/Audio/Plug-Ins", "/Library/Audio/Plug-Ins", "~/Library/Audio/Plug-Ins"),
        // apps
        0x6170_7073: Row("/Applications", "/Applications", "/Applications", "~/Applications"),
        // asav
        0x6173_6176: Row("~/Library/Autosave Information", nil, nil, "~/Library/Autosave Information"),
        // asnd
        0x6173_6E64: Row("/Library/Audio/Sounds", nil, "/Library/Audio/Sounds", "~/Library/Audio/Sounds"),
        // astl
        0x6173_746C: Row("~/Library/Assistants", nil, nil, "~/Library/Assistants"),
        // asup
        0x6173_7570: Row("/Library/Application Support", nil, "/Library/Application Support", "~/Library/Application Support"),
        // avst
        0x6176_7374: Row("~/Library/Audio/Plug-Ins/VST", nil, "/Library/Audio/Plug-Ins/VST", "~/Library/Audio/Plug-Ins/VST"),
        // bank
        0x6261_6E6B: Row("/Library/Audio/Sounds/Banks", nil, "/Library/Audio/Sounds/Banks", "~/Library/Audio/Sounds/Banks"),
        // cach
        0x6361_6368: Row("/Library/Caches", "/System/Library/Caches", "/Library/Caches", "~/Library/Caches"),
        // cmnu
        0x636D_6E75: Row("/Library/Contextual Menu Items", nil, "/Library/Contextual Menu Items", nil),
        // cmpd
        0x636D_7064: Row("/System/Library/Components", "/System/Library/Components", "/Library/Components", nil),
        // cmps
        0x636D_7073: Row("~/Library/Compositions", "/System/Library/Compositions", "/Library/Compositions", "~/Library/Compositions"),
        // cpkr
        0x6370_6B72: Row("~/Library/ColorPickers", nil, "/Library/ColorPickers", "~/Library/ColorPickers"),
        // csrv
        0x6373_7276: Row("/System/Library/CoreServices", "/System/Library/CoreServices", nil, nil),
        // cusr
        0x6375_7372: Row("~", "~", "~", "~"),
        // desk
        0x6465_736B: Row("~/Desktop", nil, nil, "~/Desktop"),
        // devf
        0x6465_7666: Row("/System/Developer", nil, "/Library/Developer", "~/Developer"),
        // dlib
        0x646C_6962: Row("/Library", "/System/Library", "/Library", "~/Library"),
        // docs
        0x646F_6373: Row("~/Documents", nil, nil, "~/Documents"),
        // down
        0x646F_776E: Row("~/Downloads", nil, nil, "~/Downloads"),
        // drop
        0x6472_6F70: Row("~/Public/Drop Box", nil, nil, "~/Public/Drop Box"),
        // dsrv
        0x6473_7276: Row(nil, "/System/Library/DirectoryServices", nil, nil),
        // dtop
        0x6474_6F70: Row("/System", "/System", "/Library", "~"),
        // dtpƒ
        0x6474_70C4: Row(nil, "/System/Library/Desktop Pictures", nil, nil),
        // empt
        0x656D_7074: Row("~/.Trash", nil, nil, "~/.Trash"),
        // empz
        0x656D_707A: Row("/Library/StartupItems", "/System/Library/StartupItems", "/Library/StartupItems", nil),
        // fasf
        0x6661_7366: Row(nil, nil, "/Library/Scripts/Folder Action Scripts", nil),
        // favs
        0x6661_7673: Row("~/Library/Favorites", nil, nil, "~/Library/Favorites"),
        // fncl
        0x666E_636C: Row("~/Library/FontCollections", nil, nil, "~/Library/FontCollections"),
        // font
        0x666F_6E74: Row("/System/Library/Fonts", "/System/Library/Fonts", "/Library/Fonts", "~/Library/Fonts"),
        // fram
        0x6672_616D: Row("/System/Library/Frameworks", "/System/Library/Frameworks", "/Library/Frameworks", nil),
        // fsys
        0x6673_7973: Row("/System/Library/Filesystems", "/System/Library/Filesystems", "/Library/Filesystems", nil),
        // ilgf
        0x696C_6766: Row("/Library/Receipts", "/System/Library/Receipts", "/Library/Receipts", "~/Library/Receipts"),
        // impr
        0x696D_7072: Row("/System/Library/Printers", "/System/Library/Printers", "/Library/Printers", "~/Library/Printers"),
        // info
        0x696E_666F: Row("/Library/Documentation", "/Library/Documentation", "/Library/Documentation", nil),
        // inpf
        0x696E_7066: Row("~/Library/Input Methods", "/System/Library/Input Methods", "/Library/Input Methods", "~/Library/Input Methods"),
        // kchn
        0x6B63_686E: Row("~/Library/Keychains", "/System/Library/Keychains", "/Library/Keychains", "~/Library/Keychains"),
        // kext
        0x6B65_7874: Row("/System/Library/Extensions", "/System/Library/Extensions", "/Library/Extensions", nil),
        // klay
        0x6B6C_6179: Row("/System/Library/Keyboard Layouts", "/System/Library/Keyboard Layouts", "/Library/Keyboard Layouts", "~/Library/Keyboard Layouts"),
        // logs
        0x6C6F_6773: Row("~/Library/Logs", nil, "/Library/Logs", "~/Library/Logs"),
        // macs
        0x6D61_6373: Row("/System", "/System", "/System", "/System"),
        // mcxr
        0x6D63_7872: Row("/", "/", "/", "/"),
        // mdoc
        0x6D64_6F63: Row("~/Movies", nil, nil, "~/Movies"),
        // midi
        0x6D69_6469: Row("/Library/Audio/MIDI Drivers", nil, "/Library/Audio/MIDI Drivers", "~/Library/Audio/MIDI Drivers"),
        // pdoc
        0x7064_6F63: Row("~/Pictures", nil, nil, "~/Pictures"),
        // pfrm
        0x7066_726D: Row("/System/Library/PrivateFrameworks", "/System/Library/PrivateFrameworks", nil, nil),
        // ppan
        0x7070_616E: Row("/System/Library/PreferencePanes", "/System/Library/PreferencePanes", "/Library/PreferencePanes", "~/Library/PreferencePanes"),
        // ppdf
        0x7070_6466: Row(nil, nil, "/Library/Printers/PPDs", nil),
        // pref
        0x7072_6566: Row("~/Library/Preferences", "/System/Library/Preferences", "/Library/Preferences", "~/Library/Preferences"),
        // prof
        0x7072_6F66: Row("/System/Library/ColorSync/Profiles", "/System/Library/ColorSync/Profiles", "/Library/ColorSync/Profiles", nil),
        // pubb
        0x7075_6262: Row("~/Public", nil, nil, "~/Public"),
        // qlck
        0x716C_636B: Row(nil, "/System/Library/QuickLook", "/Library/QuickLook", nil),
        // rcpt
        0x7263_7074: Row("/Library/Receipts", "/System/Library/Receipts", "/Library/Receipts", "~/Library/Receipts"),
        // root
        0x726F_6F74: Row("/System", "/System", "/Library", "~"),
        // rotf
        0x726F_7466: Row("/System", "/System", "/Library", "~"),
        // scrn
        0x7363_726E: Row("~/Library/Screen Savers", "/System/Library/Screen Savers", "/Library/Screen Savers", "~/Library/Screen Savers"),
        // scrƒ
        0x7363_72C4: Row("~/Library/Scripts", nil, "/Library/Scripts", "~/Library/Scripts"),
        // sdat
        0x7364_6174: Row("/Users/Shared", "/Users/Shared", "/Users/Shared", "/Users/Shared"),
        // simp
        0x7369_6D70: Row("~/Library/Spotlight", "/System/Library/Spotlight", nil, "~/Library/Spotlight"),
        // spch
        0x7370_6368: Row("/System/Library/Speech", "/System/Library/Speech", "/Library/Speech", nil),
        // sprf
        0x7370_7266: Row("/System/Library/PreferencePanes", "/System/Library/PreferencePanes", "/Library/PreferencePanes", "~/Library/PreferencePanes"),
        // ssnd
        0x7373_6E64: Row("/System/Library/Sounds", "/System/Library/Sounds", nil, "~/Library/Sounds"),
        // svcs
        0x7376_6373: Row("~/Library/Services", "/System/Library/Services", nil, "~/Library/Services"),
        // sync
        0x7379_6E63: Row("/System/Library/ColorSync", "/System/Library/ColorSync", "/Library/ColorSync", nil),
        // temp
        0x7465_6D70: Row("%TemporaryItems", "%TemporaryItems", "%TemporaryItems", "%TemporaryItems"),
        // trsh
        0x7472_7368: Row("~/.Trash", nil, nil, "~/.Trash"),
        // usrs
        0x7573_7273: Row("/Users", "/Users", "/Users", "/Users"),
        // utiƒ
        0x7574_69C4: Row("/Applications/Utilities", "/Applications/Utilities", "/Applications/Utilities", nil),
        // utmp
        0x7574_6D70: Row("%", "%", "%", "~/Library/Caches"),
        // xapp
        0x7861_7070: Row("/Applications", "/Applications", "/Applications", "/Applications"),
        // xdoc
        0x7864_6F63: Row("/Library/Documentation", "/Library/Documentation", "/Library/Documentation", "/Library/Documentation"),
        // xlib
        0x786C_6962: Row("/Library", "/Library", "/Library", "/Library"),
        // µdoc
        0xB564_6F63: Row("~/Music", nil, nil, "~/Music"),
        // ƒhlp
        0xC468_6C70: Row("/Library/Documentation/Help", "/Library/Documentation/Help", "/Library/Documentation/Help", nil),
        // ƒnet
        0xC46E_6574: Row(nil, nil, "/Library/Internet Plug-Ins", "~/Library/Internet Plug-Ins"),
        // ƒscr
        0xC473_6372: Row("/System/Library/ScriptingAdditions", "/System/Library/ScriptingAdditions", "/Library/ScriptingAdditions", nil),
    ]

    /// The types that have a number and no folder.
    static let unplaced: [UInt32] = [
        0x6165_78C4, 0x6170_7072, 0x6170_7374, 0x6173_74C4, 0x6175_7468, 0x6272_6467, 0x6361_7262, 0x6363_6D6D, 0x6370_7266,
        0x6373_6372, 0x6461_7070, 0x6464_6F63, 0x6465_7668, 0x6469_6374, 0x646F_636B, 0x6470_6C67, 0x6662_6366, 0x6662_6378,
        0x666C_6E74, 0x666C_6F77, 0x666E_6473, 0x6676_6F63, 0x696D_6F76, 0x696D_7069, 0x696D_7365, 0x696E_6478, 0x696E_7074,
        0x6973_7364, 0x6973_7366, 0x6D61_6E67, 0x6F64_7374, 0x7072_6E74, 0x7174_6578, 0x7261_7070, 0x7264_6F63, 0x7273_7672,
        0x7363_6368, 0x7364_736B, 0x7368_6172, 0x7369_7465, 0x736E_6473, 0x7370_6B69, 0x7370_6F74, 0x7468_6D65, 0x7674_6D70,
        0x7763_6D70, 0x7764_6774, 0x7864_6576, 0x786D_6163, 0xC46C_6962, 0xC46D_6F64, 0xC474_6578
    ]
}
