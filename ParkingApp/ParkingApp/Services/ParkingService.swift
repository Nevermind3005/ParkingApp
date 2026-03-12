//
//  ParkingService.swift
//  ParkingApp
//
//  Created by Jakub Elis on 06.03.2026.
//

import Foundation

class ParkingService {
    static let shared = ParkingService()
    private let baseUrl = "http://172.20.10.4:42069"
    
    func fetchSpaces() async throws -> [ParkingSpot] {
        guard let url = URL(string: "\(baseUrl)/parking-spaces") else {
            throw URLError(.badURL)
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        // Print the actual status code and raw response so you can debug
        print("Status code: \(http.statusCode)")
        print("Response body: \(String(data: data, encoding: .utf8) ?? "nil")")
        
        guard http.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([ParkingSpot].self, from: data)
    }
}
