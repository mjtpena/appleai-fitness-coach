import SwiftUI
import Charts

struct WeightChart: View {
    let metrics: [BodyMetric]

    var body: some View {
        Chart(metrics) { metric in
            if let date = metric.date {
                LineMark(
                    x: .value("Date", date),
                    y: .value("Weight (kg)", metric.weightKg)
                )
                .foregroundStyle(.orange)
                .interpolationMethod(.catmullRom)
                PointMark(
                    x: .value("Date", date),
                    y: .value("Weight (kg)", metric.weightKg)
                )
                .foregroundStyle(.orange)
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                AxisGridLine()
                AxisValueLabel(format: .dateTime.month().day())
            }
        }
    }
}
