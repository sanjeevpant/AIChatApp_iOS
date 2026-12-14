//
//  LocationManager.swift
//  AIChatApp
//
//  Created by Sanjeev Pant on 14/12/26.
//

import CoreLocation
import Foundation
import Observation

enum LocationError: LocalizedError, Equatable {
    case permissionDenied
    case restricted
    case unableToFindLocation
    case coreLocation(String)
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Location Permission denied. Please unable it from Settings."
        case .restricted:
            return "Location acccess is restricted."
        case .unableToFindLocation:
            return "Unable to determine your location right now."
        case .coreLocation(let message):
            return message
        }
    }
}

@Observable
class LocationManager: NSObject {
    var manager: CLLocationManager
    var location: CLLocation?
    var error: LocationError?
    
    override init() {
        let locationManager = CLLocationManager()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = kCLDistanceFilterNone
        self.manager = locationManager
        super.init()
        self.manager.delegate = self
        self.manager.requestWhenInUseAuthorization()
    }
    
    func requestLocation() async throws -> CLLocation {
        for try await update in CLLocationUpdate.liveUpdates() {
            if let location = update.location {
                return location
            }
        }
        throw LocationError.unableToFindLocation
    }
}

extension LocationManager: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: any Error) {
        self.error = .coreLocation(error.localizedDescription)
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        self.location = location
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .restricted:
            error = .restricted
        case .denied:
            error = .permissionDenied
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        @unknown default:
            error = .coreLocation("Unknown authorisation status")
        }
    }
    
}

