//
//  ParkingSpot.swift
//  ParkingApp
//
//  Created by Jakub Elis on 06.03.2026.
//

struct ParkingSpot: Identifiable, Decodable {
    let id: Int
    let number: Int
    var status: SpotStatus
}
