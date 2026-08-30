//
//  _4_Pokemon_Dex_SwiftUIApp.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 04/08/2026.
//

import SwiftUI
import SwiftData

//- [ ] Challenge 1: Show Shiny Sprites on the list in contentView. So user can switch between shiny and sprite.
//- [ ] Challenge 2: Add filtering by type
//- [ ] Challenge 3: Show all the sprites, or at least few more sprites after user click sprite at PokemonDetailsView
//- [ ] Challenge 4: Add showing pokemon moves from API as a disclosure. Also can add types

@main
struct _4_Pokemon_Dex_SwiftUIApp: App {
    var sharedModelContainer: ModelContainer = {
            let schema = Schema([
                Pokemon.self,
            ])
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            
            do {
                return try ModelContainer(for: schema, configurations: [modelConfiguration])
            } catch {
                fatalError("Could not create ModelContainer: \(error)")
            }
        }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(sharedModelContainer)
        }
    }
}
