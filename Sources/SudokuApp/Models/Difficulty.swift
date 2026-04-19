import SwiftUI

enum Difficulty: String, CaseIterable, Identifiable {
    case easy   = "Easy"
    case medium = "Medium"
    case hard   = "Hard"
    case expert = "Expert"

    var id: String { rawValue }

    var givenCount: Int {
        switch self {
        case .easy:   return 36
        case .medium: return 30
        case .hard:   return 25
        case .expert: return 22
        }
    }

    var mistakeLimit: Int { 3 }

    var color: Color {
        switch self {
        case .easy:   return .green
        case .medium: return .blue
        case .hard:   return .orange
        case .expert: return .red
        }
    }
}
