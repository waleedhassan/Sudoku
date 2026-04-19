import SwiftUI

struct SudokuGridView: View {
    @ObservedObject var state: GameState

    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 0),
        count: 9
    )

    var body: some View {
        GeometryReader { geo in
            let cellSize = geo.size.width / 9

            ZStack(alignment: .topLeading) {
                LazyVGrid(columns: columns, spacing: 0) {
                    ForEach(0..<81, id: \.self) { index in
                        SudokuCellView(index: index, size: cellSize, state: state)
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.1)) {
                                    if state.selectedIndex == index {
                                        state.selectedIndex = nil
                                    } else {
                                        state.selectedIndex = index
                                    }
                                }
                            }
                    }
                }

                BoxBorderOverlay()
                    .allowsHitTesting(false)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .black.opacity(0.09), radius: 8, x: 0, y: 4)
    }
}

// MARK: - 3×3 box border overlay

private struct BoxBorderOverlay: View {
    var body: some View {
        Canvas { ctx, size in
            let w = size.width  / 3
            let h = size.height / 3
            var path = Path()
            for i in 1..<3 {
                let x = w * CGFloat(i)
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                let y = h * CGFloat(i)
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            ctx.stroke(
                path,
                with: .color(Color(.label).opacity(0.72)),
                style: StrokeStyle(lineWidth: 2.5)
            )
        }
    }
}
