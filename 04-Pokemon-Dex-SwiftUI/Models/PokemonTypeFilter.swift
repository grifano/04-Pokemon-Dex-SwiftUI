//
//  PokemonTypeFilter.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 02/09/2026.
//

enum PokemonTypeFilter: String, CaseIterable, Identifiable {
    case all
    case normal
    case fire
    case water
    case electric
    case grass
    case ice
    case fighting
    case poison
    case ground
    case flying
    case psychic
    case bug
    case rock
    case ghost
    case dragon
    case dark
    case steel
    case fairy
    
    var id: PokemonTypeFilter {
        self
    }
}
