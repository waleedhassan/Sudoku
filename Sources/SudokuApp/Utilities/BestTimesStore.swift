import Foundation

final class BestTimesStore: ObservableObject {

    static let shared = BestTimesStore()

    @Published private(set) var times: [Difficulty: Int] = [:]

    private init() {
        for diff in Difficulty.allCases {
            let key = storageKey(for: diff)
            if let stored = UserDefaults.standard.object(forKey: key) as? Int {
                times[diff] = stored
            }
        }
    }

    func best(for difficulty: Difficulty) -> Int? {
        times[difficulty]
    }

    func submit(seconds: Int, for difficulty: Difficulty) {
        let key = storageKey(for: difficulty)
        if let current = times[difficulty], current <= seconds { return }
        times[difficulty] = seconds
        UserDefaults.standard.set(seconds, forKey: key)
    }

    private func storageKey(for difficulty: Difficulty) -> String {
        "best_\(difficulty.rawValue.lowercased())"
    }
}
