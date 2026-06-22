import CoreModels
import Foundation
import Utilities

struct PublicSeedDataset {
    var entities: [Entity]
    var components: [Component]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> PublicSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()
        let source = SourceDocument(
            id: "source:ans:online-buyers-guide",
            title: "ANS Online Buyers Guide",
            sourceType: .directory,
            publisher: "American Nuclear Society",
            accessDate: accessDate,
            url: URL(string: "https://www.ans.org/news/bg"),
            licenseNote: "Open web directory metadata; source documents are not bundled.",
            trustLevel: 60
        )

        let component = Component(
            id: "component:nuclear-supply-chain-services",
            name: "Nuclear supply chain services",
            systemArea: "Directory category",
            description: "General supplier-directory capability marker from public nuclear buyers guides."
        )

        let companies = [
            "Scientific Sales, Inc.",
            "Goodway Technologies",
            "Paragon Energy Solutions",
            "NAC International Inc.",
            "Presray Corp.",
            "Framatome Inc.",
            "Element Nuclear (NTS Labs)",
            "Alphasource, Inc.",
            "Park Nuclear Power Generation Solutions",
            "Bot Engineering Ltd",
            "NUCON International, Inc.",
            "I.C.E. Service Group, Inc.",
            "Underwater Construction Corp.",
            "Reuter-Stokes",
            "Schweitzer Engineering Laboratories",
            "Netzsch Instruments North America LLC",
            "Scot Forge Company",
            "Urenco USA (UUSA)",
            "MarShield Radiation Shielding",
            "Prysmian Cables & Systems USA, LLC",
            "T&T Enterprises",
            "Alpha-Omega Services, Inc.",
            "Skolnik Industries",
            "Curtiss-Wright",
            "Westinghouse Electric Co. LLC",
            "Schutte and Koerting",
            "Quantum Containment Systems",
            "Barnhart Nuclear Services",
            "Paragon Semiconductor Technology Lighting Inc.",
            "F&J Specialty Products, Inc.",
            "Remote Ocean Systems (ROS)",
            "WMG, Inc.",
            "Brokk Inc.",
            "Holtec International",
            "Preferred Engineering Corp.",
            "Precision Custom Components, LLC",
            "Radiation Safety & Control Services, Inc.",
            "DuBose National Energy Services, Inc.",
            "SSM Industries, Inc.",
            "Constellation PowerLabs",
            "Reef Industries, Inc.",
            "WM Symposia",
            "Aerofin",
            "Adapt Laser",
            "UniTech Services Group, Inc.",
            "Integrated Global Services (IGS)",
            "American DND Inc.",
            "Strategic Packaging Systems",
            "LND, Inc.",
            "TMMC (Toxco Materials Management Center)",
            "Attention IT, Inc.",
            "Hartford Steam Boiler",
            "Champion Specialty Services",
            "G.D. Barri & Associates, Inc.",
            "James C. White Company, Inc.",
            "System One",
            "Zetec, Inc.",
            "Valcor Engineering Corp.",
            "Orano Federal Services",
            "HI-Q Environmental Products Co., Inc.",
            "General Atomics Electromagnetic Systems",
            "PacTec, Inc.",
            "Mirion Technologies, Inc.",
            "EnergySolutions"
        ]

        let entities = companies.map { name in
            Entity(
                id: Slug.entityID(name: name, type: .company),
                canonicalName: name,
                entityType: .company,
                publicStatus: publicStatus(for: name),
                ticker: ticker(for: name)?.symbol,
                exchange: ticker(for: name)?.exchange,
                description: "Listed in the ANS Online Buyers Guide supplier directory.",
                nuclearExposureNote: "Public directory listing only; review company-specific sources before treating this as a supplier relationship.",
                evidenceStrength: 60,
                componentCriticality: 40,
                investabilityNote: "Directory seed for further research, not an investment recommendation.",
                openQuestions: "Which direct regulator, filing, certification, or contract evidence supports this company?"
            )
        }

        let relationships = entities.map { entity in
            Relationship(
                id: "rel:ans-bg:\(Slug.make(entity.canonicalName))",
                subjectEntityID: entity.id,
                predicate: .listedCapability,
                objectComponentID: component.id,
                relationshipScope: "public_seed",
                confidenceScore: 50,
                reviewStatus: .accepted
            )
        }

        let evidence = relationships.map { relationship in
            Evidence(
                id: "evidence:\(relationship.id)",
                relationshipID: relationship.id,
                sourceID: source.id,
                evidenceType: .industryDirectory,
                quote: "Listed in ANS Online Buyers Guide featured supplier results."
            )
        }

        return PublicSeedDataset(
            entities: entities,
            components: [component],
            sources: [source],
            relationships: relationships,
            evidence: evidence
        )
    }

    private static func publicStatus(for name: String) -> PublicStatus {
        ticker(for: name) == nil ? .unknown : .public
    }

    private static func ticker(for name: String) -> (symbol: String, exchange: String)? {
        switch name {
        case "Curtiss-Wright":
            return ("CW", "NYSE")
        case "Mirion Technologies, Inc.":
            return ("MIR", "NYSE")
        default:
            return nil
        }
    }
}
