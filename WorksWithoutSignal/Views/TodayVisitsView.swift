import SwiftUI
import SwiftData

struct TodayVisitsView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Visit.createdAt, order: .reverse) private var allVisits: [Visit]
    @StateObject private var viewModel = VisitsViewModel()
    @StateObject private var network = NetworkMonitor()
    @State private var showingAddVisit = false

    private var todayVisits: [Visit] {
        allVisits.filter { Calendar.current.isDateInToday($0.createdAt) }
    }

    private var unsyncedCount: Int {
        todayVisits.filter { $0.syncStatus != .synced }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    overview
                    HStack {
                        Text("Visit activity").font(.title2.bold())
                        Spacer()
                        Button {
                            Task { await viewModel.retryUnsynced(todayVisits, context: context, online: network.isConnected) }
                        } label: {
                            if viewModel.isRetrying {
                                ProgressView()
                            } else {
                                Label("Retry sync", systemImage: "arrow.clockwise")
                            }
                        }
                        .font(.subheadline.weight(.semibold))
                        .disabled(!network.isConnected || viewModel.isRetrying || unsyncedCount == 0)
                    }

                    if todayVisits.isEmpty {
                        emptyState
                    } else {
                        ForEach(todayVisits) { visit in
                            VisitRowView(visit: visit)
                        }
                    }
                }
                .padding()
                .frame(maxWidth: 720)
                .frame(maxWidth: .infinity)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Today's Visits")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAddVisit = true } label: {
                        Label("Add visit", systemImage: "plus")
                    }
                    .accessibilityLabel("Add visit")
                }
            }
            .sheet(isPresented: $showingAddVisit) {
                AddVisitView(viewModel: viewModel, network: network)
            }
            .alert("Visit storage", isPresented: errorBinding) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
            .task(id: network.isConnected) {
                if network.isConnected {
                    await viewModel.retryUnsynced(allVisits, context: context, online: true)
                }
            }
        }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label(network.isConnected ? "Online" : "Offline", systemImage: network.isConnected ? "wifi" : "wifi.slash")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.white.opacity(0.18), in: Capsule())
                Spacer()
                Text(.now, format: .dateTime.weekday(.abbreviated).month(.abbreviated).day())
                    .font(.caption.weight(.medium))
            }
            Text("Field visit overview").font(.title2.bold())
            HStack(spacing: 24) {
                metric("Visits today", value: todayVisits.count)
                metric("Awaiting sync", value: unsyncedCount)
            }
            if !network.isConnected {
                Text("Visits are saved on this device until sync is available.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.85))
            }
        }
        .foregroundStyle(.white)
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [Color(red: 0.06, green: 0.30, blue: 0.34), Color(red: 0.10, green: 0.44, blue: 0.40)], startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }

    private func metric(_ title: String, value: Int) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value, format: .number).font(.title.bold().monospacedDigit())
            Text(title).font(.caption).foregroundStyle(.white.opacity(0.85))
        }
        .accessibilityElement(children: .combine)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "mappin.and.ellipse")
                .font(.system(size: 34))
                .foregroundStyle(.teal)
                .padding(16)
                .background(.teal.opacity(0.12), in: Circle())
            Text("No visits yet").font(.headline)
            Text("Log your first shop visit for today.")
                .font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Add visit", systemImage: "plus") { showingAddVisit = true }
                .buttonStyle(.borderedProminent)
                .tint(.teal)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }

    private var errorBinding: Binding<Bool> {
        Binding(get: { viewModel.errorMessage != nil }, set: { if !$0 { viewModel.errorMessage = nil } })
    }
}
