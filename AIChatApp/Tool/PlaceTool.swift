//
//  PlaceTool.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import Foundation
import FoundationModels
import CoreLocation
import MapKit


@MainActor
final class PlaceResultsStore {
    var places: [Place] = []
}

struct PlaceTool: Tool {
    let locationManager: LocationManager
    let store: PlaceResultsStore
    
    let name: String = "searchNearByPlaces"
    let description: String = """
        Search for places near the user's current location such as restaurants, cafes, gyms, stores and other points of interest.
        Use this tool when the user asks to find nearby places or local businesses.
        """
    
    @Generable
    struct Arguments {
        @Guide(description: "The type of places or search item such as sushi, pizza, burger, coffee, gym or pharmacy.")
        let query: String
    }
    
    func call(arguments: Arguments) async throws -> [Place] {
        let location = try await locationManager.requestLocation()
        let userCoordinates = location.coordinate
        
        let query = arguments.query.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = query
        request.region = MKCoordinateRegion(center: userCoordinates, latitudinalMeters: 3_200, longitudinalMeters: 3_200)
        
        let search = MKLocalSearch(request: request)
        let response = try await search.start()
        
        if response.mapItems.isEmpty {
            return []
        }
        
        let results = response.mapItems.prefix(5).compactMap({ item -> Place? in
            let place = Place(name: item.name ?? "", address: item.address?.fullAddress ?? "", latitude: item.location.coordinate.latitude, longitude: item.location.coordinate.longitude)
            return place
        })
        
        await MainActor.run {
            store.places = results
        }
        
        return results
    }
    
}
