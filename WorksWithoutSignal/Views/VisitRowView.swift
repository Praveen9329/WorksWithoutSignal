import SwiftUI

struct VisitRowView: View {
    let visit: Visit

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top) {
                    title
                    Spacer(minLength: 8)
                    status
                }
                VStack(alignment: .leading, spacing: 8) {
                    title
                    status
                }
            }
            if !visit.note.isEmpty {
                Text(visit.note)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Label {
                Text(visit.createdAt, format: .dateTime.hour().minute())
            } icon: {
                Image(systemName: "clock")
            }
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
    }

    private var title: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(visit.shopName).font(.headline)
            Text(visit.outcome).font(.subheadline).foregroundStyle(.secondary)
        }
    }

    private var status: some View {
        Label(visit.syncStatus.rawValue.capitalized, systemImage: icon)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(color.opacity(0.12), in: Capsule())
    }

    private var icon: String {
        switch visit.syncStatus {
        case .pending: "clock"
        case .synced: "checkmark.circle.fill"
        case .failed: "exclamationmark.circle.fill"
        }
    }

    private var color: Color {
        switch visit.syncStatus {
        case .pending: .orange
        case .synced: .green
        case .failed: .red
        }
    }
}
