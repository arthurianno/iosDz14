//
//  TodoStore.swift
//  iosDz14
//
//  Created by Артур on 09.06.2026.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class TodoStore: ObservableObject {
    @Published var items: [TodoItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var cacheStatus: String = "No cache file"
    @Published var cacheSizeFormatted: String = "0 B"
    
    // Persistence keys
    private let offlineModeKey = "SimulatedOfflineMode"
    private let lastFetchDateKey = "LastFetchDate"
    private let cacheFileName = "todos_cache.json"
    
    // User Settings
    @Published var isOfflineModeSimulated: Bool {
        didSet {
            UserDefaults.standard.set(isOfflineModeSimulated, forKey: offlineModeKey)
        }
    }
    
    @Published var lastFetchDate: Date? {
        didSet {
            UserDefaults.standard.set(lastFetchDate, forKey: lastFetchDateKey)
        }
    }
    
    init() {
        // Load initial states from UserDefaults
        self.isOfflineModeSimulated = UserDefaults.standard.bool(forKey: offlineModeKey)
        self.lastFetchDate = UserDefaults.standard.object(forKey: lastFetchDateKey) as? Date
        
        // Initial cache status check
        updateCacheMetadata()
        
        // Pre-load from cache if available so there is immediate content
        loadInitialData()
    }
    
    private var cacheURL: URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent(cacheFileName)
    }
    
    // MARK: - Cache Operations
    
    func saveToCache() {
        do {
            let data = try JSONEncoder().encode(items)
            try data.write(to: cacheURL, options: .atomic)
            updateCacheMetadata()
            print("Successfully saved \(items.count) items to cache.")
        } catch {
            print("Failed to save to cache: \(error.localizedDescription)")
            errorMessage = "Failed to save data: \(error.localizedDescription)"
        }
    }
    
    func loadFromCache() -> [TodoItem] {
        guard FileManager.default.fileExists(atPath: cacheURL.path) else {
            return []
        }
        do {
            let data = try Data(contentsOf: cacheURL)
            let decoded = try JSONDecoder().decode([TodoItem].self, from: data)
            return decoded
        } catch {
            print("Failed to load cache: \(error.localizedDescription)")
            return []
        }
    }
    
    private func loadInitialData() {
        let cached = loadFromCache()
        if !cached.isEmpty {
            self.items = cached
            self.cacheStatus = "Loaded from Local Cache (Offline)"
        }
    }
    
    func clearCache() {
        if FileManager.default.fileExists(atPath: cacheURL.path) {
            try? FileManager.default.removeItem(at: cacheURL)
        }
        self.items = []
        self.lastFetchDate = nil
        updateCacheMetadata()
    }
    
    func updateCacheMetadata() {
        if FileManager.default.fileExists(atPath: cacheURL.path) {
            do {
                let attributes = try FileManager.default.attributesOfItem(atPath: cacheURL.path)
                if let size = attributes[.size] as? Int64 {
                    let formatter = ByteCountFormatter()
                    formatter.allowedUnits = [.useBytes, .useKB, .useMB]
                    formatter.countStyle = .file
                    self.cacheSizeFormatted = formatter.string(fromByteCount: size)
                    self.cacheStatus = "Cache File Present (\(items.count) items)"
                }
            } catch {
                self.cacheSizeFormatted = "Error"
                self.cacheStatus = "Error reading cache"
            }
        } else {
            self.cacheSizeFormatted = "0 B"
            self.cacheStatus = "No local cache file"
        }
    }
    
    // MARK: - Networking
    
    func fetchTodos() async {
        self.isLoading = true
        self.errorMessage = nil
        
        // Simulating Offline Mode Check
        if isOfflineModeSimulated {
            // Load from cache directly
            let cachedItems = loadFromCache()
            if cachedItems.isEmpty {
                self.errorMessage = "Simulated Offline Mode: No cached data found."
                self.items = []
            } else {
                self.items = cachedItems
                self.cacheStatus = "Loaded from Local Cache (Offline Mode)"
            }
            self.isLoading = false
            return
        }
        
        // Online Mode Fetch
        guard let url = URL(string: "https://jsonplaceholder.typicode.com/todos?_limit=20") else {
            self.errorMessage = "Invalid API URL."
            self.isLoading = false
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                throw URLError(.badServerResponse)
            }
            
            let decodedItems = try JSONDecoder().decode([TodoItem].self, from: data)
            self.items = decodedItems
            self.lastFetchDate = Date()
            
            // Automatically update the cache with fresh data
            saveToCache()
            self.cacheStatus = "Loaded from Network (Cache Updated)"
            
        } catch {
            print("Fetch failed: \(error.localizedDescription)")
            
            // Fallback to cache on network failure
            let cachedItems = loadFromCache()
            if !cachedItems.isEmpty {
                self.items = cachedItems
                self.cacheStatus = "Network Error. Loaded cached items."
                self.errorMessage = "Network request failed. Loaded offline copy."
            } else {
                self.errorMessage = "Failed to load data: \(error.localizedDescription)"
            }
        }
        
        self.isLoading = false
    }
    
    // MARK: - Data Testing Mutations
    
    func addTodo(title: String) {
        let newId = (items.map { $0.id }.max() ?? 0) + 1
        let newItem = TodoItem(id: newId, title: title, completed: false, userId: 1)
        items.insert(newItem, at: 0)
    }
    
    func deleteTodo(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
    }
    
    func toggleTodo(id: Int) {
        if let index = items.firstIndex(where: { $0.id == id }) {
            items[index].completed.toggle()
        }
    }
}
