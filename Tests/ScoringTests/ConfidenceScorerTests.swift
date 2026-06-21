import CoreModels
import Scoring
import XCTest

final class ConfidenceScorerTests: XCTestCase {
    func testDeterministicScoringAppliesModifiersAndTier() {
        let asOf = Date(timeIntervalSince1970: 1_800_000_000)
        let recent = asOf.addingTimeInterval(-60 * 60 * 24 * 120)
        let result = ConfidenceScorer().score(ConfidenceInput(
            evidenceItems: [
                EvidenceScoringItem(evidenceType: .regulatoryInspection, publisher: "NRC", publicationDate: recent, namesExactComponent: true),
                EvidenceScoringItem(evidenceType: .companyFiling, publisher: "Issuer", publicationDate: recent)
            ],
            relationshipPredicate: .suppliesTo,
            entityMatchQuality: .exact,
            isInferred: false,
            provesDirectCustomerRelationship: true,
            asOf: asOf
        ))

        XCTAssertEqual(result.score, 100)
        XCTAssertEqual(result.tier, .verifiedDirect)
    }

    func testCapabilityAndInferencePenalties() {
        let result = ConfidenceScorer().score(ConfidenceInput(
            evidenceItems: [
                EvidenceScoringItem(evidenceType: .industryDirectory, publisher: "Directory", isSelfPublished: true)
            ],
            relationshipPredicate: .likelyRelatedTo,
            entityMatchQuality: .fuzzy,
            isInferred: true,
            provesDirectCustomerRelationship: false,
            asOf: Date(timeIntervalSince1970: 1_800_000_000)
        ))

        XCTAssertEqual(result.score, 0)
        XCTAssertEqual(result.tier, .unverified)
    }
}
