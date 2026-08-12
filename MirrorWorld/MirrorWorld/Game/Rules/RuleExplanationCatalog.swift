import Foundation

struct MirrorRuleChapter: Hashable, Sendable {
    let rule: MirrorRuleKind
    let title: String
    let summary: String
    let translation: String
    let planningAdvice: String
    let warning: String
    let difficulty: Int
    let examples: [String]
}

final class RuleExplanationCatalog {
    static let shared = RuleExplanationCatalog()

    private let chapters: [MirrorRuleKind: MirrorRuleChapter] = [
        .perfect: MirrorRuleChapter(rule: .perfect, title: "Perfect Mirror", summary: "The cleanest law: a decision travels without changing direction.", translation: "Up becomes up. Left becomes left.", planningAdvice: "Solve the two worlds as one route first, then watch for obstacles that exist on only one side.", warning: "The worlds share motion, not necessarily space.", difficulty: 1, examples: ["A swipe right advances both tiles right.", "A pressure plate can still change only one side." ]),
        .horizontal: MirrorRuleChapter(rule: .horizontal, title: "Horizontal Mirror", summary: "Left and right are reversed across the vertical mirror line.", translation: "Left becomes right. Up and down stay unchanged.", planningAdvice: "Draw an invisible vertical line through the board and imagine the reflected arrow before you swipe.", warning: "A horizontal-looking route is not symmetric when the start columns differ.", difficulty: 2, examples: ["A left swipe in teal becomes a right swipe in blue.", "Vertical movement remains predictable." ]),
        .vertical: MirrorRuleChapter(rule: .vertical, title: "Vertical Mirror", summary: "Up and down trade places while horizontal motion stays true.", translation: "Up becomes down. Left and right stay unchanged.", planningAdvice: "Read targets by height first. A route that rises in teal may descend in the reflection.", warning: "The lower edge of one world can be the upper edge of the other.", difficulty: 2, examples: ["An up swipe in teal becomes a down swipe in blue.", "Horizontal pushes keep their direction." ]),
        .delayed: MirrorRuleChapter(rule: .delayed, title: "Delayed Mirror", summary: "The reflection arrives after a measured beat.", translation: "Your route moves now; the mirror catches up later.", planningAdvice: "Leave room for the pending reflection. A second swipe can be legal in teal but collide when the first pulse arrives.", warning: "Undo restores queued pulses as well as visible positions.", difficulty: 3, examples: ["Two queued pulses resolve in sequence.", "A clock can alter the board between pulses." ]),
        .rotated: MirrorRuleChapter(rule: .rotated, title: "Rotating Mirror", summary: "Every reflected direction turns clockwise.", translation: "Up becomes right. Right becomes down.", planningAdvice: "Think in arrows, not destinations. Rotate the arrow before checking walls and targets.", warning: "A safe teal step can become a dangerous blue step after rotation.", difficulty: 3, examples: ["A left swipe becomes an up swipe.", "Repeated swipes trace a quarter-turning route." ]),
        .random: MirrorRuleChapter(rule: .random, title: "Flux Mirror", summary: "The mirror law changes in a deterministic pulse sequence.", translation: "The current law is announced after each move.", planningAdvice: "Use the move counter. The sequence is deterministic, so observe before committing to a long route.", warning: "Random means unpredictable at first, not unknowable forever.", difficulty: 4, examples: ["The same board produces the same sequence for the same seed.", "A hint names the current strategic route." ]),
        .broken: MirrorRuleChapter(rule: .broken, title: "Broken Mirror", summary: "Some pulses fail to cross the mirror and leave no reflection.", translation: "A pulse may be visible only in the real world.", planningAdvice: "Keep a safe setup for the next successful pulse. A missed reflection is a tempo, not always a mistake.", warning: "Do not assume both tiles still occupy paired coordinates.", difficulty: 4, examples: ["Every third pulse is guaranteed to cross.", "A dropped pulse never enters the delay queue." ]),
        .oneWay: MirrorRuleChapter(rule: .oneWay, title: "One-Way Mirror", summary: "Only the teal world initiates motion; the reflection never feeds back.", translation: "The right world can react, but never controls the next choice.", planningAdvice: "Treat the blue side as a forecast. Solve the source route while checking its consequences.", warning: "A reflected mechanism cannot be directly tapped to fix the source.", difficulty: 3, examples: ["A pressure plate in blue can toggle blue objects.", "Teal remains the only input surface." ]),
        .echo: MirrorRuleChapter(rule: .echo, title: "Echo Mirror", summary: "Each move creates an immediate pulse and a second echo.", translation: "One swipe produces two blue-world steps.", planningAdvice: "Plan the destination after both pulses. The first landing is temporary information.", warning: "The echo can push a tile into a wall even when the first pulse was safe.", difficulty: 4, examples: ["The second pulse arrives after 0.18 seconds.", "Undo removes the full pair as one decision." ]),
        .ghost: MirrorRuleChapter(rule: .ghost, title: "Ghost Mirror", summary: "The reflection moves, then fades to a quiet afterimage.", translation: "The blue tile remains in the world but becomes hard to read.", planningAdvice: "Use target rings and interaction feedback as your anchors when the tile fades.", warning: "A faded tile still occupies a cell and can block another move.", difficulty: 4, examples: ["Fog does not hide shadow tiles.", "A ghost pulse can still satisfy a target." ])
    ]

    func chapter(for rule: MirrorRuleKind) -> MirrorRuleChapter {
        chapters[rule]!
    }

    func chaptersSorted() -> [MirrorRuleChapter] {
        MirrorRuleKind.allCases.map(chapter(for:))
    }

    func chapters(upTo difficulty: Int) -> [MirrorRuleChapter] {
        chaptersSorted().filter { $0.difficulty <= difficulty }
    }

    func search(_ query: String) -> [MirrorRuleChapter] {
        let normalized = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalized.isEmpty else { return chaptersSorted() }
        return chaptersSorted().filter { chapter in
            [chapter.title, chapter.summary, chapter.translation, chapter.planningAdvice, chapter.warning, chapter.examples.joined(separator: " ")]
                .joined(separator: " ")
                .lowercased()
                .contains(normalized)
        }
    }

    func difficultyLabel(_ value: Int) -> String {
        switch value {
        case 1: return "FOUNDATION"
        case 2: return "READABLE"
        case 3: return "TACTICAL"
        default: return "EXPERT"
        }
    }
}
