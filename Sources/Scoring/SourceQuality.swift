import CoreModels
import Foundation

public enum SourceQuality {
    public static func trustLevel(for type: SourceType) -> Int {
        switch type {
        case .regulator, .standardsBody:
            90
        case .filing:
            85
        case .pressRelease, .directory:
            60
        case .companyWebsite:
            55
        case .article:
            45
        case .userNote:
            15
        case .demo:
            5
        }
    }

    public static func label(for trustLevel: Int) -> String {
        switch trustLevel {
        case 80...100:
            "High"
        case 50...79:
            "Medium"
        case 20...49:
            "Low"
        default:
            "Demo or unverified"
        }
    }
}
