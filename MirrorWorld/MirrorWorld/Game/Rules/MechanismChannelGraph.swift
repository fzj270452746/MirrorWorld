import Foundation

struct MechanismChannelNode: Hashable, Sendable {
    let objectID: String
    let kind: BoardObjectKind
    let channel: Int?
    let side: WorldSide
    let isTrigger: Bool
    let isReceiver: Bool
}

struct MechanismChannelEdge: Hashable, Sendable {
    let sourceID: String
    let destinationID: String
    let channel: Int
    let direction: String
}

struct MechanismChannelGraph: Sendable {
    let nodes: [MechanismChannelNode]
    let edges: [MechanismChannelEdge]

    var channels: [Int] {
        Set(nodes.compactMap(\.channel)).sorted()
    }

    func nodes(on channel: Int) -> [MechanismChannelNode] {
        nodes.filter { $0.channel == channel }
    }

    func triggerNodes() -> [MechanismChannelNode] {
        nodes.filter(\.isTrigger)
    }

    func receiverNodes() -> [MechanismChannelNode] {
        nodes.filter(\.isReceiver)
    }

    func hasFeedbackLoop(on channel: Int) -> Bool {
        let channelNodes = Set(nodes(on: channel).map(\.objectID))
        let adjacency = Dictionary(grouping: edges.filter { $0.channel == channel }, by: \.sourceID)
        var visited: Set<String> = []
        var active: Set<String> = []
        for nodeID in channelNodes where containsCycle(nodeID, adjacency: adjacency, visited: &visited, active: &active) {
            return true
        }
        return false
    }

    func summary() -> String {
        if nodes.isEmpty { return "This board has no linked mechanisms." }
        let triggerCount = triggerNodes().count
        let receiverCount = receiverNodes().count
        return "\(nodes.count) mechanisms · \(channels.count) channels · \(triggerCount) triggers · \(receiverCount) receivers"
    }

    private func containsCycle(
        _ nodeID: String,
        adjacency: [String: [MechanismChannelEdge]],
        visited: inout Set<String>,
        active: inout Set<String>
    ) -> Bool {
        if active.contains(nodeID) { return true }
        if visited.contains(nodeID) { return false }
        visited.insert(nodeID)
        active.insert(nodeID)
        for edge in adjacency[nodeID] ?? [] {
            if containsCycle(edge.destinationID, adjacency: adjacency, visited: &visited, active: &active) { return true }
        }
        active.remove(nodeID)
        return false
    }
}

final class MechanismChannelGraphBuilder {
    func build(level: LevelDefinition) -> MechanismChannelGraph {
        var nodes: [MechanismChannelNode] = []
        var edges: [MechanismChannelEdge] = []
        for side in WorldSide.allCases {
            let definitions = level.objects.filter { $0.side == nil || $0.side == side }
            for definition in definitions {
                let isTrigger = definition.kind == .switchButton || definition.kind == .pressurePlate || definition.kind == .clock
                let isReceiver = !isTrigger && definition.channel != nil
                nodes.append(MechanismChannelNode(
                    objectID: "\(side.rawValue)-\(definition.id)",
                    kind: definition.kind,
                    channel: definition.channel,
                    side: side,
                    isTrigger: isTrigger,
                    isReceiver: isReceiver
                ))
            }
            for trigger in definitions where trigger.kind == .switchButton || trigger.kind == .pressurePlate || trigger.kind == .clock {
                guard let channel = trigger.channel else { continue }
                for receiver in definitions where receiver.id != trigger.id && receiver.channel == channel {
                    edges.append(MechanismChannelEdge(
                        sourceID: "\(side.rawValue)-\(trigger.id)",
                        destinationID: "\(side.rawValue)-\(receiver.id)",
                        channel: channel,
                        direction: "toggle"
                    ))
                }
            }
        }
        return MechanismChannelGraph(nodes: nodes, edges: edges)
    }

    func warnings(for graph: MechanismChannelGraph) -> [String] {
        var warnings: [String] = []
        for channel in graph.channels {
            let channelNodes = graph.nodes(on: channel)
            let hasTrigger = channelNodes.contains(where: \.isTrigger)
            let hasReceiver = channelNodes.contains(where: \.isReceiver)
            if !hasTrigger { warnings.append("Channel \(channel) has receivers but no trigger.") }
            if !hasReceiver { warnings.append("Channel \(channel) has a trigger but no receiver.") }
            if graph.hasFeedbackLoop(on: channel) { warnings.append("Channel \(channel) contains a feedback loop.") }
        }
        return warnings
    }
}
