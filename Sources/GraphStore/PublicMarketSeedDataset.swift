import CoreModels
import Foundation
import Utilities

struct PublicMarketSeedDataset {
    static let scope = "public_market_metadata"
    static let sourceID = "source:sec:company-tickers-exchange"
    static let listingCount = listings.count
    static let minimumRelationshipCount = listings.count

    var entities: [Entity]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> PublicMarketSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()
        let source = SourceDocument(
            id: sourceID,
            title: "SEC company_tickers_exchange.json",
            sourceType: .regulator,
            publisher: "U.S. Securities and Exchange Commission",
            accessDate: accessDate,
            url: URL(string: "https://www.sec.gov/files/company_tickers_exchange.json"),
            licenseNote: "Public SEC company ticker and exchange metadata; source document is not bundled.",
            trustLevel: 85
        )

        let companyEntities = listings.map { listing in
            Entity(
                id: listing.companyEntityID,
                canonicalName: listing.companyName,
                entityType: .company,
                publicStatus: .public,
                ticker: listing.ticker,
                exchange: listing.exchange
            )
        }

        let securityEntities = listings.map { listing in
            Entity(
                id: listing.securityEntityID,
                canonicalName: listing.securityName,
                entityType: .security,
                publicStatus: .public,
                ticker: listing.ticker,
                exchange: listing.exchange,
                description: "SEC public company ticker/exchange metadata for \(listing.secName).",
                evidenceStrength: 85
            )
        }

        let relationships = listings.map { listing in
            Relationship(
                id: listing.relationshipID,
                subjectEntityID: listing.companyEntityID,
                predicate: .mentions,
                objectEntityID: listing.securityEntityID,
                relationshipScope: scope,
                confidenceScore: 75,
                reviewStatus: .accepted
            )
        }

        let evidence = listings.map { listing in
            Evidence(
                id: "evidence:\(listing.relationshipID)",
                relationshipID: listing.relationshipID,
                sourceID: sourceID,
                evidenceType: .companyFiling,
                quote: "SEC company_tickers_exchange.json lists \(listing.secName) with ticker \(listing.ticker) on \(listing.exchange).",
                sectionTitle: "Company ticker and exchange metadata"
            )
        }

        return PublicMarketSeedDataset(
            entities: companyEntities + securityEntities,
            sources: [source],
            relationships: relationships,
            evidence: evidence
        )
    }
}

private struct PublicMarketListing {
    let companyEntityID: String
    let companyName: String
    let securityEntityID: String
    let securityName: String
    let cik: String
    let secName: String
    let ticker: String
    let exchange: String

    var relationshipID: String {
        "rel:sec-ticker:\(cik):\(ticker.lowercased())"
    }
}

private let listings: [PublicMarketListing] = [
    .init(companyEntityID: "company:aecon", companyName: "AECON", securityEntityID: "security:aegxf-listed-security", securityName: "AEGXF listed security", cik: "1309167", secName: "Aecon Group Inc.", ticker: "AEGXF", exchange: "OTC"),
    .init(companyEntityID: "company:bwx-technologies-inc", companyName: "BWX Technologies, Inc.", securityEntityID: "security:bwxt-listed-security", securityName: "BWXT listed security", cik: "1486957", secName: "BWX Technologies, Inc.", ticker: "BWXT", exchange: "NYSE"),
    .init(companyEntityID: "company:centrus-energy-corp", companyName: "Centrus Energy Corp.", securityEntityID: "security:leu-listed-security", securityName: "LEU listed security", cik: "1065059", secName: "CENTRUS ENERGY CORP", ticker: "LEU", exchange: "NYSE"),
    .init(companyEntityID: "company:curtiss-wright", companyName: "Curtiss-Wright", securityEntityID: "security:cw-listed-security", securityName: "CW listed security", cik: "26324", secName: "CURTISS WRIGHT CORP", ticker: "CW", exchange: "NYSE"),
    .init(companyEntityID: "company:deep-fission", companyName: "Deep Fission", securityEntityID: "security:fisn-listed-security", securityName: "FISN listed security", cik: "1918102", secName: "DEEP FISSION, INC.", ticker: "FISN", exchange: "Nasdaq"),
    .init(companyEntityID: "company:enersys", companyName: "EnerSys", securityEntityID: "security:ens-listed-security", securityName: "ENS listed security", cik: "1289308", secName: "EnerSys", ticker: "ENS", exchange: "NYSE"),
    .init(companyEntityID: "company:genasys-inc", companyName: "Genasys Inc.", securityEntityID: "security:gnss-listed-security", securityName: "GNSS listed security", cik: "924383", secName: "Genasys Inc.", ticker: "GNSS", exchange: "Nasdaq"),
    .init(companyEntityID: "company:hadron-energy-inc", companyName: "Hadron Energy, Inc.", securityEntityID: "security:hdrn-listed-security", securityName: "HDRN listed security", cik: "2023730", secName: "Hadron Energy, Inc.", ticker: "HDRN", exchange: "Nasdaq"),
    .init(companyEntityID: "company:ihi-corporation", companyName: "IHI Corporation", securityEntityID: "security:ihicf-listed-security", securityName: "IHICF listed security", cik: "1567526", secName: "IHI Corporation/ADR", ticker: "IHICF", exchange: "OTC"),
    .init(companyEntityID: "company:laser-photonics", companyName: "Laser Photonics", securityEntityID: "security:lase-listed-security", securityName: "LASE listed security", cik: "1807887", secName: "Laser Photonics Corp", ticker: "LASE", exchange: "Nasdaq"),
    .init(companyEntityID: "company:leonardo-drs-inc", companyName: "Leonardo DRS, Inc.", securityEntityID: "security:drs-listed-security", securityName: "DRS listed security", cik: "1833756", secName: "Leonardo DRS, Inc.", ticker: "DRS", exchange: "Nasdaq"),
    .init(companyEntityID: "company:lightbridge-corporation", companyName: "Lightbridge Corporation", securityEntityID: "security:ltbr-listed-security", securityName: "LTBR listed security", cik: "1084554", secName: "LIGHTBRIDGE Corp", ticker: "LTBR", exchange: "Nasdaq"),
    .init(companyEntityID: "company:mirion-technologies-inc", companyName: "Mirion Technologies, Inc.", securityEntityID: "security:mir-listed-security", securityName: "MIR listed security", cik: "1809987", secName: "Mirion Technologies, Inc.", ticker: "MIR", exchange: "NYSE"),
    .init(companyEntityID: "company:perma-fix-environmental-services-inc", companyName: "Perma-Fix Environmental Services, Inc.", securityEntityID: "security:pesi-listed-security", securityName: "PESI listed security", cik: "891532", secName: "PERMA FIX ENVIRONMENTAL SERVICES INC", ticker: "PESI", exchange: "Nasdaq"),
    .init(companyEntityID: "company:radnostix", companyName: "Radnostix", securityEntityID: "security:inis-listed-security", securityName: "INIS listed security", cik: "1038277", secName: "RADNOSTIX INC", ticker: "INIS", exchange: "OTC"),
    .init(companyEntityID: "company:republic-services", companyName: "Republic Services", securityEntityID: "security:rsg-listed-security", securityName: "RSG listed security", cik: "1060391", secName: "REPUBLIC SERVICES, INC.", ticker: "RSG", exchange: "NYSE"),
    .init(companyEntityID: "company:revvity", companyName: "Revvity", securityEntityID: "security:rvty-listed-security", securityName: "RVTY listed security", cik: "31791", secName: "REVVITY, INC.", ticker: "RVTY", exchange: "NYSE"),
    .init(companyEntityID: "company:southern-company", companyName: "Southern Company", securityEntityID: "security:so-listed-security", securityName: "SO listed security", cik: "92122", secName: "SOUTHERN CO", ticker: "SO", exchange: "NYSE"),
    .init(companyEntityID: "company:tetra-tech-inc", companyName: "Tetra Tech Inc.", securityEntityID: "security:ttek-listed-security", securityName: "TTEK listed security", cik: "831641", secName: "TETRA TECH INC", ticker: "TTEK", exchange: "Nasdaq"),
    .init(companyEntityID: "company:thermo-fisher-scientific", companyName: "Thermo Fisher Scientific", securityEntityID: "security:tmo-listed-security", securityName: "TMO listed security", cik: "97745", secName: "THERMO FISHER SCIENTIFIC INC.", ticker: "TMO", exchange: "NYSE")
]
