//
//  TestingScreen.swift
//  iosDz14
//
//  Created by Артур on 09.06.2026.
//

import SwiftUI

struct TestingScreen: View {
    @EnvironmentObject var store: TodoStore
    @State private var showAddAlert = false
    @State private var newTodoTitle = ""
    @State private var showSaveSuccessBanner = false
    
    var body: some View {
        ZStack {
            // Dark modern background gradient
            LinearGradient(
                gradient: Gradient(colors: [Color(hex: "1a1c29"), Color(hex: "0e1017")]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Connection Status Banner
                connectionStatusBanner
                
                if store.isLoading {
                    Spacer()
                    ProgressView("Fetching data...")
                        .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                        .foregroundColor(.white)
                        .scaleEffect(1.2)
                    Spacer()
                } else if store.items.isEmpty {
                    emptyStateView
                } else {
                    todoListView
                }
                
                // Action Buttons at the Bottom
                bottomActionBar
            }
        }
        .navigationTitle("Data Structure Test")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showAddAlert = true }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
            }
        }
        // Save to file on exit (disappear) as required
        .onDisappear {
            store.saveToCache()
        }
        .sheet(isPresented: $showAddAlert) {
            addTodoSheet
        }
    }
    
    // MARK: - Components
    
    private var connectionStatusBanner: some View {
        HStack {
            Image(systemName: store.isOfflineModeSimulated ? "wifi.slash" : "wifi")
                .foregroundColor(store.isOfflineModeSimulated ? .orange : .green)
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(store.isOfflineModeSimulated ? "Offline Mode (Simulated)" : "Online Mode")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                
                Text(store.isOfflineModeSimulated ? "Working with cached local file." : "Connected to jsonplaceholder.typicode.com")
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            Spacer()
            
            if store.isOfflineModeSimulated {
                Text("OFFLINE")
                    .font(.system(size: 10, weight: .black))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color.orange.opacity(0.2))
                    .cornerRadius(4)
                    .foregroundColor(.orange)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
        .padding(.horizontal)
        .padding(.top, 10)
    }
    
    @ViewBuilder
    private var emptyStateView: some View {
        Spacer()
        VStack(spacing: 20) {
            Image(systemName: "square.text.square")
                .font(.system(size: 64))
                .foregroundColor(.gray.opacity(0.5))
            
            Text("No Items Loaded")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(store.errorMessage ?? "Pull down or click Refresh below to get items.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            
            Button(action: {
                Task {
                    await store.fetchTodos()
                }
            }) {
                Text("Refresh / Fetch Now")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
        Spacer()
    }
    
    private var todoListView: some View {
        List {
            ForEach(store.items) { item in
                HStack(spacing: 12) {
                    Button(action: {
                        withAnimation(.spring()) {
                            store.toggleTodo(id: item.id)
                        }
                    }) {
                        Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                            .font(.title3)
                            .foregroundColor(item.completed ? .green : .gray)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(item.title)
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(item.completed ? .gray : .white)
                            .strikethrough(item.completed, color: .gray)
                        
                        Text("ID: \(item.id) • User: \(item.userId)")
                            .font(.system(size: 11))
                            .foregroundColor(.gray)
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
                .listRowBackground(Color.white.opacity(0.03))
            }
            .onDelete(perform: deleteItems)
        }
        .listStyle(PlainListStyle())
        .background(Color.clear)
        .refreshable {
            await store.fetchTodos()
        }
    }
    
    private var bottomActionBar: some View {
        VStack(spacing: 10) {
            if showSaveSuccessBanner {
                Text("✓ Data successfully saved to todos_cache.json")
                    .font(.footnote)
                    .foregroundColor(.green)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
            
            HStack(spacing: 15) {
                Button(action: {
                    Task {
                        await store.fetchTodos()
                    }
                }) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text("Reload API")
                    }
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white.opacity(0.1))
                    .cornerRadius(12)
                }
                
                Button(action: {
                    withAnimation {
                        store.saveToCache()
                        showSaveSuccessBanner = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        withAnimation {
                            showSaveSuccessBanner = false
                        }
                    }
                }) {
                    HStack {
                        Image(systemName: "doc.badge.plus")
                        Text("Save to File")
                    }
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 15)
        }
        .padding(.top, 10)
        .background(Color(hex: "0e1017"))
    }
    
    private var addTodoSheet: some View {
        ZStack {
            Color(hex: "1a1c29").ignoresSafeArea()
            
            VStack(spacing: 20) {
                Text("Add Testing Item")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 20)
                
                TextField("Todo Title", text: $newTodoTitle)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(10)
                    .foregroundColor(.white)
                    .accentColor(.blue)
                    .padding(.horizontal)
                
                HStack(spacing: 15) {
                    Button("Cancel") {
                        newTodoTitle = ""
                        showAddAlert = false
                    }
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(10)
                    
                    Button("Add") {
                        if !newTodoTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                            withAnimation {
                                store.addTodo(title: newTodoTitle)
                            }
                            newTodoTitle = ""
                            showAddAlert = false
                        }
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                    .disabled(newTodoTitle.isEmpty)
                }
                .padding(.horizontal)
                .padding(.bottom, 20)
                
                Spacer()
            }
        }
        .presentationDetents([.fraction(0.35)])
    }
    
    private func deleteItems(at offsets: IndexSet) {
        withAnimation {
            store.deleteTodo(at: offsets)
        }
    }
}

// MARK: - Hex Color Helper
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 1)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    NavigationView {
        TestingScreen()
            .environmentObject(TodoStore())
    }
}
