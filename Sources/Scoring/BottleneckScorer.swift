import Foundation

public struct BottleneckScorer: Sendable {
    public init() {}

    public func score(componentCriticality: Int?, evidenceStrength: Int?, supplierCount: Int) -> Int {
        let criticality = componentCriticality ?? 50
        let evidence = evidenceStrength ?? 50
        let scarcity = max(0, min(50, 50 - min(supplierCount, 50)))
        return max(0, min(100, Int(Double(criticality) * 0.45 + Double(evidence) * 0.25 + Double(scarcity) * 0.60)))
    }
}
