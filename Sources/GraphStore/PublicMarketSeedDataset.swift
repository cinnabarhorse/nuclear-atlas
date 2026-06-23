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
                exchange: listing.exchange,
                description: "SEC public company ticker/exchange metadata for \(listing.secName).",
                nuclearExposureNote: listing.nuclearExposureNote,
                evidenceStrength: listing.evidenceStrength,
                investabilityNote: listing.investabilityNote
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
    let nuclearExposureNote: String?
    let evidenceStrength: Int?
    let investabilityNote: String?

    init(
        companyEntityID: String,
        companyName: String,
        securityEntityID: String,
        securityName: String,
        cik: String,
        secName: String,
        ticker: String,
        exchange: String,
        nuclearExposureNote: String? = nil,
        evidenceStrength: Int? = nil,
        investabilityNote: String? = nil
    ) {
        self.companyEntityID = companyEntityID
        self.companyName = companyName
        self.securityEntityID = securityEntityID
        self.securityName = securityName
        self.cik = cik
        self.secName = secName
        self.ticker = ticker
        self.exchange = exchange
        self.nuclearExposureNote = nuclearExposureNote
        self.evidenceStrength = evidenceStrength
        self.investabilityNote = investabilityNote
    }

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

private let nuclearFuelIssuerNote = "Public nuclear fuel-cycle or uranium issuer seed from SEC ticker metadata; verify source-backed operating relationships before investment use."
private let advancedReactorIssuerNote = "Public advanced reactor or nuclear technology issuer seed from SEC ticker metadata; verify project and revenue evidence before investment use."
private let isotopeIssuerNote = "Public isotope or nuclear measurement issuer seed from SEC ticker metadata; verify nuclear-specific revenue and operating relationships before investment use."
private let utilityIssuerNote = "Public utility/operator research seed from SEC ticker metadata; ticker metadata alone does not prove current nuclear procurement exposure."
private let engineeringIssuerNote = "Public engineering, construction, defense, or services issuer seed from SEC ticker metadata; verify nuclear-specific contracts or certifications before investment use."
private let industrialIssuerNote = "Public industrial component or process-equipment issuer seed from SEC ticker metadata; verify nuclear-grade product evidence before investment use."
private let materialsIssuerNote = "Public metals, alloys, or advanced-materials issuer seed from SEC ticker metadata; verify nuclear-grade material evidence before investment use."
private let distributorIssuerNote = "Public industrial distribution or MRO issuer seed from SEC ticker metadata; verify nuclear-specific customer, component, or qualification evidence before investment use."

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
    .init(companyEntityID: "company:thermo-fisher-scientific", companyName: "Thermo Fisher Scientific", securityEntityID: "security:tmo-listed-security", securityName: "TMO listed security", cik: "97745", secName: "THERMO FISHER SCIENTIFIC INC.", ticker: "TMO", exchange: "NYSE"),
    .init(companyEntityID: "company:cameco-corp", companyName: "Cameco Corp", securityEntityID: "security:ccj-listed-security", securityName: "CCJ listed security", cik: "1009001", secName: "CAMECO CORP", ticker: "CCJ", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 50),
    .init(companyEntityID: "company:oklo-inc", companyName: "Oklo Inc.", securityEntityID: "security:oklo-listed-security", securityName: "OKLO listed security", cik: "1849056", secName: "Oklo Inc.", ticker: "OKLO", exchange: "NYSE", nuclearExposureNote: advancedReactorIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:nano-nuclear-energy-inc", companyName: "Nano Nuclear Energy Inc.", securityEntityID: "security:nne-listed-security", securityName: "NNE listed security", cik: "1923891", secName: "Nano Nuclear Energy Inc.", ticker: "NNE", exchange: "Nasdaq", nuclearExposureNote: advancedReactorIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:energy-fuels-inc", companyName: "Energy Fuels Inc.", securityEntityID: "security:uuuu-listed-security", securityName: "UUUU listed security", cik: "1385849", secName: "ENERGY FUELS INC", ticker: "UUUU", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:uranium-energy-corp", companyName: "Uranium Energy Corp", securityEntityID: "security:uec-listed-security", securityName: "UEC listed security", cik: "1334933", secName: "URANIUM ENERGY CORP", ticker: "UEC", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:ur-energy-inc", companyName: "Ur-Energy Inc", securityEntityID: "security:urg-listed-security", securityName: "URG listed security", cik: "1375205", secName: "UR-ENERGY INC", ticker: "URG", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:denison-mines-corp", companyName: "Denison Mines Corp.", securityEntityID: "security:dnn-listed-security", securityName: "DNN listed security", cik: "1063259", secName: "DENISON MINES CORP.", ticker: "DNN", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:nexgen-energy-ltd", companyName: "NexGen Energy Ltd.", securityEntityID: "security:nxe-listed-security", securityName: "NXE listed security", cik: "1698535", secName: "NexGen Energy Ltd.", ticker: "NXE", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:uranium-royalty-corp", companyName: "Uranium Royalty Corp.", securityEntityID: "security:uroy-listed-security", securityName: "UROY listed security", cik: "1711570", secName: "Uranium Royalty Corp.", ticker: "UROY", exchange: "Nasdaq", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:encore-energy-corp", companyName: "enCore Energy Corp.", securityEntityID: "security:eu-listed-security", securityName: "EU listed security", cik: "1500881", secName: "enCore Energy Corp.", ticker: "EU", exchange: "Nasdaq", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:global-atomic-corp", companyName: "Global Atomic Corp", securityEntityID: "security:glatf-listed-security", securityName: "GLATF listed security", cik: "1716410", secName: "Global Atomic Corp", ticker: "GLATF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:canalaska-uranium-ltd", companyName: "CanAlaska Uranium Ltd", securityEntityID: "security:cvvuf-listed-security", securityName: "CVVUF listed security", cik: "1023109", secName: "CANALASKA URANIUM LTD", ticker: "CVVUF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:western-uranium-vanadium-corp", companyName: "Western Uranium & Vanadium Corp.", securityEntityID: "security:wstrf-listed-security", securityName: "WSTRF listed security", cik: "1621906", secName: "Western Uranium & Vanadium Corp.", ticker: "WSTRF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:jaguar-uranium-corp", companyName: "Jaguar Uranium Corp.", securityEntityID: "security:jagu-listed-security", securityName: "JAGU listed security", cik: "2039273", secName: "Jaguar Uranium Corp.", ticker: "JAGU", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:asp-isotopes-inc", companyName: "ASP Isotopes Inc.", securityEntityID: "security:aspi-listed-security", securityName: "ASPI listed security", cik: "1921865", secName: "ASP Isotopes Inc.", ticker: "ASPI", exchange: "Nasdaq", nuclearExposureNote: isotopeIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:eagle-nuclear-energy-corp", companyName: "Eagle Nuclear Energy Corp.", securityEntityID: "security:nucl-listed-security", securityName: "NUCL listed security", cik: "2089283", secName: "Eagle Nuclear Energy Corp.", ticker: "NUCL", exchange: "Nasdaq", nuclearExposureNote: advancedReactorIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:frontier-nuclear-minerals-inc", companyName: "Frontier Nuclear & Minerals Inc.", securityEntityID: "security:fnuc-listed-security", securityName: "FNUC listed security", cik: "1769697", secName: "Frontier Nuclear & Minerals Inc.", ticker: "FNUC", exchange: "Nasdaq", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:stallion-uranium-corp", companyName: "Stallion Uranium Corp.", securityEntityID: "security:stlnf-listed-security", securityName: "STLNF listed security", cik: "1729653", secName: "Stallion Uranium Corp.", ticker: "STLNF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:appia-rare-earths-uranium-corp", companyName: "Appia Rare Earths & Uranium Corp.", securityEntityID: "security:apaaf-listed-security", securityName: "APAAF listed security", cik: "1419336", secName: "Appia Rare Earths & Uranium Corp.", ticker: "APAAF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:blue-sky-uranium-corp", companyName: "Blue Sky Uranium Corp.", securityEntityID: "security:bkucf-listed-security", securityName: "BKUCF listed security", cik: "1463978", secName: "BLUE SKY URANIUM CORP.", ticker: "BKUCF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:first-american-uranium-inc", companyName: "First American Uranium Inc.", securityEntityID: "security:niomf-listed-security", securityName: "NIOMF listed security", cik: "1937453", secName: "First American Uranium Inc.", ticker: "NIOMF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:noble-plains-uranium-corp", companyName: "Noble Plains Uranium Corp.", securityEntityID: "security:nblxf-listed-security", securityName: "NBLXF listed security", cik: "1813419", secName: "Noble Plains Uranium Corp.", ticker: "NBLXF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:north-shore-uranium-ltd", companyName: "North Shore Uranium Ltd.", securityEntityID: "security:nsurf-listed-security", securityName: "NSURF listed security", cik: "2002326", secName: "North Shore Uranium Ltd.", ticker: "NSURF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:f3-uranium-corp", companyName: "F3 Uranium Corp.", securityEntityID: "security:fuuff-listed-security", securityName: "FUUFF listed security", cik: "1703118", secName: "F3 Uranium Corp.", ticker: "FUUFF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:us-nuclear-corp", companyName: "US Nuclear Corp.", securityEntityID: "security:ucle-listed-security", securityName: "UCLE listed security", cik: "1543623", secName: "US NUCLEAR CORP.", ticker: "UCLE", exchange: "OTC", nuclearExposureNote: isotopeIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:liberty-star-uranium-metals-corp", companyName: "Liberty Star Uranium & Metals Corp.", securityEntityID: "security:lbsr-listed-security", securityName: "LBSR listed security", cik: "1172178", secName: "LIBERTY STAR URANIUM & METALS CORP.", ticker: "LBSR", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:duke-energy-corp", companyName: "Duke Energy Corp", securityEntityID: "security:duk-listed-security", securityName: "DUK listed security", cik: "1326160", secName: "Duke Energy CORP", ticker: "DUK", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:dominion-energy-inc", companyName: "Dominion Energy, Inc.", securityEntityID: "security:d-listed-security", securityName: "D listed security", cik: "715957", secName: "DOMINION ENERGY, INC", ticker: "D", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:nextera-energy-inc", companyName: "NextEra Energy Inc", securityEntityID: "security:nee-listed-security", securityName: "NEE listed security", cik: "753308", secName: "NEXTERA ENERGY INC", ticker: "NEE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:entergy-corp", companyName: "Entergy Corp", securityEntityID: "security:etr-listed-security", securityName: "ETR listed security", cik: "65984", secName: "ENTERGY CORP /DE/", ticker: "ETR", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 42),
    .init(companyEntityID: "company:vistra-corp", companyName: "Vistra Corp.", securityEntityID: "security:vst-listed-security", securityName: "VST listed security", cik: "1692819", secName: "Vistra Corp.", ticker: "VST", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:public-service-enterprise-group-inc", companyName: "Public Service Enterprise Group Inc", securityEntityID: "security:peg-listed-security", securityName: "PEG listed security", cik: "788784", secName: "PUBLIC SERVICE ENTERPRISE GROUP INC", ticker: "PEG", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:exelon-corp", companyName: "Exelon Corp", securityEntityID: "security:exc-listed-security", securityName: "EXC listed security", cik: "1109357", secName: "EXELON CORP", ticker: "EXC", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:pg-e-corp", companyName: "PG&E Corp", securityEntityID: "security:pcg-listed-security", securityName: "PCG listed security", cik: "1004980", secName: "PG&E Corp", ticker: "PCG", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:xcel-energy-inc", companyName: "Xcel Energy Inc", securityEntityID: "security:xel-listed-security", securityName: "XEL listed security", cik: "72903", secName: "XCEL ENERGY INC", ticker: "XEL", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:american-electric-power-co-inc", companyName: "American Electric Power Co Inc", securityEntityID: "security:aep-listed-security", securityName: "AEP listed security", cik: "4904", secName: "AMERICAN ELECTRIC POWER CO INC", ticker: "AEP", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:cms-energy-corp", companyName: "CMS Energy Corp", securityEntityID: "security:cms-listed-security", securityName: "CMS listed security", cik: "811156", secName: "CMS ENERGY CORP", ticker: "CMS", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:firstenergy-corp", companyName: "FirstEnergy Corp", securityEntityID: "security:fe-listed-security", securityName: "FE listed security", cik: "1031296", secName: "FIRSTENERGY CORP", ticker: "FE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:ppl-corp", companyName: "PPL Corp", securityEntityID: "security:ppl-listed-security", securityName: "PPL listed security", cik: "922224", secName: "PPL Corp", ticker: "PPL", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:edison-international", companyName: "Edison International", securityEntityID: "security:eix-listed-security", securityName: "EIX listed security", cik: "827052", secName: "EDISON INTERNATIONAL", ticker: "EIX", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:consolidated-edison-inc", companyName: "Consolidated Edison Inc", securityEntityID: "security:ed-listed-security", securityName: "ED listed security", cik: "1047862", secName: "CONSOLIDATED EDISON INC", ticker: "ED", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:fortis-inc", companyName: "Fortis Inc.", securityEntityID: "security:fts-listed-security", securityName: "FTS listed security", cik: "1666175", secName: "Fortis Inc.", ticker: "FTS", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:korea-electric-power-corp", companyName: "Korea Electric Power Corp", securityEntityID: "security:kep-listed-security", securityName: "KEP listed security", cik: "887225", secName: "KOREA ELECTRIC POWER CORP", ticker: "KEP", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:aecom", companyName: "AECOM", securityEntityID: "security:acm-listed-security", securityName: "ACM listed security", cik: "868857", secName: "AECOM", ticker: "ACM", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 42),
    .init(companyEntityID: "company:amentum-holdings-inc", companyName: "Amentum Holdings, Inc.", securityEntityID: "security:amtm-listed-security", securityName: "AMTM listed security", cik: "2011286", secName: "Amentum Holdings, Inc.", ticker: "AMTM", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 42),
    .init(companyEntityID: "company:kbr-inc", companyName: "KBR, Inc.", securityEntityID: "security:kbr-listed-security", securityName: "KBR listed security", cik: "1357615", secName: "KBR, INC.", ticker: "KBR", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 42),
    .init(companyEntityID: "company:stantec-inc", companyName: "Stantec Inc", securityEntityID: "security:stn-listed-security", securityName: "STN listed security", cik: "1131383", secName: "STANTEC INC", ticker: "STN", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:parker-hannifin-corp", companyName: "Parker-Hannifin Corp", securityEntityID: "security:ph-listed-security", securityName: "PH listed security", cik: "76334", secName: "Parker-Hannifin Corp", ticker: "PH", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:eaton-corp-plc", companyName: "Eaton Corp plc", securityEntityID: "security:etn-listed-security", securityName: "ETN listed security", cik: "1551182", secName: "Eaton Corp plc", ticker: "ETN", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:honeywell-international-inc", companyName: "Honeywell International Inc", securityEntityID: "security:hon-listed-security", securityName: "HON listed security", cik: "773840", secName: "HONEYWELL INTERNATIONAL INC", ticker: "HON", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:rockwell-automation-inc", companyName: "Rockwell Automation, Inc", securityEntityID: "security:rok-listed-security", securityName: "ROK listed security", cik: "1024478", secName: "ROCKWELL AUTOMATION, INC", ticker: "ROK", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:idex-corp", companyName: "IDEX Corp", securityEntityID: "security:iex-listed-security", securityName: "IEX listed security", cik: "832101", secName: "IDEX CORP /DE/", ticker: "IEX", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:xylem-inc", companyName: "Xylem Inc.", securityEntityID: "security:xyl-listed-security", securityName: "XYL listed security", cik: "1524472", secName: "Xylem Inc.", ticker: "XYL", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:donaldson-co-inc", companyName: "Donaldson Co Inc", securityEntityID: "security:dci-listed-security", securityName: "DCI listed security", cik: "29644", secName: "DONALDSON Co INC", ticker: "DCI", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:badger-meter-inc", companyName: "Badger Meter Inc", securityEntityID: "security:bmi-listed-security", securityName: "BMI listed security", cik: "9092", secName: "BADGER METER INC", ticker: "BMI", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:itron-inc", companyName: "Itron, Inc.", securityEntityID: "security:itri-listed-security", securityName: "ITRI listed security", cik: "780571", secName: "ITRON, INC.", ticker: "ITRI", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:hubbell-inc", companyName: "Hubbell Inc", securityEntityID: "security:hubb-listed-security", securityName: "HUBB listed security", cik: "48898", secName: "HUBBELL INC", ticker: "HUBB", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:powell-industries-inc", companyName: "Powell Industries Inc", securityEntityID: "security:powl-listed-security", securityName: "POWL listed security", cik: "80420", secName: "POWELL INDUSTRIES INC", ticker: "POWL", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:roper-technologies-inc", companyName: "Roper Technologies Inc", securityEntityID: "security:rop-listed-security", securityName: "ROP listed security", cik: "882835", secName: "ROPER TECHNOLOGIES INC", ticker: "ROP", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:chart-industries-inc", companyName: "Chart Industries Inc", securityEntityID: "security:gtls-listed-security", securityName: "GTLS listed security", cik: "892553", secName: "CHART INDUSTRIES INC", ticker: "GTLS", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:air-products-chemicals-inc", companyName: "Air Products & Chemicals, Inc.", securityEntityID: "security:apd-listed-security", securityName: "APD listed security", cik: "2969", secName: "Air Products & Chemicals, Inc.", ticker: "APD", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:linde-plc", companyName: "Linde PLC", securityEntityID: "security:lin-listed-security", securityName: "LIN listed security", cik: "1707925", secName: "LINDE PLC", ticker: "LIN", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:huntington-ingalls-industries-inc", companyName: "Huntington Ingalls Industries, Inc.", securityEntityID: "security:hii-listed-security", securityName: "HII listed security", cik: "1501585", secName: "HUNTINGTON INGALLS INDUSTRIES, INC.", ticker: "HII", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:lockheed-martin-corp", companyName: "Lockheed Martin Corp", securityEntityID: "security:lmt-listed-security", securityName: "LMT listed security", cik: "936468", secName: "LOCKHEED MARTIN CORP", ticker: "LMT", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:rtx-corp", companyName: "RTX Corp", securityEntityID: "security:rtx-listed-security", securityName: "RTX listed security", cik: "101829", secName: "RTX Corp", ticker: "RTX", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:northrop-grumman-corp", companyName: "Northrop Grumman Corp", securityEntityID: "security:noc-listed-security", securityName: "NOC listed security", cik: "1133421", secName: "NORTHROP GRUMMAN CORP /DE/", ticker: "NOC", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:constellation-energy-corp", companyName: "Constellation Energy Corp", securityEntityID: "security:ceg-listed-security", securityName: "CEG listed security", cik: "1868275", secName: "Constellation Energy Corp", ticker: "CEG", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:ge-vernova-inc", companyName: "GE Vernova Inc.", securityEntityID: "security:gev-listed-security", securityName: "GEV listed security", cik: "1996810", secName: "GE Vernova Inc.", ticker: "GEV", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:l3harris-technologies-inc", companyName: "L3Harris Technologies, Inc.", securityEntityID: "security:lhx-listed-security", securityName: "LHX listed security", cik: "202058", secName: "L3HARRIS TECHNOLOGIES, INC. /DE/", ticker: "LHX", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:general-dynamics-corp", companyName: "General Dynamics Corp", securityEntityID: "security:gd-listed-security", securityName: "GD listed security", cik: "40533", secName: "GENERAL DYNAMICS CORP", ticker: "GD", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:leidos-holdings-inc", companyName: "Leidos Holdings, Inc.", securityEntityID: "security:ldos-listed-security", securityName: "LDOS listed security", cik: "1336920", secName: "Leidos Holdings, Inc.", ticker: "LDOS", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:parsons-corp", companyName: "Parsons Corp", securityEntityID: "security:psn-listed-security", securityName: "PSN listed security", cik: "275880", secName: "PARSONS CORP", ticker: "PSN", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:booz-allen-hamilton-holding-corp", companyName: "Booz Allen Hamilton Holding Corp", securityEntityID: "security:bah-listed-security", securityName: "BAH listed security", cik: "1443646", secName: "Booz Allen Hamilton Holding Corp", ticker: "BAH", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:science-applications-international-corp", companyName: "Science Applications International Corp", securityEntityID: "security:saic-listed-security", securityName: "SAIC listed security", cik: "1571123", secName: "Science Applications International Corp", ticker: "SAIC", exchange: "Nasdaq", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:emcor-group-inc", companyName: "EMCOR Group, Inc.", securityEntityID: "security:eme-listed-security", securityName: "EME listed security", cik: "105634", secName: "EMCOR Group, Inc.", ticker: "EME", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:quanta-services-inc", companyName: "Quanta Services, Inc.", securityEntityID: "security:pwr-listed-security", securityName: "PWR listed security", cik: "1050915", secName: "QUANTA SERVICES, INC.", ticker: "PWR", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:mastec-inc", companyName: "MasTec Inc", securityEntityID: "security:mtz-listed-security", securityName: "MTZ listed security", cik: "15615", secName: "MASTEC INC", ticker: "MTZ", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:babcock-wilcox-enterprises-inc", companyName: "Babcock & Wilcox Enterprises, Inc.", securityEntityID: "security:bw-listed-security", securityName: "BW listed security", cik: "1630805", secName: "Babcock & Wilcox Enterprises, Inc.", ticker: "BW", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 42),
    .init(companyEntityID: "company:ati-inc", companyName: "ATI Inc", securityEntityID: "security:ati-listed-security", securityName: "ATI listed security", cik: "1018963", secName: "ATI INC", ticker: "ATI", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:carpenter-technology-corp", companyName: "Carpenter Technology Corp", securityEntityID: "security:crs-listed-security", securityName: "CRS listed security", cik: "17843", secName: "CARPENTER TECHNOLOGY CORP", ticker: "CRS", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:materion-corp", companyName: "Materion Corp", securityEntityID: "security:mtrn-listed-security", securityName: "MTRN listed security", cik: "1104657", secName: "MATERION Corp", ticker: "MTRN", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:spx-technologies-inc", companyName: "SPX Technologies, Inc.", securityEntityID: "security:spxc-listed-security", securityName: "SPXC listed security", cik: "88205", secName: "SPX Technologies, Inc.", ticker: "SPXC", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:bae-systems-plc", companyName: "BAE Systems plc", securityEntityID: "security:baesy-listed-security", securityName: "BAESY listed security", cik: "895564", secName: "BAE SYSTEMS PLC /FI/", ticker: "BAESY", exchange: "OTC", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:siemens-energy-ag", companyName: "Siemens Energy AG", securityEntityID: "security:smery-listed-security", securityName: "SMERY listed security", cik: "1830056", secName: "Siemens Energy AG/ADR", ticker: "SMERY", exchange: "OTC", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:babcock-international-group-plc", companyName: "Babcock International Group PLC", securityEntityID: "security:bckif-listed-security", securityName: "BCKIF listed security", cik: "1516323", secName: "Babcock International Group PLC/ADR", ticker: "BCKIF", exchange: "OTC", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:dte-energy-co", companyName: "DTE Energy Co", securityEntityID: "security:dte-listed-security", securityName: "DTE listed security", cik: "936340", secName: "DTE ENERGY CO", ticker: "DTE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:wec-energy-group-inc", companyName: "WEC Energy Group, Inc.", securityEntityID: "security:wec-listed-security", securityName: "WEC listed security", cik: "783325", secName: "WEC ENERGY GROUP, INC.", ticker: "WEC", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:ameren-corp", companyName: "Ameren Corp", securityEntityID: "security:aee-listed-security", securityName: "AEE listed security", cik: "1002910", secName: "AMEREN CORP", ticker: "AEE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:evergy-inc", companyName: "Evergy, Inc.", securityEntityID: "security:evrg-listed-security", securityName: "EVRG listed security", cik: "1711269", secName: "Evergy, Inc.", ticker: "EVRG", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:pinnacle-west-capital-corp", companyName: "Pinnacle West Capital Corp", securityEntityID: "security:pnw-listed-security", securityName: "PNW listed security", cik: "764622", secName: "PINNACLE WEST CAPITAL CORP", ticker: "PNW", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:sempra", companyName: "Sempra", securityEntityID: "security:sre-listed-security", securityName: "SRE listed security", cik: "1032208", secName: "SEMPRA", ticker: "SRE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:talen-energy-corp", companyName: "Talen Energy Corp", securityEntityID: "security:tln-listed-security", securityName: "TLN listed security", cik: "1622536", secName: "Talen Energy Corp", ticker: "TLN", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 40),
    .init(companyEntityID: "company:txnm-energy-inc", companyName: "TXNM Energy Inc", securityEntityID: "security:txnm-listed-security", securityName: "TXNM listed security", cik: "1108426", secName: "TXNM ENERGY INC", ticker: "TXNM", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:x-energy-inc", companyName: "X-Energy, Inc.", securityEntityID: "security:xe-listed-security", securityName: "XE listed security", cik: "2088896", secName: "X-Energy, Inc.", ticker: "XE", exchange: "Nasdaq", nuclearExposureNote: advancedReactorIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:terrestrial-energy-inc", companyName: "Terrestrial Energy Inc.", securityEntityID: "security:imsr-listed-security", securityName: "IMSR listed security", cik: "2019804", secName: "Terrestrial Energy Inc. /DE/", ticker: "IMSR", exchange: "Nasdaq", nuclearExposureNote: advancedReactorIssuerNote, evidenceStrength: 45),
    .init(companyEntityID: "company:isoenergy-ltd", companyName: "IsoEnergy Ltd.", securityEntityID: "security:isou-listed-security", securityName: "ISOU listed security", cik: "1997377", secName: "IsoEnergy Ltd.", ticker: "ISOU", exchange: "NYSE", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:anfield-energy-inc", companyName: "Anfield Energy Inc.", securityEntityID: "security:aec-listed-security", securityName: "AEC listed security", cik: "1519469", secName: "ANFIELD ENERGY INC.", ticker: "AEC", exchange: "Nasdaq", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:foremost-clean-energy-ltd", companyName: "Foremost Clean Energy Ltd.", securityEntityID: "security:fmst-listed-security", securityName: "FMST listed security", cik: "1935418", secName: "Foremost Clean Energy Ltd.", ticker: "FMST", exchange: "Nasdaq", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:abb-ltd", companyName: "ABB Ltd", securityEntityID: "security:abbny-listed-security", securityName: "ABBNY listed security", cik: "1091587", secName: "ABB LTD", ticker: "ABBNY", exchange: "OTC", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 42),
    .init(companyEntityID: "company:valmont-industries-inc", companyName: "Valmont Industries Inc", securityEntityID: "security:vmi-listed-security", securityName: "VMI listed security", cik: "102729", secName: "VALMONT INDUSTRIES INC", ticker: "VMI", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:msa-safety-inc", companyName: "MSA Safety Inc", securityEntityID: "security:msa-listed-security", securityName: "MSA listed security", cik: "66570", secName: "MSA Safety Inc", ticker: "MSA", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:hexcel-corp", companyName: "Hexcel Corp", securityEntityID: "security:hxl-listed-security", securityName: "HXL listed security", cik: "717605", secName: "HEXCEL CORP /DE/", ticker: "HXL", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:azz-inc", companyName: "AZZ Inc", securityEntityID: "security:azz-listed-security", securityName: "AZZ listed security", cik: "8947", secName: "AZZ INC", ticker: "AZZ", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:dover-corp", companyName: "Dover Corp", securityEntityID: "security:dov-listed-security", securityName: "DOV listed security", cik: "29905", secName: "DOVER Corp", ticker: "DOV", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:nordson-corp", companyName: "Nordson Corp", securityEntityID: "security:ndsn-listed-security", securityName: "NDSN listed security", cik: "72331", secName: "NORDSON CORP", ticker: "NDSN", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:watts-water-technologies-inc", companyName: "Watts Water Technologies Inc", securityEntityID: "security:wts-listed-security", securityName: "WTS listed security", cik: "795403", secName: "WATTS WATER TECHNOLOGIES INC", ticker: "WTS", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:trane-technologies-plc", companyName: "Trane Technologies plc", securityEntityID: "security:tt-listed-security", securityName: "TT listed security", cik: "1466258", secName: "Trane Technologies plc", ticker: "TT", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:johnson-controls-international-plc", companyName: "Johnson Controls International plc", securityEntityID: "security:jci-listed-security", securityName: "JCI listed security", cik: "833444", secName: "Johnson Controls International plc", ticker: "JCI", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:danaher-corp", companyName: "Danaher Corp", securityEntityID: "security:dhr-listed-security", securityName: "DHR listed security", cik: "313616", secName: "DANAHER CORP /DE/", ticker: "DHR", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:fortive-corp", companyName: "Fortive Corp", securityEntityID: "security:ftv-listed-security", securityName: "FTV listed security", cik: "1659166", secName: "Fortive Corp", ticker: "FTV", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:w-w-grainger-inc", companyName: "W.W. Grainger, Inc.", securityEntityID: "security:gww-listed-security", securityName: "GWW listed security", cik: "277135", secName: "W.W. GRAINGER, INC.", ticker: "GWW", exchange: "NYSE", nuclearExposureNote: distributorIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:fastenal-co", companyName: "Fastenal Co", securityEntityID: "security:fast-listed-security", securityName: "FAST listed security", cik: "815556", secName: "FASTENAL CO", ticker: "FAST", exchange: "Nasdaq", nuclearExposureNote: distributorIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:msc-industrial-direct-co-inc", companyName: "MSC Industrial Direct Co Inc", securityEntityID: "security:msm-listed-security", securityName: "MSM listed security", cik: "1003078", secName: "MSC INDUSTRIAL DIRECT CO INC", ticker: "MSM", exchange: "NYSE", nuclearExposureNote: distributorIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:wesco-international-inc", companyName: "WESCO International Inc", securityEntityID: "security:wcc-listed-security", securityName: "WCC listed security", cik: "929008", secName: "WESCO INTERNATIONAL INC", ticker: "WCC", exchange: "NYSE", nuclearExposureNote: distributorIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:applied-industrial-technologies-inc", companyName: "Applied Industrial Technologies Inc", securityEntityID: "security:ait-listed-security", securityName: "AIT listed security", cik: "109563", secName: "APPLIED INDUSTRIAL TECHNOLOGIES INC", ticker: "AIT", exchange: "NYSE", nuclearExposureNote: distributorIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:kennametal-inc", companyName: "Kennametal Inc", securityEntityID: "security:kmt-listed-security", securityName: "KMT listed security", cik: "55242", secName: "KENNAMETAL INC", ticker: "KMT", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:esab-corp", companyName: "ESAB Corp", securityEntityID: "security:esab-listed-security", securityName: "ESAB listed security", cik: "1877322", secName: "ESAB Corp", ticker: "ESAB", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:nucor-corp", companyName: "Nucor Corp", securityEntityID: "security:nue-listed-security", securityName: "NUE listed security", cik: "73309", secName: "NUCOR CORP", ticker: "NUE", exchange: "NYSE", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:steel-dynamics-inc", companyName: "Steel Dynamics Inc", securityEntityID: "security:stld-listed-security", securityName: "STLD listed security", cik: "1022671", secName: "STEEL DYNAMICS INC", ticker: "STLD", exchange: "Nasdaq", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:reliance-inc", companyName: "Reliance Inc", securityEntityID: "security:rs-listed-security", securityName: "RS listed security", cik: "861884", secName: "RELIANCE, INC.", ticker: "RS", exchange: "NYSE", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:worthington-enterprises-inc", companyName: "Worthington Enterprises Inc", securityEntityID: "security:wor-listed-security", securityName: "WOR listed security", cik: "108516", secName: "WORTHINGTON ENTERPRISES, INC.", ticker: "WOR", exchange: "NYSE", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:arcelormittal", companyName: "ArcelorMittal", securityEntityID: "security:mt-listed-security", securityName: "MT listed security", cik: "1243429", secName: "ArcelorMittal", ticker: "MT", exchange: "NYSE", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:alcoa-corp", companyName: "Alcoa Corp", securityEntityID: "security:aa-listed-security", securityName: "AA listed security", cik: "1675149", secName: "Alcoa Corp", ticker: "AA", exchange: "NYSE", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:century-aluminum-co", companyName: "Century Aluminum Co", securityEntityID: "security:cenx-listed-security", securityName: "CENX listed security", cik: "949157", secName: "CENTURY ALUMINUM CO", ticker: "CENX", exchange: "Nasdaq", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:howmet-aerospace-inc", companyName: "Howmet Aerospace Inc", securityEntityID: "security:hwm-listed-security", securityName: "HWM listed security", cik: "4281", secName: "Howmet Aerospace Inc.", ticker: "HWM", exchange: "NYSE", nuclearExposureNote: materialsIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:textron-inc", companyName: "Textron Inc", securityEntityID: "security:txt-listed-security", securityName: "TXT listed security", cik: "217346", secName: "TEXTRON INC", ticker: "TXT", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 36),
    .init(companyEntityID: "company:oshkosh-corp", companyName: "Oshkosh Corp", securityEntityID: "security:osk-listed-security", securityName: "OSK listed security", cik: "775158", secName: "OSHKOSH CORP", ticker: "OSK", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:caterpillar-inc", companyName: "Caterpillar Inc", securityEntityID: "security:cat-listed-security", securityName: "CAT listed security", cik: "18230", secName: "CATERPILLAR INC", ticker: "CAT", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:cummins-inc", companyName: "Cummins Inc", securityEntityID: "security:cmi-listed-security", securityName: "CMI listed security", cik: "26172", secName: "CUMMINS INC", ticker: "CMI", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:paccar-inc", companyName: "PACCAR Inc", securityEntityID: "security:pcar-listed-security", securityName: "PCAR listed security", cik: "75362", secName: "PACCAR INC", ticker: "PCAR", exchange: "Nasdaq", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:united-rentals-inc", companyName: "United Rentals, Inc.", securityEntityID: "security:uri-listed-security", securityName: "URI listed security", cik: "1067701", secName: "UNITED RENTALS, INC.", ticker: "URI", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:aerovironment-inc", companyName: "AeroVironment Inc", securityEntityID: "security:avav-listed-security", securityName: "AVAV listed security", cik: "1368622", secName: "AeroVironment Inc", ticker: "AVAV", exchange: "Nasdaq", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:transdigm-group-inc", companyName: "TransDigm Group Inc", securityEntityID: "security:tdg-listed-security", securityName: "TDG listed security", cik: "1260221", secName: "TransDigm Group INC", ticker: "TDG", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:heico-corp", companyName: "HEICO Corp", securityEntityID: "security:hei-listed-security", securityName: "HEI listed security", cik: "46619", secName: "HEICO CORP", ticker: "HEI", exchange: "NYSE", nuclearExposureNote: engineeringIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:black-hills-corp", companyName: "Black Hills Corp", securityEntityID: "security:bkh-listed-security", securityName: "BKH listed security", cik: "1130464", secName: "BLACK HILLS CORP /SD/", ticker: "BKH", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:oge-energy-corp", companyName: "OGE Energy Corp", securityEntityID: "security:oge-listed-security", securityName: "OGE listed security", cik: "1021635", secName: "OGE ENERGY CORP.", ticker: "OGE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:idacorp-inc", companyName: "IDACORP Inc", securityEntityID: "security:ida-listed-security", securityName: "IDA listed security", cik: "1057877", secName: "IDACORP INC", ticker: "IDA", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:avista-corp", companyName: "Avista Corp", securityEntityID: "security:ava-listed-security", securityName: "AVA listed security", cik: "104918", secName: "AVISTA CORP", ticker: "AVA", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:otter-tail-corp", companyName: "Otter Tail Corp", securityEntityID: "security:ottr-listed-security", securityName: "OTTR listed security", cik: "1466593", secName: "Otter Tail Corp", ticker: "OTTR", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:mdu-resources-group-inc", companyName: "MDU Resources Group Inc", securityEntityID: "security:mdu-listed-security", securityName: "MDU listed security", cik: "67716", secName: "MDU RESOURCES GROUP INC", ticker: "MDU", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:northwestern-energy-group-inc", companyName: "NorthWestern Energy Group Inc", securityEntityID: "security:nwe-listed-security", securityName: "NWE listed security", cik: "1993004", secName: "NorthWestern Energy Group, Inc.", ticker: "NWE", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:eversource-energy", companyName: "Eversource Energy", securityEntityID: "security:es-listed-security", securityName: "ES listed security", cik: "72741", secName: "EVERSOURCE ENERGY", ticker: "ES", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:centerpoint-energy-inc", companyName: "CenterPoint Energy Inc", securityEntityID: "security:cnp-listed-security", securityName: "CNP listed security", cik: "1130310", secName: "CENTERPOINT ENERGY INC", ticker: "CNP", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:nrg-energy-inc", companyName: "NRG Energy Inc", securityEntityID: "security:nrg-listed-security", securityName: "NRG listed security", cik: "1013871", secName: "NRG ENERGY, INC.", ticker: "NRG", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:aes-corp", companyName: "AES Corp", securityEntityID: "security:aes-listed-security", securityName: "AES listed security", cik: "874761", secName: "AES CORP", ticker: "AES", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:clearway-energy-inc", companyName: "Clearway Energy Inc", securityEntityID: "security:cwen-listed-security", securityName: "CWEN listed security", cik: "1567683", secName: "Clearway Energy, Inc.", ticker: "CWEN", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 30),
    .init(companyEntityID: "company:skyharbour-resources-ltd", companyName: "Skyharbour Resources Ltd", securityEntityID: "security:syhbf-listed-security", securityName: "SYHBF listed security", cik: "1541190", secName: "SKYHARBOUR RESOURCES LTD", ticker: "SYHBF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:laramide-resources-ltd", companyName: "Laramide Resources Ltd", securityEntityID: "security:lmrxf-listed-security", securityName: "LMRXF listed security", cik: "1001500", secName: "LARAMIDE RESOURCES LTD", ticker: "LMRXF", exchange: "OTC", nuclearExposureNote: nuclearFuelIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:nvent-electric-plc", companyName: "nVent Electric plc", securityEntityID: "security:nvt-listed-security", securityName: "NVT listed security", cik: "1720635", secName: "nVent Electric plc", ticker: "NVT", exchange: "NYSE", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 38),
    .init(companyEntityID: "company:portland-general-electric-co", companyName: "Portland General Electric Co", securityEntityID: "security:por-listed-security", securityName: "POR listed security", cik: "784977", secName: "PORTLAND GENERAL ELECTRIC CO /OR/", ticker: "POR", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:hawaiian-electric-industries-inc", companyName: "Hawaiian Electric Industries Inc", securityEntityID: "security:he-listed-security", securityName: "HE listed security", cik: "354707", secName: "HAWAIIAN ELECTRIC INDUSTRIES INC", ticker: "HE", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:algonquin-power-utilities-corp", companyName: "Algonquin Power & Utilities Corp", securityEntityID: "security:aqn-listed-security", securityName: "AQN listed security", cik: "1174169", secName: "ALGONQUIN POWER & UTILITIES CORP.", ticker: "AQN", exchange: "NYSE", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:alliant-energy-corp", companyName: "Alliant Energy Corp", securityEntityID: "security:lnt-listed-security", securityName: "LNT listed security", cik: "352541", secName: "ALLIANT ENERGY CORP", ticker: "LNT", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:mge-energy-inc", companyName: "MGE Energy Inc", securityEntityID: "security:mgee-listed-security", securityName: "MGEE listed security", cik: "1161728", secName: "MGE ENERGY INC", ticker: "MGEE", exchange: "Nasdaq", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:capital-power-corp", companyName: "Capital Power Corp", securityEntityID: "security:cpxxy-listed-security", securityName: "CPXXY listed security", cik: "2071911", secName: "Capital Power Corp/ADR", ticker: "CPXXY", exchange: "OTC", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:northland-power-inc", companyName: "Northland Power Inc", securityEntityID: "security:npixy-listed-security", securityName: "NPIXY listed security", cik: "2072389", secName: "Northland Power Inc./ADR", ticker: "NPIXY", exchange: "OTC", nuclearExposureNote: utilityIssuerNote, evidenceStrength: 30),
    .init(companyEntityID: "company:advanced-energy-industries-inc", companyName: "Advanced Energy Industries Inc", securityEntityID: "security:aeis-listed-security", securityName: "AEIS listed security", cik: "927003", secName: "ADVANCED ENERGY INDUSTRIES INC", ticker: "AEIS", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 34),
    .init(companyEntityID: "company:franklin-electric-co-inc", companyName: "Franklin Electric Co Inc", securityEntityID: "security:fele-listed-security", securityName: "FELE listed security", cik: "38725", secName: "FRANKLIN ELECTRIC CO INC", ticker: "FELE", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:power-integrations-inc", companyName: "Power Integrations Inc", securityEntityID: "security:powi-listed-security", securityName: "POWI listed security", cik: "833640", secName: "POWER INTEGRATIONS INC", ticker: "POWI", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:monolithic-power-systems-inc", companyName: "Monolithic Power Systems Inc", securityEntityID: "security:mpwr-listed-security", securityName: "MPWR listed security", cik: "1280452", secName: "MONOLITHIC POWER SYSTEMS INC", ticker: "MPWR", exchange: "Nasdaq", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 32),
    .init(companyEntityID: "company:daikin-industries-ltd", companyName: "Daikin Industries Ltd", securityEntityID: "security:dkilf-listed-security", securityName: "DKILF listed security", cik: "1446519", secName: "Daikin Industries Ltd", ticker: "DKILF", exchange: "OTC", nuclearExposureNote: industrialIssuerNote, evidenceStrength: 32)
]

private let parentExposures: [PublicMarketExposure] = [
    .init(issuerEntityID: "company:abb-ltd", issuerName: "ABB Ltd", securityEntityID: "security:abbny-listed-security", securityName: "ABBNY listed security", cik: "1091587", secName: "ABB LTD", ticker: "ABBNY", exchange: "OTC", supplierEntityID: "company:abb-inc", supplierName: "ABB Inc.", matchBasis: "the bundled supplier name carries the ABB brand and SEC metadata lists ABB LTD as a public issuer"),
    .init(issuerEntityID: "company:l3harris-technologies-inc", issuerName: "L3Harris Technologies, Inc.", securityEntityID: "security:lhx-listed-security", securityName: "LHX listed security", cik: "202058", secName: "L3HARRIS TECHNOLOGIES, INC. /DE/", ticker: "LHX", exchange: "NYSE", supplierEntityID: "company:l3harris-mapps-inc", supplierName: "L3Harris MAPPS Inc.", matchBasis: "the bundled supplier name carries the L3Harris brand and SEC metadata lists L3Harris Technologies as a public issuer"),
    .init(issuerEntityID: "company:mirion-technologies-inc", issuerName: "Mirion Technologies, Inc.", securityEntityID: "security:mir-listed-security", securityName: "MIR listed security", cik: "1809987", secName: "Mirion Technologies, Inc.", ticker: "MIR", exchange: "NYSE", supplierEntityID: "company:mirion-medical-dosimetry-services", supplierName: "Mirion Medical Dosimetry Services", matchBasis: "the bundled supplier name carries the Mirion brand and SEC metadata lists Mirion Technologies as a public issuer"),
    .init(issuerEntityID: "company:mirion-technologies-inc", issuerName: "Mirion Technologies, Inc.", securityEntityID: "security:mir-listed-security", securityName: "MIR listed security", cik: "1809987", secName: "Mirion Technologies, Inc.", ticker: "MIR", exchange: "NYSE", supplierEntityID: "company:mirion-technologies-canberra-inc", supplierName: "Mirion Technologies (Canberra) Inc.", matchBasis: "the bundled supplier and certificate-holder names carry the Mirion brand and SEC metadata lists Mirion Technologies as a public issuer"),
    .init(issuerEntityID: "company:mirion-technologies-inc", issuerName: "Mirion Technologies, Inc.", securityEntityID: "security:mir-listed-security", securityName: "MIR listed security", cik: "1809987", secName: "Mirion Technologies, Inc.", ticker: "MIR", exchange: "NYSE", supplierEntityID: "company:mirion-technologies-ist-canada", supplierName: "Mirion Technologies (IST Canada)", matchBasis: "the bundled supplier name carries the Mirion brand and SEC metadata lists Mirion Technologies as a public issuer"),
    .init(issuerEntityID: "company:mirion-technologies-inc", issuerName: "Mirion Technologies, Inc.", securityEntityID: "security:mir-listed-security", securityName: "MIR listed security", cik: "1809987", secName: "Mirion Technologies, Inc.", ticker: "MIR", exchange: "NYSE", supplierEntityID: "company:mirion-technologies-ist-corp", supplierName: "Mirion Technologies (IST) Corp.", matchBasis: "the bundled supplier name carries the Mirion brand and SEC metadata lists Mirion Technologies as a public issuer"),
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
    .init(issuerEntityID: "company:cameco-corp", issuerName: "Cameco Corp", securityEntityID: "security:ccj-listed-security", securityName: "CCJ listed security", cik: "1009001", secName: "CAMECO CORP", ticker: "CCJ", exchange: "NYSE", supplierEntityID: "company:westinghouse-electric-co-llc", supplierName: "Westinghouse Electric Co. LLC", matchBasis: "the bundled supplier name carries the Westinghouse brand and is tracked as a Cameco public-parent research lead for Westinghouse exposure"),
    .init(issuerEntityID: "company:cameco-corp", issuerName: "Cameco Corp", securityEntityID: "security:ccj-listed-security", securityName: "CCJ listed security", cik: "1009001", secName: "CAMECO CORP", ticker: "CCJ", exchange: "NYSE", supplierEntityID: "company:westinghouse-electric-company-llc", supplierName: "Westinghouse Electric Company LLC", matchBasis: "the bundled supplier and certificate-holder name carries the Westinghouse brand and is tracked as a Cameco public-parent research lead for Westinghouse exposure"),
    .init(issuerEntityID: "company:brookfield-corp", issuerName: "Brookfield Corp", securityEntityID: "security:bn-listed-security", securityName: "BN listed security", cik: "1001085", secName: "BROOKFIELD Corp /ON/", ticker: "BN", exchange: "NYSE", supplierEntityID: "company:westinghouse-electric-co-llc", supplierName: "Westinghouse Electric Co. LLC", matchBasis: "the bundled supplier name carries the Westinghouse brand and is tracked as a Brookfield public-parent research lead for Westinghouse exposure"),
    .init(issuerEntityID: "company:brookfield-corp", issuerName: "Brookfield Corp", securityEntityID: "security:bn-listed-security", securityName: "BN listed security", cik: "1001085", secName: "BROOKFIELD Corp /ON/", ticker: "BN", exchange: "NYSE", supplierEntityID: "company:westinghouse-electric-company-llc", supplierName: "Westinghouse Electric Company LLC", matchBasis: "the bundled supplier and certificate-holder name carries the Westinghouse brand and is tracked as a Brookfield public-parent research lead for Westinghouse exposure"),
    .init(issuerEntityID: "company:ge-vernova-inc", issuerName: "GE Vernova Inc.", securityEntityID: "security:gev-listed-security", securityName: "GEV listed security", cik: "1996810", secName: "GE Vernova Inc.", ticker: "GEV", exchange: "NYSE", supplierEntityID: "company:ge-vernova-hitachi-nuclear-energy", supplierName: "GE Vernova Hitachi Nuclear Energy", matchBasis: "the bundled supplier and certificate-holder names carry the GE Vernova brand and SEC metadata lists GE Vernova as a public issuer"),
    .init(issuerEntityID: "company:ge-vernova-inc", issuerName: "GE Vernova Inc.", securityEntityID: "security:gev-listed-security", securityName: "GEV listed security", cik: "1996810", secName: "GE Vernova Inc.", ticker: "GEV", exchange: "NYSE", supplierEntityID: "company:hitachi-ge-vernova-nuclear-energy-ltd", supplierName: "Hitachi GE Vernova Nuclear Energy, Ltd.", matchBasis: "the bundled certificate-holder name carries the GE Vernova brand and SEC metadata lists GE Vernova as a public issuer"),
    .init(issuerEntityID: "company:ge-vernova-inc", issuerName: "GE Vernova Inc.", securityEntityID: "security:gev-listed-security", securityName: "GEV listed security", cik: "1996810", secName: "GE Vernova Inc.", ticker: "GEV", exchange: "NYSE", supplierEntityID: "company:ge-hitachi-nuclear-energy", supplierName: "GE Hitachi Nuclear Energy", matchBasis: "the bundled NRC vendor-inspection company name carries the GE Hitachi nuclear brand and is tracked as a GE Vernova public-parent research lead"),
    .init(issuerEntityID: "company:hitachi-ltd", issuerName: "Hitachi Ltd", securityEntityID: "security:hthiy-listed-security", securityName: "HTHIY listed security", cik: "47710", secName: "HITACHI LTD", ticker: "HTHIY", exchange: "OTC", supplierEntityID: "company:hitachi-ge-vernova-nuclear-energy-ltd", supplierName: "Hitachi GE Vernova Nuclear Energy, Ltd.", matchBasis: "the bundled certificate-holder name carries the Hitachi brand and SEC metadata lists Hitachi Ltd as a public issuer"),
    .init(issuerEntityID: "company:hitachi-ltd", issuerName: "Hitachi Ltd", securityEntityID: "security:hthiy-listed-security", securityName: "HTHIY listed security", cik: "47710", secName: "HITACHI LTD", ticker: "HTHIY", exchange: "OTC", supplierEntityID: "company:ge-hitachi-nuclear-energy", supplierName: "GE Hitachi Nuclear Energy", matchBasis: "the bundled NRC vendor-inspection company name carries the GE Hitachi nuclear brand and is tracked as a Hitachi public-parent research lead"),
    .init(issuerEntityID: "company:korea-electric-power-corp", issuerName: "Korea Electric Power Corp", securityEntityID: "security:kep-listed-security", securityName: "KEP listed security", cik: "887225", secName: "KOREA ELECTRIC POWER CORP", ticker: "KEP", exchange: "NYSE", supplierEntityID: "company:kepco-engineering-construction-company-inc", supplierName: "KEPCO Engineering & Construction Company, Inc.", matchBasis: "the bundled certificate-holder name carries the KEPCO brand and SEC metadata lists Korea Electric Power Corp as a public issuer"),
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
