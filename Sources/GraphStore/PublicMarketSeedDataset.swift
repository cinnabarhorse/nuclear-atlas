import CoreModels
import Foundation
import Utilities

struct PublicMarketSeedDataset {
    static let scope = "public_market_metadata"
    static let sourceID = "source:sec:company-tickers-exchange"
    static let exposureSourceID = "source:public-market:curated-exposure-mapping"
    static let listingCount = listings.count
    static let exposureCount = parentExposures.count
    static let minimumRelationshipCount = Set(
        listings.map(\.relationshipID)
            + parentExposures.flatMap { [$0.securityRelationshipID, $0.exposureRelationshipID] }
    ).count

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
        let exposureSource = SourceDocument(
            id: exposureSourceID,
            title: "Curated public parent exposure mappings",
            sourceType: .userNote,
            publisher: "Nuclear Supply Atlas contributors",
            accessDate: accessDate,
            licenseNote: "Contributor-created public-market research leads. These rows indicate ticker-linked exposure candidates, not legal ownership proof.",
            trustLevel: 35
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
        let exposureIssuerEntities = parentExposures.map { exposure in
            Entity(
                id: exposure.issuerEntityID,
                canonicalName: exposure.issuerName,
                entityType: .company,
                publicStatus: .public,
                ticker: exposure.ticker,
                exchange: exposure.exchange,
                nuclearExposureNote: "Ticker-linked parent or brand exposure candidate for supplier research.",
                evidenceStrength: 55,
                investabilityNote: "Public parent exposure lead; verify issuer/subsidiary linkage before investment use."
            )
        }

        let securityEntities = (listings.map { listing in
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
        } + parentExposures.map { exposure in
            Entity(
                id: exposure.securityEntityID,
                canonicalName: exposure.securityName,
                entityType: .security,
                publicStatus: .public,
                ticker: exposure.ticker,
                exchange: exposure.exchange,
                description: "SEC public company ticker/exchange metadata for \(exposure.secName).",
                evidenceStrength: 85
            )
        })

        let directRelationships = listings.map { listing in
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
        let exposureSecurityRelationships = parentExposures.map { exposure in
            Relationship(
                id: exposure.securityRelationshipID,
                subjectEntityID: exposure.issuerEntityID,
                predicate: .mentions,
                objectEntityID: exposure.securityEntityID,
                relationshipScope: scope,
                confidenceScore: 75,
                reviewStatus: .accepted
            )
        }
        let exposureRelationships = parentExposures.map { exposure in
            Relationship(
                id: exposure.exposureRelationshipID,
                subjectEntityID: exposure.issuerEntityID,
                predicate: .mentions,
                objectEntityID: exposure.supplierEntityID,
                relationshipScope: scope,
                confidenceScore: 55,
                reviewStatus: .needsReview
            )
        }

        let directEvidence = listings.map { listing in
            Evidence(
                id: "evidence:\(listing.relationshipID)",
                relationshipID: listing.relationshipID,
                sourceID: sourceID,
                evidenceType: .companyFiling,
                quote: "SEC company_tickers_exchange.json lists \(listing.secName) with ticker \(listing.ticker) on \(listing.exchange).",
                sectionTitle: "Company ticker and exchange metadata"
            )
        }
        let exposureSecurityEvidence = parentExposures.map { exposure in
            Evidence(
                id: "evidence:\(exposure.securityRelationshipID)",
                relationshipID: exposure.securityRelationshipID,
                sourceID: sourceID,
                evidenceType: .companyFiling,
                quote: "SEC company_tickers_exchange.json lists \(exposure.secName) with ticker \(exposure.ticker) on \(exposure.exchange).",
                sectionTitle: "Company ticker and exchange metadata"
            )
        }
        let exposureEvidence = parentExposures.map { exposure in
            Evidence(
                id: "evidence:\(exposure.exposureRelationshipID)",
                relationshipID: exposure.exposureRelationshipID,
                sourceID: exposureSourceID,
                evidenceType: .userNote,
                quote: "Curated public-market exposure lead: \(exposure.supplierName) is tracked against \(exposure.issuerName) because \(exposure.matchBasis).",
                sectionTitle: "Ticker-linked supplier exposure lead"
            )
        }

        return PublicMarketSeedDataset(
            entities: uniqueEntities(companyEntities + exposureIssuerEntities + securityEntities),
            sources: [source, exposureSource],
            relationships: directRelationships + exposureSecurityRelationships + exposureRelationships,
            evidence: directEvidence + exposureSecurityEvidence + exposureEvidence
        )
    }

    private static func uniqueEntities(_ entities: [Entity]) -> [Entity] {
        var seen: Set<String> = []
        var unique: [Entity] = []
        for entity in entities where !seen.contains(entity.id) {
            seen.insert(entity.id)
            unique.append(entity)
        }
        return unique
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

private struct PublicMarketExposure {
    let issuerEntityID: String
    let issuerName: String
    let securityEntityID: String
    let securityName: String
    let cik: String
    let secName: String
    let ticker: String
    let exchange: String
    let supplierEntityID: String
    let supplierName: String
    let matchBasis: String

    var securityRelationshipID: String {
        "rel:sec-ticker:\(cik):\(ticker.lowercased())"
    }

    var exposureRelationshipID: String {
        "rel:public-market-exposure:\(ticker.lowercased()):\(Slug.stableHex(supplierEntityID))"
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

private let parentExposures: [PublicMarketExposure] = [
    .init(issuerEntityID: "company:abb-ltd", issuerName: "ABB Ltd", securityEntityID: "security:abbny-listed-security", securityName: "ABBNY listed security", cik: "1091587", secName: "ABB LTD", ticker: "ABBNY", exchange: "OTC", supplierEntityID: "company:abb-inc", supplierName: "ABB Inc.", matchBasis: "the bundled supplier name carries the ABB brand and SEC metadata lists ABB LTD as a public issuer"),
    .init(issuerEntityID: "company:ats-corp", issuerName: "ATS Corp", securityEntityID: "security:ats-listed-security", securityName: "ATS listed security", cik: "1394832", secName: "ATS Corp /ATS", ticker: "ATS", exchange: "NYSE", supplierEntityID: "company:ats-industrial-automation-inc-nuclear-uk", supplierName: "ATS Industrial Automation, Inc. - Nuclear (UK)", matchBasis: "the bundled supplier name carries the ATS Industrial Automation brand and SEC metadata lists ATS Corp as a public issuer"),
    .init(issuerEntityID: "company:ats-corp", issuerName: "ATS Corp", securityEntityID: "security:ats-listed-security", securityName: "ATS listed security", cik: "1394832", secName: "ATS Corp /ATS", ticker: "ATS", exchange: "NYSE", supplierEntityID: "company:ats-industrial-automation-inc-nuclear-usa", supplierName: "ATS Industrial Automation, Inc. - Nuclear (USA)", matchBasis: "the bundled supplier name carries the ATS Industrial Automation brand and SEC metadata lists ATS Corp as a public issuer"),
    .init(issuerEntityID: "company:ats-corp", issuerName: "ATS Corp", securityEntityID: "security:ats-listed-security", securityName: "ATS listed security", cik: "1394832", secName: "ATS Corp /ATS", ticker: "ATS", exchange: "NYSE", supplierEntityID: "company:ats-industrial-automation-inc-nuclear-canada", supplierName: "ATS Industrial Automation, Inc. Nuclear (Canada)", matchBasis: "the bundled supplier name carries the ATS Industrial Automation brand and SEC metadata lists ATS Corp as a public issuer"),
    .init(issuerEntityID: "company:constellation-energy-corp", issuerName: "Constellation Energy Corp", securityEntityID: "security:ceg-listed-security", securityName: "CEG listed security", cik: "1868275", secName: "Constellation Energy Corp", ticker: "CEG", exchange: "Nasdaq", supplierEntityID: "company:constellation-powerlabs", supplierName: "Constellation PowerLabs", matchBasis: "the bundled supplier name carries the Constellation brand and SEC metadata lists Constellation Energy Corp as a public issuer"),
    .init(issuerEntityID: "company:crane-co", issuerName: "Crane Co", securityEntityID: "security:cr-listed-security", securityName: "CR listed security", cik: "1944013", secName: "Crane Co", ticker: "CR", exchange: "NYSE", supplierEntityID: "company:crane-nuclear-pft-corp", supplierName: "Crane Nuclear PFT Corp.", matchBasis: "the bundled supplier name carries the Crane brand and SEC metadata lists Crane Co as a public issuer"),
    .init(issuerEntityID: "company:curtiss-wright", issuerName: "Curtiss-Wright", securityEntityID: "security:cw-listed-security", securityName: "CW listed security", cik: "26324", secName: "CURTISS WRIGHT CORP", ticker: "CW", exchange: "NYSE", supplierEntityID: "company:curtiss-wright-electro-mechanical-systems-summerville-sc", supplierName: "Curtiss-Wright Electro-Mechanical Systems - Summerville, SC", matchBasis: "the bundled certificate-holder name carries the Curtiss-Wright brand and SEC metadata lists Curtiss-Wright as a public issuer"),
    .init(issuerEntityID: "company:curtiss-wright", issuerName: "Curtiss-Wright", securityEntityID: "security:cw-listed-security", securityName: "CW listed security", cik: "26324", secName: "CURTISS WRIGHT CORP", ticker: "CW", exchange: "NYSE", supplierEntityID: "company:curtiss-wright-nuclear", supplierName: "Curtiss-Wright Nuclear", matchBasis: "the bundled supplier name carries the Curtiss-Wright brand and SEC metadata lists Curtiss-Wright as a public issuer"),
    .init(issuerEntityID: "company:curtiss-wright", issuerName: "Curtiss-Wright", securityEntityID: "security:cw-listed-security", securityName: "CW listed security", cik: "26324", secName: "CURTISS WRIGHT CORP", ticker: "CW", exchange: "NYSE", supplierEntityID: "company:enertech-a-business-unit-of-curtiss-wright-flow-control-company", supplierName: "Enertech, a business unit of Curtiss-Wright Flow Control Company", matchBasis: "the bundled certificate-holder name explicitly says it is a Curtiss-Wright business unit and SEC metadata lists Curtiss-Wright as a public issuer"),
    .init(issuerEntityID: "company:curtiss-wright", issuerName: "Curtiss-Wright", securityEntityID: "security:cw-listed-security", securityName: "CW listed security", cik: "26324", secName: "CURTISS WRIGHT CORP", ticker: "CW", exchange: "NYSE", supplierEntityID: "company:curtiss-wright-flow-control-services-llc", supplierName: "Curtiss-Wright Flow Control Services, LLC.", matchBasis: "the bundled certificate-holder name carries the Curtiss-Wright brand and SEC metadata lists Curtiss-Wright as a public issuer"),
    .init(issuerEntityID: "company:emerson-electric-co", issuerName: "Emerson Electric Co", securityEntityID: "security:emr-listed-security", securityName: "EMR listed security", cik: "32604", secName: "EMERSON ELECTRIC CO", ticker: "EMR", exchange: "NYSE", supplierEntityID: "company:emerson-crosby-valve-llc", supplierName: "Emerson - Crosby Valve LLC", matchBasis: "the bundled supplier name carries the Emerson brand and SEC metadata lists Emerson Electric Co as a public issuer"),
    .init(issuerEntityID: "company:emerson-electric-co", issuerName: "Emerson Electric Co", securityEntityID: "security:emr-listed-security", securityName: "EMR listed security", cik: "32604", secName: "EMERSON ELECTRIC CO", ticker: "EMR", exchange: "NYSE", supplierEntityID: "company:emerson-fisher-valves", supplierName: "Emerson - Fisher Valves", matchBasis: "the bundled supplier name carries the Emerson brand and SEC metadata lists Emerson Electric Co as a public issuer"),
    .init(issuerEntityID: "company:emerson-electric-co", issuerName: "Emerson Electric Co", securityEntityID: "security:emr-listed-security", securityName: "EMR listed security", cik: "32604", secName: "EMERSON ELECTRIC CO", ticker: "EMR", exchange: "NYSE", supplierEntityID: "company:fisher-controls-international-llc", supplierName: "Fisher Controls International LLC", matchBasis: "the bundled certificate-holder name carries the Fisher valve brand and is tracked as an Emerson public-parent research lead"),
    .init(issuerEntityID: "company:emerson-electric-co", issuerName: "Emerson Electric Co", securityEntityID: "security:emr-listed-security", securityName: "EMR listed security", cik: "32604", secName: "EMERSON ELECTRIC CO", ticker: "EMR", exchange: "NYSE", supplierEntityID: "company:crosby-valve-llc", supplierName: "Crosby Valve, LLC", matchBasis: "the bundled certificate-holder name carries the Crosby valve brand and is tracked as an Emerson public-parent research lead"),
    .init(issuerEntityID: "company:emerson-electric-co", issuerName: "Emerson Electric Co", securityEntityID: "security:emr-listed-security", securityName: "EMR listed security", cik: "32604", secName: "EMERSON ELECTRIC CO", ticker: "EMR", exchange: "NYSE", supplierEntityID: "company:emerson-process-management-sas", supplierName: "Emerson Process Management SAS", matchBasis: "the bundled certificate-holder name carries the Emerson brand and SEC metadata lists Emerson Electric Co as a public issuer"),
    .init(issuerEntityID: "company:flowserve-corp", issuerName: "Flowserve Corp", securityEntityID: "security:fls-listed-security", securityName: "FLS listed security", cik: "30625", secName: "FLOWSERVE CORP", ticker: "FLS", exchange: "NYSE", supplierEntityID: "company:flowserve-flow-control-div", supplierName: "Flowserve Flow Control Div.", matchBasis: "the bundled supplier name carries the Flowserve brand and SEC metadata lists Flowserve Corp as a public issuer"),
    .init(issuerEntityID: "company:flowserve-corp", issuerName: "Flowserve Corp", securityEntityID: "security:fls-listed-security", securityName: "FLS listed security", cik: "30625", secName: "FLOWSERVE CORP", ticker: "FLS", exchange: "NYSE", supplierEntityID: "company:flowserve-corporation-pump-division", supplierName: "Flowserve Corporation Pump Division", matchBasis: "the bundled certificate-holder name carries the Flowserve brand and SEC metadata lists Flowserve Corp as a public issuer"),
    .init(issuerEntityID: "company:flowserve-corp", issuerName: "Flowserve Corp", securityEntityID: "security:fls-listed-security", securityName: "FLS listed security", cik: "30625", secName: "FLOWSERVE CORP", ticker: "FLS", exchange: "NYSE", supplierEntityID: "company:flowserve-korea-ltd", supplierName: "Flowserve Korea Ltd.", matchBasis: "the bundled certificate-holder name carries the Flowserve brand and SEC metadata lists Flowserve Corp as a public issuer"),
    .init(issuerEntityID: "company:flowserve-corp", issuerName: "Flowserve Corp", securityEntityID: "security:fls-listed-security", securityName: "FLS listed security", cik: "30625", secName: "FLOWSERVE CORP", ticker: "FLS", exchange: "NYSE", supplierEntityID: "company:flowserve-us-company", supplierName: "Flowserve US Company", matchBasis: "the bundled certificate-holder name carries the Flowserve brand and SEC metadata lists Flowserve Corp as a public issuer"),
    .init(issuerEntityID: "company:fluor-corp", issuerName: "Fluor Corp", securityEntityID: "security:flr-listed-security", securityName: "FLR listed security", cik: "1124198", secName: "FLUOR CORP", ticker: "FLR", exchange: "NYSE", supplierEntityID: "company:fluor-enterprises-inc", supplierName: "Fluor Enterprises Inc.", matchBasis: "the bundled certificate-holder name carries the Fluor brand and SEC metadata lists Fluor Corp as a public issuer"),
    .init(issuerEntityID: "company:ge-vernova-inc", issuerName: "GE Vernova Inc.", securityEntityID: "security:gev-listed-security", securityName: "GEV listed security", cik: "1996810", secName: "GE Vernova Inc.", ticker: "GEV", exchange: "NYSE", supplierEntityID: "company:ge-vernova-hitachi-nuclear-energy", supplierName: "GE Vernova Hitachi Nuclear Energy", matchBasis: "the bundled supplier and certificate-holder names carry the GE Vernova brand and SEC metadata lists GE Vernova as a public issuer"),
    .init(issuerEntityID: "company:ge-vernova-inc", issuerName: "GE Vernova Inc.", securityEntityID: "security:gev-listed-security", securityName: "GEV listed security", cik: "1996810", secName: "GE Vernova Inc.", ticker: "GEV", exchange: "NYSE", supplierEntityID: "company:hitachi-ge-vernova-nuclear-energy-ltd", supplierName: "Hitachi GE Vernova Nuclear Energy, Ltd.", matchBasis: "the bundled certificate-holder name carries the GE Vernova brand and SEC metadata lists GE Vernova as a public issuer"),
    .init(issuerEntityID: "company:hitachi-ltd", issuerName: "Hitachi Ltd", securityEntityID: "security:hthiy-listed-security", securityName: "HTHIY listed security", cik: "47710", secName: "HITACHI LTD", ticker: "HTHIY", exchange: "OTC", supplierEntityID: "company:hitachi-ge-vernova-nuclear-energy-ltd", supplierName: "Hitachi GE Vernova Nuclear Energy, Ltd.", matchBasis: "the bundled certificate-holder name carries the Hitachi brand and SEC metadata lists Hitachi Ltd as a public issuer"),
    .init(issuerEntityID: "company:itt-inc", issuerName: "ITT Inc.", securityEntityID: "security:itt-listed-security", securityName: "ITT listed security", cik: "216228", secName: "ITT INC.", ticker: "ITT", exchange: "NYSE", supplierEntityID: "company:itt-engineered-valves-llc", supplierName: "ITT Engineered Valves, LLC", matchBasis: "the bundled certificate-holder name carries the ITT brand and SEC metadata lists ITT Inc. as a public issuer"),
    .init(issuerEntityID: "company:jacobs-solutions-inc", issuerName: "Jacobs Solutions Inc.", securityEntityID: "security:j-listed-security", securityName: "J listed security", cik: "52988", secName: "JACOBS SOLUTIONS INC.", ticker: "J", exchange: "NYSE", supplierEntityID: "company:jacobs", supplierName: "Jacobs", matchBasis: "the bundled supplier name carries the Jacobs brand and SEC metadata lists Jacobs Solutions as a public issuer"),
    .init(issuerEntityID: "company:lincoln-electric-holdings-inc", issuerName: "Lincoln Electric Holdings Inc.", securityEntityID: "security:leco-listed-security", securityName: "LECO listed security", cik: "59527", secName: "LINCOLN ELECTRIC HOLDINGS INC", ticker: "LECO", exchange: "Nasdaq", supplierEntityID: "company:baker-industries-a-lincoln-electric-company", supplierName: "Baker Industries, a Lincoln Electric Company", matchBasis: "the bundled supplier name explicitly says it is a Lincoln Electric company and SEC metadata lists Lincoln Electric Holdings as a public issuer"),
    .init(issuerEntityID: "company:nuscale-power-corp", issuerName: "NuScale Power Corp", securityEntityID: "security:smr-listed-security", securityName: "SMR listed security", cik: "1822966", secName: "NUSCALE POWER Corp", ticker: "SMR", exchange: "NYSE", supplierEntityID: "company:nuscale-power-llc", supplierName: "NuScale Power, LLC", matchBasis: "the bundled certificate-holder name carries the NuScale brand and SEC metadata lists NuScale Power Corp as a public issuer"),
    .init(issuerEntityID: "company:prysmian-s-p-a", issuerName: "Prysmian S.p.A.", securityEntityID: "security:prymf-listed-security", securityName: "PRYMF listed security", cik: "1437672", secName: "Prysmian S.p.A.", ticker: "PRYMF", exchange: "OTC", supplierEntityID: "company:prysmian-cables-systems-usa-llc", supplierName: "Prysmian Cables & Systems USA, LLC", matchBasis: "the bundled supplier name carries the Prysmian brand and SEC metadata lists Prysmian as a public issuer"),
    .init(issuerEntityID: "company:teledyne-technologies-inc", issuerName: "Teledyne Technologies Inc.", securityEntityID: "security:tdy-listed-security", securityName: "TDY listed security", cik: "1094285", secName: "TELEDYNE TECHNOLOGIES INC", ticker: "TDY", exchange: "NYSE", supplierEntityID: "company:teledyne-brown-engineering-inc", supplierName: "Teledyne Brown Engineering, Inc.", matchBasis: "the bundled supplier and certificate-holder names carry the Teledyne brand and SEC metadata lists Teledyne Technologies as a public issuer"),
    .init(issuerEntityID: "company:teledyne-technologies-inc", issuerName: "Teledyne Technologies Inc.", securityEntityID: "security:tdy-listed-security", securityName: "TDY listed security", cik: "1094285", secName: "TELEDYNE TECHNOLOGIES INC", ticker: "TDY", exchange: "NYSE", supplierEntityID: "company:teledyne-test-services", supplierName: "Teledyne Test Services", matchBasis: "the bundled supplier name carries the Teledyne brand and SEC metadata lists Teledyne Technologies as a public issuer"),
    .init(issuerEntityID: "company:westlake-corp", issuerName: "Westlake Corp", securityEntityID: "security:wlk-listed-security", securityName: "WLK listed security", cik: "1262823", secName: "WESTLAKE CORP", ticker: "WLK", exchange: "NYSE", supplierEntityID: "company:westlake-epoxy-inc-a-westlake-company", supplierName: "Westlake Epoxy Inc., a Westlake Company", matchBasis: "the bundled supplier name explicitly says it is a Westlake company and SEC metadata lists Westlake Corp as a public issuer"),
    .init(issuerEntityID: "company:ametek-inc", issuerName: "AMETEK Inc.", securityEntityID: "security:ame-listed-security", securityName: "AME listed security", cik: "1037868", secName: "AMETEK INC/", ticker: "AME", exchange: "NYSE", supplierEntityID: "company:ortec-ametek", supplierName: "ORTEC - AMETEK", matchBasis: "the bundled supplier name carries the AMETEK brand and SEC metadata lists AMETEK as a public issuer"),
    .init(issuerEntityID: "company:aecon", issuerName: "AECON", securityEntityID: "security:aegxf-listed-security", securityName: "AEGXF listed security", cik: "1309167", secName: "Aecon Group Inc.", ticker: "AEGXF", exchange: "OTC", supplierEntityID: "company:aecon-industrial", supplierName: "Aecon Industrial", matchBasis: "the bundled certificate-holder name carries the Aecon brand and SEC metadata lists Aecon Group as a public issuer"),
    .init(issuerEntityID: "company:posco-holdings-inc", issuerName: "POSCO Holdings Inc.", securityEntityID: "security:pkx-listed-security", securityName: "PKX listed security", cik: "889132", secName: "POSCO HOLDINGS INC.", ticker: "PKX", exchange: "NYSE", supplierEntityID: "company:posco-eco-challenge-co-ltd", supplierName: "POSCO Eco & Challenge Co., Ltd.", matchBasis: "the bundled certificate-holder name carries the POSCO brand and SEC metadata lists POSCO Holdings as a public issuer"),
    .init(issuerEntityID: "company:graham-corp", issuerName: "Graham Corp", securityEntityID: "security:ghm-listed-security", securityName: "GHM listed security", cik: "716314", secName: "GRAHAM CORP", ticker: "GHM", exchange: "NYSE", supplierEntityID: "company:graham-nuclear-ltd", supplierName: "Graham Nuclear Ltd.", matchBasis: "the bundled certificate-holder name carries the Graham Nuclear brand and SEC metadata lists Graham Corp as a public issuer"),
    .init(issuerEntityID: "company:marsh-mclennan-companies-inc", issuerName: "Marsh & McLennan Companies, Inc.", securityEntityID: "security:mrsh-listed-security", securityName: "MRSH listed security", cik: "62709", secName: "MARSH & MCLENNAN COMPANIES, INC.", ticker: "MRSH", exchange: "NYSE", supplierEntityID: "company:marsh-usa-llc", supplierName: "Marsh USA, LLC", matchBasis: "the bundled supplier name carries the Marsh brand and SEC metadata lists Marsh & McLennan as a public issuer"),
    .init(issuerEntityID: "company:senior-plc", issuerName: "Senior PLC", securityEntityID: "security:snirf-listed-security", securityName: "SNIRF listed security", cik: "1329213", secName: "SENIOR PLC", ticker: "SNIRF", exchange: "OTC", supplierEntityID: "company:senior-operations-llc", supplierName: "Senior Operations LLC", matchBasis: "the bundled certificate-holder name carries the Senior brand and SEC metadata lists Senior PLC as a public issuer"),
    .init(issuerEntityID: "company:bwx-technologies-inc", issuerName: "BWX Technologies, Inc.", securityEntityID: "security:bwxt-listed-security", securityName: "BWXT listed security", cik: "1486957", secName: "BWX Technologies, Inc.", ticker: "BWXT", exchange: "NYSE", supplierEntityID: "company:bwxt-canada-ltd", supplierName: "BWXT Canada Ltd.", matchBasis: "the bundled certificate-holder name carries the BWXT brand and SEC metadata lists BWX Technologies as a public issuer"),
    .init(issuerEntityID: "company:bwx-technologies-inc", issuerName: "BWX Technologies, Inc.", securityEntityID: "security:bwxt-listed-security", securityName: "BWXT listed security", cik: "1486957", secName: "BWX Technologies, Inc.", ticker: "BWXT", exchange: "NYSE", supplierEntityID: "company:bwxt-advanced-technologies-llc", supplierName: "BWXT Advanced Technologies LLC", matchBasis: "the bundled certificate-holder name carries the BWXT brand and SEC metadata lists BWX Technologies as a public issuer")
]
