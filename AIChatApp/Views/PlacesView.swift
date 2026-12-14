//
//  PlaceView.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//
import SwiftUI
import MapKit

struct PlacesView: View {
    let places: [Place]
    @State private var position: MapCameraPosition
    
    init(places: [Place]) {
        self.places = places
        
        if let first = places.first {
            let coordinate = CLLocationCoordinate2D(
                latitude: first.latitude,
                longitude: first.longitude
            )
            let region = MKCoordinateRegion(
                center: coordinate,
                latitudinalMeters: 3_000,
                longitudinalMeters: 3_000
            )
            _position = State(initialValue: .region(region))
        } else {
            _position = State(initialValue: .automatic)
        }
        debugPrint("the places are -->> \(places)")
    }
    
    var body: some View {
        Map(position: $position) {
            ForEach(places) { place in
                Marker(place.name, coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude))
            }
        }
        .frame(height: 250)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    PlacesView(places: [Place(name: "Sanjeev", address: "Burari", latitude: 29.12312, longitude: -95.21)])
}
