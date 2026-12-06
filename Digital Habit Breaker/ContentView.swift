//
//  ContentView.swift
//  Digital Habit Breaker
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Image(systemName: "sun.max.fill")
                    Text("Bugün")
                }
            
            InsightsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("İçgörüler")
                }
            
            PauseView()
                .tabItem {
                    Image(systemName: "pause.circle.fill")
                    Text("Duraklama")
                }
            
            AlternativesView()
                .tabItem {
                    Image(systemName: "leaf.fill")
                    Text("Alternatifler")
                }
            
            ProgressView()
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("İlerleme")
                }
        }
        .accentColor(AppColors.primary)
    }
}

#Preview {
    ContentView()
}
