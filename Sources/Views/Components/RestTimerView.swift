import SwiftUI

struct RestTimerView: View {
    let timeRemaining: Int
    let totalTime: Int
    let onSkip: () -> Void

    private var progress: Double {
        guard totalTime > 0 else { return 0 }
        return Double(timeRemaining) / Double(totalTime)
    }

    var body: some View {
        VStack(spacing: 12) {
            Text("Rest Time")
                .font(.headline)
                .foregroundStyle(.secondary)

            ZStack {
                Circle()
                    .stroke(Color(.systemGray5), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.orange, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 1), value: progress)
                Text("\(timeRemaining)s")
                    .font(.title.bold())
            }
            .frame(width: 100, height: 100)

            Button("Skip Rest", action: onSkip)
                .font(.subheadline)
                .foregroundStyle(.orange)
        }
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
