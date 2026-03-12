//
//  ParkingSpotView.swift
//  ParkingApp
//
//  Created by Jakub Elis on 06.03.2026.
//

import SwiftUI

struct ParkingSpotView: View {
    let spot: ParkingSpot
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(spot.status.color)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(spot.status.color.opacity(0.6), lineWidth: 2)
                        .shadow(color: .black.opacity(0.2), radius: 3)
                )
            Text(String(spot.number))
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            if spot.status == .occupied {
                Image(systemName: "car.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.white.opacity(0.4))
            }
        }
        .frame(width: 52, height: 72)
        .opacity(spot.status == .occupied ? 0.85 : 1.0)
    }
}

#Preview {
    ParkingSpotView(spot: ParkingSpot(id: 1, number: 1, status: SpotStatus.available))
}
