//
//  SpotStatus.swift
//  ParkingApp
//
//  Created by Jakub Elis on 06.03.2026.
//

import SwiftUI

enum SpotStatus: String, Decodable {
    case available, occupied
    
    var color: Color {
        switch self {
        case .available: return Color(red: 0.188, green: 0.820, blue: 0.345)
        case .occupied:  return Color(red: 1.0, green: 0.271, blue: 0.227)
        }
    }
    
    var label: String {
        switch self {
        case .available: return "Available"
        case .occupied:  return "Occupied"
        }
    }
}
