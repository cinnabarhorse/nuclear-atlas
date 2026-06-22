import CoreModels
import Foundation
import Utilities

struct NEIComponentMapSeedDataset {
    static let scope = "nei_component_map"
    static let sourceID = "source:nei:new-nuclear-components-map"
    static let sourceEntityID = "source_document:nei-supply-chain-map-new-nuclear-components"
    static let minimumRelationshipCount = neiComponents.count

    var entities: [Entity]
    var components: [Component]
    var sources: [SourceDocument]
    var relationships: [Relationship]
    var evidence: [Evidence]

    static func make() -> NEIComponentMapSeedDataset {
        let accessDate = DateParsing.date("2026-06-22") ?? Date()
        let sourceURL = URL(string: "https://www.nei.org/getContentAsset/a19250d1-ebac-4d3d-baf8-bf7bd2b28e8d/8d8ff8d6-b2ae-401b-a63c-f6b108e809d2/Supply-Chain-Map-New-Reactor-Components-Final-Print-Version.pdf?language=en-US")
        let source = SourceDocument(
            id: sourceID,
            title: "NEI Supply Chain Map - New Nuclear Components",
            sourceType: .directory,
            publisher: "Nuclear Energy Institute",
            accessDate: accessDate,
            url: sourceURL,
            licenseNote: "Official NEI public supply-chain component map metadata; PDF is not bundled.",
            trustLevel: 72
        )
        let sourceEntity = Entity(
            id: sourceEntityID,
            canonicalName: "NEI Supply Chain Map New Nuclear Components",
            entityType: .sourceDocument,
            countryCode: "US",
            description: "Source-document node for the NEI new nuclear component supply-chain map.",
            nuclearExposureNote: "Component taxonomy source for research navigation; this is not a supplier claim by itself.",
            evidenceStrength: 72,
            componentCriticality: 70,
            investabilityNote: "Use this node to orient component searches before validating specific suppliers.",
            openQuestions: "Which mapped components have named, source-backed qualified suppliers and public parent exposure?"
        )

        let relationships = neiComponents.map { component in
            Relationship(
                id: "rel:nei-component-map:\(component.id.replacingOccurrences(of: "component:", with: ""))",
                subjectEntityID: sourceEntityID,
                predicate: .mentions,
                objectComponentID: component.id,
                relationshipScope: scope,
                confidenceScore: 70,
                reviewStatus: .accepted
            )
        }
        let evidence = neiComponents.map { component in
            Evidence(
                id: "evidence:rel:nei-component-map:\(component.id.replacingOccurrences(of: "component:", with: ""))",
                relationshipID: "rel:nei-component-map:\(component.id.replacingOccurrences(of: "component:", with: ""))",
                sourceID: sourceID,
                evidenceType: .industryDirectory,
                quote: "NEI component-map seed includes \(component.name) as a new-nuclear supply-chain component area.",
                sectionTitle: component.systemArea ?? "New nuclear component map"
            )
        }

        return NEIComponentMapSeedDataset(
            entities: [sourceEntity],
            components: neiComponents,
            sources: [source],
            relationships: relationships,
            evidence: evidence
        )
    }
}

private let neiComponents: [Component] = [
    Component(id: "component:nei-new-nuclear-components", name: "NEI New Nuclear Components", systemArea: "Supply Chain Map", description: "Root component group for the NEI new nuclear component supply-chain map."),
    Component(id: "component:nei-nuclear-island", name: "NEI Nuclear Island", parentComponentID: "component:nei-new-nuclear-components", systemArea: "Nuclear Island", description: "Reactor-side component group for new nuclear projects."),
    Component(id: "component:nei-turbine-island", name: "NEI Turbine Island", parentComponentID: "component:nei-new-nuclear-components", systemArea: "Turbine Island", description: "Power-conversion component group for new nuclear projects."),
    Component(id: "component:nei-balance-of-plant", name: "NEI Balance of Plant", parentComponentID: "component:nei-new-nuclear-components", systemArea: "Balance of Plant", description: "Plant-support component group for new nuclear projects."),
    Component(id: "component:nei-construction-and-site-services", name: "NEI Construction and Site Services", parentComponentID: "component:nei-new-nuclear-components", systemArea: "Construction and Services", description: "Construction, installation, and field-service group for new nuclear projects."),
    Component(id: "component:nei-reactor-vessel", name: "Reactor Vessel", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Large pressure-boundary vessel for reactor core containment."),
    Component(id: "component:nei-reactor-internals", name: "Reactor Internals", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Internal structures and assemblies inside the reactor vessel."),
    Component(id: "component:nei-steam-generator", name: "Steam Generator", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Heat exchanger that transfers reactor heat to the secondary steam system."),
    Component(id: "component:nei-reactor-coolant-pump", name: "Reactor Coolant Pump", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Primary-loop pump for reactor coolant circulation."),
    Component(id: "component:nei-pressurizer", name: "Pressurizer", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Primary-system pressure control equipment."),
    Component(id: "component:nei-control-rod-drive-mechanism", name: "Control Rod Drive Mechanism", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Reactivity-control drive equipment for control rods."),
    Component(id: "component:nei-nuclear-fuel-assemblies", name: "Nuclear Fuel Assemblies", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Fuel assembly component group used by reactor cores."),
    Component(id: "component:nei-fuel-handling-equipment", name: "Fuel Handling Equipment", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Equipment used for loading, moving, and storing fuel assemblies."),
    Component(id: "component:nei-containment-vessel", name: "Containment Vessel", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Containment boundary and related structural equipment."),
    Component(id: "component:nei-passive-safety-system", name: "Passive Safety System", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Safety equipment relying on passive heat-removal or gravity-driven functions."),
    Component(id: "component:nei-emergency-core-cooling-system", name: "Emergency Core Cooling System", parentComponentID: "component:nei-nuclear-island", systemArea: "Nuclear Island", description: "Safety injection and emergency cooling component group."),
    Component(id: "component:nei-main-steam-system", name: "Main Steam System", parentComponentID: "component:nei-turbine-island", systemArea: "Turbine Island", description: "Steam transport equipment between steam generation and turbine systems."),
    Component(id: "component:nei-feedwater-system", name: "Feedwater System", parentComponentID: "component:nei-turbine-island", systemArea: "Turbine Island", description: "Feedwater pumps, heaters, and supporting equipment."),
    Component(id: "component:nei-turbine-generator", name: "Turbine Generator", parentComponentID: "component:nei-turbine-island", systemArea: "Turbine Island", description: "Steam turbine and generator equipment for power conversion."),
    Component(id: "component:nei-condenser", name: "Condenser", parentComponentID: "component:nei-turbine-island", systemArea: "Turbine Island", description: "Heat-transfer equipment that condenses exhaust steam."),
    Component(id: "component:nei-moisture-separator-reheater", name: "Moisture Separator Reheater", parentComponentID: "component:nei-turbine-island", systemArea: "Turbine Island", description: "Steam-cycle moisture separation and reheating equipment."),
    Component(id: "component:nei-cooling-tower", name: "Cooling Tower", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Heat-rejection equipment for plant cooling systems."),
    Component(id: "component:nei-heat-exchanger", name: "Heat Exchanger", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Heat-transfer equipment used across plant systems."),
    Component(id: "component:nei-electrical-switchgear", name: "Electrical Switchgear", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Electrical distribution and switching equipment."),
    Component(id: "component:nei-transformers", name: "Transformers", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Electrical transformers for plant and grid interfaces."),
    Component(id: "component:nei-emergency-diesel-generator", name: "Emergency Diesel Generator", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Backup power generation equipment for safety and support loads."),
    Component(id: "component:nei-batteries-ups", name: "Batteries and UPS", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Battery and uninterruptible power supply systems."),
    Component(id: "component:nei-digital-instrumentation-control", name: "Digital Instrumentation and Control", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Plant instrumentation, controls, and digital control systems."),
    Component(id: "component:nei-radiation-monitoring", name: "Radiation Monitoring", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Radiological monitoring equipment for plant operations."),
    Component(id: "component:nei-hvac", name: "HVAC", parentComponentID: "component:nei-balance-of-plant", systemArea: "Balance of Plant", description: "Heating, ventilation, and air-conditioning systems."),
    Component(id: "component:nei-cranes-heavy-lift", name: "Cranes and Heavy Lift", parentComponentID: "component:nei-construction-and-site-services", systemArea: "Construction and Services", description: "Heavy-lift and crane equipment for construction and maintenance."),
    Component(id: "component:nei-modular-construction", name: "Modular Construction", parentComponentID: "component:nei-construction-and-site-services", systemArea: "Construction and Services", description: "Factory fabrication and modular assembly scope."),
    Component(id: "component:nei-piping-valves", name: "Piping and Valves", parentComponentID: "component:nei-construction-and-site-services", systemArea: "Construction and Services", description: "Piping, valve, and pressure-boundary installation scope."),
    Component(id: "component:nei-pumps", name: "Pumps", parentComponentID: "component:nei-construction-and-site-services", systemArea: "Construction and Services", description: "Pump equipment across process, cooling, and support systems."),
    Component(id: "component:nei-large-forgings", name: "Large Forgings", parentComponentID: "component:nei-construction-and-site-services", systemArea: "Construction and Services", description: "Large forged parts and heavy manufacturing scope."),
    Component(id: "component:nei-nondestructive-examination", name: "Nondestructive Examination", parentComponentID: "component:nei-construction-and-site-services", systemArea: "Construction and Services", description: "NDE inspection and test services used for nuclear-grade construction.")
]
