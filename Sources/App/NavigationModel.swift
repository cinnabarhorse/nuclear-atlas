import Foundation

@MainActor
final class NavigationModel: ObservableObject {
    @Published var selectedEntityID: String?
    @Published var selectedRelationshipID: String?
}
