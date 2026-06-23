# Confidence Scoring

Confidence is deterministic and inspectable. The scorer starts from the strongest evidence base score, applies modifiers, clamps the result to `0...100`, and maps the score to a tier.

## Base scores

| Evidence type | Score |
| --- | ---: |
| Regulatory inspection or filing naming relationship | 70 |
| Company filing naming customer, supplier, project, or contract | 65 |
| Contract announcement naming both parties | 65 |
| Certification holder record | 50 |
| Industry directory category listing | 40 |
| Company website capability claim | 35 |
| Press release co-mention | 30 |
| Generic article mention | 20 |
| User note only | 5 |

## Modifiers

| Modifier | Adjustment |
| --- | ---: |
| Two or more independent sources | +10 |
| Three or more independent sources | +15 |
| Recent source | +5 |
| Regulator or standards body source | +10 |
| Exact component named | +10 |
| Capability only, no direct customer relationship | -20 |
| Self-published only | -10 |
| Fuzzy entity match | -10 |
| Inferred relationship | -25 |

## Tiers

| Score | Tier |
| --- | --- |
| 90 to 100 | `verified_direct` |
| 70 to 89 | `strong_public_evidence` |
| 50 to 69 | `qualified_or_capable` |
| 30 to 49 | `weak_inferred` |
| 0 to 29 | `unverified` |
