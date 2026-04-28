import SwiftUI

struct StreakBadge: View {
    let streak: Int

    var body: some View {
        HStack(spacing: 6) {
            Text("🔥")
                .font(.title2)
            VStack(alignment: .leading) {
                Text("\(streak)")
                    .font(.title2.bold())
                Text("day streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(streak > 0 ? Color.orange.opacity(0.15) : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
