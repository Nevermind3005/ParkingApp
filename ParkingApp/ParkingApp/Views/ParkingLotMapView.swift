//
//  ParkingLotMapView.swift
//  ParkingApp
//
//  Created by Jakub Elis on 06.03.2026.
//
import SwiftUI
import Combine

struct ParkingLotMapView: View {
    @StateObject private var viewModel = ParkingLotViewModel()
    @State private var currentTime = Date()

    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(currentTime, style: .time)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.gray)
                        .textCase(.uppercase)
                        .kerning(1.5)
                    Text("Parking Lot")
                        .font(.system(size: 32, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                    Text("UKF - Nitra")
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                }
                Spacer()
                VStack(spacing: 2) {
                    Text("\(viewModel.availableCount)")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 0.188, green: 0.820, blue: 0.345))
                    Text("of \(viewModel.totalCount) free")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(Color(red: 0.188, green: 0.820, blue: 0.345).opacity(0.8))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(red: 0.188, green: 0.820, blue: 0.345).opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(Color(red: 0.188, green: 0.820, blue: 0.345).opacity(0.3), lineWidth: 1.5)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .padding(.horizontal, 20)
            ScrollView {
                VStack(spacing: 16) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 48))], spacing: 16) {
                        ForEach(viewModel.spots, id: \.self.id) { spot in
                            ParkingSpotView(spot: spot)
                        }
                    }
                }
                .padding(20)
                .background(Color(white: 0.11))
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .overlay(RoundedRectangle(cornerRadius: 24).strokeBorder(Color.white.opacity(0.08), lineWidth: 1))
                .padding(.horizontal, 20)
            }
        }
        .onReceive(timer) { currentTime = $0 }
        .onAppear { viewModel.startPolling() }      // ← start polling
        .onDisappear { viewModel.stopPolling() }    // ← stop polling
        .alert("Error", isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) { }
            Button("Retry") { viewModel.startPolling() }  // ← restart polling on retry
        } message: {
            Text(viewModel.errorMessage ?? "Unknown error")
        }
    }
}

#Preview {
    ParkingLotMapView()
}
