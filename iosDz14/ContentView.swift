//
//  ContentView.swift
//  iosDz14
//
//  Created by Артур on 09.06.2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: TodoStore
    
    var body: some View {
        NavigationView {
            ZStack {
                // Modern Dark Background
                LinearGradient(
                    gradient: Gradient(colors: [Color(hex: "0e1017"), Color(hex: "1a1c29")]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        
                        // Header
                        VStack(spacing: 8) {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.blue)
                                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                            
                            Text("iOS App Security & Cache")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("Homework 14: Offline Caching & Files")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)
                        
                        // Main Navigation Button
                        NavigationLink(destination: TestingScreen()) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Data Testing Screen")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text("Add, delete, toggle & verify local cache")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.7))
                                }
                                Spacer()
                                Image(systemName: "chevron.right.circle.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                            }
                            .padding()
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color(hex: "3a86ff")]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(15)
                            .shadow(color: Color.blue.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal)
                        
                        // Cache Status Section
                        VStack(alignment: .leading, spacing: 15) {
                            Text("CACHE CONFIGURATION")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.blue)
                                .padding(.horizontal)
                            
                            VStack(spacing: 1) {
                                metadataRow(title: "Cache Method", value: "Local JSON File")
                                metadataRow(title: "Status", value: store.cacheStatus)
                                metadataRow(title: "File Size", value: store.cacheSizeFormatted)
                                metadataRow(title: "Cached Items Count", value: "\(store.items.count)")
                                metadataRow(title: "Last Fetch", value: lastFetchDateString)
                            }
                            .background(Color.white.opacity(0.03))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        
                        // Offline Mode Simulator Section
                        VStack(alignment: .leading, spacing: 15) {
                            Text("OFFLINE SIMULATION")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.blue)
                                .padding(.horizontal)
                            
                            VStack(spacing: 15) {
                                Toggle(isOn: $store.isOfflineModeSimulated) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Simulate Offline Mode")
                                            .font(.body)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                        Text("Force app to read from local file cache")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                                .tint(.orange)
                                
                                if store.isOfflineModeSimulated {
                                    HStack {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .foregroundColor(.orange)
                                        Text("Requests to network will automatically fail and load local files instead.")
                                            .font(.caption)
                                            .foregroundColor(.orange)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.white.opacity(0.03))
                            .cornerRadius(12)
                            .padding(.horizontal)
                        }
                        
                        // Reset Actions
                        VStack(spacing: 15) {
                            Button(action: {
                                store.clearCache()
                            }) {
                                HStack {
                                    Image(systemName: "trash")
                                    Text("Delete Cache File")
                                }
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                                )
                            }
                            .padding(.horizontal)
                        }
                        .padding(.top, 10)
                        
                        Spacer()
                    }
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                store.updateCacheMetadata()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
    
    // MARK: - Helpers
    
    private func metadataRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.trailing)
        }
        .padding()
        .background(Color.white.opacity(0.01))
    }
    
    private var lastFetchDateString: String {
        guard let date = store.lastFetchDate else { return "Never" }
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter.string(from: date)
    }
}

#Preview {
    ContentView()
        .environmentObject(TodoStore())
}
