//
//  CodableAppStorage.swift
//  Moda
//
//  Created by Alexis on 2026/03/04.
//
import Foundation
import SwiftUI

@propertyWrapper
struct CodableAppStorage<Value: Codable>: DynamicProperty {
    private let key: String
    private let defaultValue: Value
    private let store: UserDefaults

    init(_ key: String, defaultValue: Value, store: UserDefaults = .standard) {
        self.key = key
        self.defaultValue = defaultValue
        self.store = store
    }

    var wrappedValue: Value {
        get {
            guard let data = store.data(forKey: key) else { return defaultValue }
            return (try? JSONDecoder().decode(Value.self, from: data)) ?? defaultValue
        }
        nonmutating set {
            if let data = try? JSONEncoder().encode(newValue) {
                store.set(data, forKey: key)
            }
        }
    }

    var projectedValue: Binding<Value> {
        Binding(
            get: { wrappedValue },
            set: { wrappedValue = $0 }
        )
    }
}
