import SwiftUI

struct HomeView: View {
    @StateObject private var bestTimes = BestTimesStore.shared
    @State private var selectedDifficulty: Difficulty = .medium
    @State private var isGenerating = false
    @State private var generatedBoard: SudokuBoard? = nil
    @State private var navigateToGame = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 36) {
                        // Logo
                        VStack(spacing: 6) {
                            Text("SUDOKU")
                                .font(.system(size: 46, weight: .black, design: .rounded))
                                .foregroundStyle(Color(.label))
                            Text("Classic Number Puzzle")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 52)

                        // Difficulty picker
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Difficulty")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)

                            HStack(spacing: 8) {
                                ForEach(Difficulty.allCases) { diff in
                                    DifficultyPill(
                                        difficulty: diff,
                                        isSelected: selectedDifficulty == diff
                                    ) {
                                        selectedDifficulty = diff
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)

                        // Best times card
                        BestTimesCard(
                            bestTimes: bestTimes,
                            selectedDifficulty: selectedDifficulty
                        )
                        .padding(.horizontal, 20)

                        // New Game button
                        Button("New Game") {
                            startGeneration()
                        }
                        .buttonStyle(PrimaryButtonStyle(color: selectedDifficulty.color))
                        .padding(.horizontal, 40)
                        .disabled(isGenerating)

                        Spacer(minLength: 40)
                    }
                }

                // Generation loading overlay
                if isGenerating {
                    Color(.systemBackground).opacity(0.8)
                        .ignoresSafeArea()
                    VStack(spacing: 16) {
                        ProgressView()
                            .scaleEffect(1.4)
                        Text("Generating puzzle…")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToGame) {
                if let board = generatedBoard {
                    GameView(board: board, difficulty: selectedDifficulty)
                }
            }
        }
    }

    private func startGeneration() {
        isGenerating = true
        let diff = selectedDifficulty
        Task {
            let board = await Task.detached(priority: .userInitiated) {
                SudokuGenerator.generate(difficulty: diff)
            }.value
            await MainActor.run {
                generatedBoard  = board
                isGenerating    = false
                navigateToGame  = true
            }
        }
    }
}

// MARK: - Sub-views

private struct DifficultyPill: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(difficulty.rawValue)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(isSelected ? .white : difficulty.color)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(
                    isSelected
                        ? difficulty.color
                        : difficulty.color.opacity(0.12)
                )
                .clipShape(Capsule())
        }
        .animation(.easeInOut(duration: 0.15), value: isSelected)
    }
}

private struct BestTimesCard: View {
    @ObservedObject var bestTimes: BestTimesStore
    let selectedDifficulty: Difficulty

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Personal Bests")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            Divider()

            ForEach(Difficulty.allCases) { diff in
                HStack {
                    Circle()
                        .fill(diff.color)
                        .frame(width: 8, height: 8)
                    Text(diff.rawValue)
                        .font(.subheadline)
                    Spacer()
                    if let best = bestTimes.best(for: diff) {
                        Text(TimerFormatter.format(best))
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .foregroundStyle(diff == selectedDifficulty ? diff.color : Color(.label))
                    } else {
                        Text("—")
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    diff == selectedDifficulty
                        ? diff.color.opacity(0.06)
                        : Color.clear
                )
                if diff != Difficulty.allCases.last {
                    Divider().padding(.horizontal, 16)
                }
            }
        }
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 3)
    }
}
