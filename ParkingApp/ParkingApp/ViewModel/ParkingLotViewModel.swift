//
//  ParkingLotViewModel.swift
//  ParkingApp
//
//  Created by Jakub Elis on 06.03.2026.
//
import Foundation
import Combine

@MainActor
class ParkingLotViewModel: ObservableObject {
    @Published var spots: [ParkingSpot]
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAlert = false

    private var pollingTask: Task<Void, Never>?

    init() {
        spots = [
            ParkingSpot(id: 1, number: 1, status: SpotStatus.available),
            ParkingSpot(id: 2, number: 2, status: SpotStatus.available),
            ParkingSpot(id: 3, number: 3, status: SpotStatus.available)
        ]
    }

    var availableCount: Int { spots.filter { $0.status == .available }.count }
    var totalCount: Int { spots.count }

    func startPolling() {
        stopPolling() // Avoid duplicate tasks
        pollingTask = Task {
            while !Task.isCancelled {
                await loadSpots()
                try? await Task.sleep(nanoseconds: 200_000_000) // 200ms
            }
        }
    }

    func stopPolling() {
        pollingTask?.cancel()
        pollingTask = nil
    }

    func loadSpots() async {
        // Skip if a fetch is already in progress
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            spots = try await ParkingService.shared.fetchSpaces()
        } catch {
            errorMessage = error.localizedDescription
            showAlert = true
            print(errorMessage!)
        }
    }
}
