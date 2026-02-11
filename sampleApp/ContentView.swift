

import SwiftUI

// MARK: - Main Content View
struct ContentView: View {
    // State to track which tab is selected (0 for Gallery, 1 for Stats)
    @State private var selectedTab = 0
    
    // Dictionary to track how many times each card stayed on screen for > 2 seconds
    @State private var appearanceCounts: [String: Int] = [:]
    
    let items = ["Mountain", "Ocean", "Forest", "Desert", "Sky", "Tundra", "Valley"]

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 1. Custom Tab Bar (AppBar style)
                HStack {
                    TabButton(title: "Gallery", isSelected: selectedTab == 0) { selectedTab = 0 }
                    TabButton(title: "Statistics", isSelected: selectedTab == 1) { selectedTab = 1 }
                }
                .padding(.top)
                .background(Color(.systemBackground))
                
                Divider()

                // 2. Body Content
                if selectedTab == 0 {
                    // GALLERY TAB
                    VStack(alignment: .leading) {
                        Text("Valid Impressions")
                            .font(.headline)
                            .padding([.leading, .top])
                        Text("Hold a card for 2 seconds to count it.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.leading)

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 15) {
                                ForEach(items, id: \.self) { item in
                                    // Using the specialized TimedCardView
                                    TimedCardView(title: item) {
                                        // This closure only runs if the timer completes
                                        appearanceCounts[item, default: 0] += 1
                                    }
                                }
                            }
                            .padding()
                        }
                        Spacer()
                    }
                } else {
                    // STATISTICS TAB
                    List(items, id: \.self) { item in
                        HStack {
                            Text(item)
                                .font(.body)
                            Spacer()
                            Text("\(appearanceCounts[item, default: 0]) views")
                                .fontWeight(.bold)
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Impression Tracker")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Timed Card Component
struct TimedCardView: View {
    let title: String
    let onValidAppearance: () -> Void
    
    // Holds the background task so we can cancel it if the user scrolls away
    @State private var attendanceTask: Task<Void, Never>? = nil

    var body: some View {
        // Reusing the visual CardView
        CardView(title: title)
            .onAppear {
                // Start a timer when the card enters the screen
                attendanceTask = Task {
                    // Wait for 2 seconds (2 billion nanoseconds)
                    try? await Task.sleep(nanoseconds: 2 * 1_000_000_000)
                    
                    // Check if the user is still looking at the card
                    if !Task.isCancelled {
                        onValidAppearance()
                        // Haptic feedback to let you know it counted (Optional)
//                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    }
                }
            }
            .onDisappear {
                // If the card leaves the screen before 2 seconds, kill the timer
                attendanceTask?.cancel()
            }
    }
}

// MARK: - Visual Components (UI Bricks)
struct CardView: View {
    let title: String
    var body: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(Color.blue.gradient)
            .frame(width: 160, height: 220)
            .overlay(
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            )
            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

struct TabButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Text(title)
                    .fontWeight(isSelected ? .bold : .regular)
                    .foregroundColor(isSelected ? .blue : .gray)
                
                Rectangle()
                    .fill(isSelected ? Color.blue : Color.clear)
                    .frame(height: 2)
            }
        }
        .frame(maxWidth: .infinity)
    }
}


