import CoreModels
import Foundation
import Utilities

struct IAEAPRISSeedDataset {
    static let scope = "iaea_pris_project_reference"
    static let sourceID = "source:iaea-pris:united-states-country-statistics"
    static let sourceEntityID = "source_document:iaea-pris-united-states-reactor-statistics"
    static let minimumRelationshipCount = reactorRows.count

    var entities: [Entity]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> IAEAPRISSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()
        let source = SourceDocument(
            id: sourceID,
            title: "IAEA PRIS United States country reactor statistics",
            sourceType: .regulator,
            publisher: "International Atomic Energy Agency",
            accessDate: accessDate,
            url: URL(string: "https://pris.iaea.org/PRIS/CountryStatistics/CountryDetails.aspx?current=US"),
            licenseNote: "Official IAEA PRIS country reactor statistics metadata; page contents are not bundled.",
            trustLevel: 86
        )
        let sourceEntity = Entity(
            id: sourceEntityID,
            canonicalName: "IAEA PRIS United States Reactor Statistics",
            entityType: .sourceDocument,
            countryCode: "US",
            description: "Source-document node for IAEA PRIS United States reactor statistics.",
            nuclearExposureNote: "Project-reference source for reactor status and capacity context.",
            evidenceStrength: 86,
            componentCriticality: 72,
            investabilityNote: "Use PRIS as a reactor/project context source, then validate company-specific exposure separately.",
            openQuestions: "Which PRIS reactor rows have complete owner, operator, contractor, and component supplier trails?"
        )

        let relationships = reactorRows.map { row in
            Relationship(
                id: row.relationshipID,
                subjectEntityID: sourceEntityID,
                predicate: .mentions,
                objectEntityID: row.projectEntityID,
                relationshipScope: scope,
                confidenceScore: 86,
                reviewStatus: .accepted,
                firstSeenDate: DateParsing.date(row.gridConnectionDateString),
                lastSeenDate: accessDate
            )
        }
        let evidence = reactorRows.map { row in
            Evidence(
                id: "evidence:\(row.relationshipID)",
                relationshipID: row.relationshipID,
                sourceID: sourceID,
                evidenceType: .regulatoryInspection,
                quote: "IAEA PRIS country statistics list \(row.prisName) as an operational \(row.reactorType) reactor at \(row.location) with \(row.netCapacityMWe) MW net capacity and \(row.grossCapacityMWe) MW gross capacity.",
                sectionTitle: "Country reactor statistics"
            )
        }

        return IAEAPRISSeedDataset(
            entities: [sourceEntity],
            sources: [source],
            relationships: relationships,
            evidence: evidence
        )
    }
}

private struct PRISReactorRow {
    let prisName: String
    let projectEntityID: String
    let reactorType: String
    let location: String
    let netCapacityMWe: Int
    let grossCapacityMWe: Int
    let gridConnectionDateString: String

    var relationshipID: String {
        "rel:iaea-pris:\(Slug.make(prisName))"
    }
}

private let reactorRows: [PRISReactorRow] = [
    PRISReactorRow(
        prisName: "VOGTLE-3",
        projectEntityID: "reactor_project:vogtle-unit-3",
        reactorType: "PWR",
        location: "Waynesboro",
        netCapacityMWe: 1117,
        grossCapacityMWe: 1250,
        gridConnectionDateString: "2023-03-31"
    ),
    PRISReactorRow(
        prisName: "VOGTLE-4",
        projectEntityID: "reactor_project:vogtle-unit-4",
        reactorType: "PWR",
        location: "Waynesboro",
        netCapacityMWe: 1117,
        grossCapacityMWe: 1250,
        gridConnectionDateString: "2024-03-06"
    )
]
