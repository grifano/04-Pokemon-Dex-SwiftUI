//
//  ContentView.swift
//  04-Pokemon-Dex-SwiftUI
//
//  Created by sorlenko on 04/08/2026.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest<Pokemon>(
            sortDescriptors: [NSSortDescriptor(keyPath: \Pokemon.id, ascending: true)],
            animation: .default
        ) private var pokedex
    
    @State private var searchText = ""
    @State private var isFavorite = false
    
    let fetcher = FetchService()
    
    private var dynamicPredicate: NSPredicate {
        var predicates: [NSPredicate] = []
        
        // Search predicates
        if !searchText.isEmpty {
            predicates.append(NSPredicate(format: "name contains[c] %@", searchText))
        }
        // Filter predicates
        if isFavorite {
            predicates.append(NSPredicate(format: "favorite == %d", true))
        }
        
        // Combine predicates
        return NSCompoundPredicate(andPredicateWithSubpredicates: predicates)
    }
    
    var body: some View {
        if pokedex.isEmpty {
            ContentUnavailableView {
                Label("No pokemon!", image: .nopokemon)
            } description: {
                Text("There aren't any Pokemon yet.\nFetch some Pokemon to get started!")
            } actions: {
                Button("Get pokemons") {
                    getPokemon(from: 1)
                }
                .buttonStyle(.borderedProminent)
                .font(.system(size: 24))
            }

        } else {
            NavigationStack {
                List {
                    Section {
                        ForEach(pokedex) { pokemon in
                            NavigationLink(value: pokemon) {
                                AsyncImage(url: pokemon.sprite) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 100, height: 100)
                                
                                VStack(alignment: .leading) {
                                    HStack {
                                        Text(pokemon.name!)
                                            .font(.system(size: 22, weight: .bold))
                                        if pokemon.favorite {
                                            Image(systemName: "star.fill")
                                                .tint(.black)
                                        }
                                    }
                                    HStack {
                                        ForEach(pokemon.types!, id: \.self) { type in
                                            PillTagView(for: type)
                                        }
                                    }
                                }
                            }
                        }
                    } footer: {
                        ContentUnavailableView {
                            Label("Missing Pokemon!", image: .nopokemon)
                        } description: {
                            Text("The fetch was interrupted!\nFetch the rest of the Pokemon.")
                        } actions: {
                            Button("Get pokemons") {
                                getPokemon(from: pokedex.count + 1)
                            }
                            .buttonStyle(.borderedProminent)
                            .font(.system(size: 24))
                        }
                    }
                }
                .navigationTitle("Pokemon")
                .searchable(text: $searchText, prompt: "Find a pokemon")
                .onChange(of: searchText) {
                    pokedex.nsPredicate = dynamicPredicate
                }
                .onChange(of: isFavorite) {
                    pokedex.nsPredicate = dynamicPredicate
                }
                .navigationDestination(for: Pokemon.self, destination: { pokemon in
                    Text(pokemon.name ?? "no name")
                })
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button {
                            isFavorite.toggle()
                        } label: {
                            Label("Show favorite", systemImage: isFavorite ? "star.fill"  : "star")
                        }
                    }
                }
            }
        }
    }
    
    private func getPokemon(from id: Int) {
        Task {
            for id in id..<152 {
                do {
                    let fetchedPokemon = try await fetcher.fetchPokemon(id)
                    let pokemonDB = Pokemon(context: viewContext)
                    pokemonDB.id = fetchedPokemon.id
                    pokemonDB.name = fetchedPokemon.name
                    pokemonDB.types = fetchedPokemon.types
                    pokemonDB.hp = fetchedPokemon.hp
                    pokemonDB.attack = fetchedPokemon.attack
                    pokemonDB.defense = fetchedPokemon.defense
                    pokemonDB.specialAttack = fetchedPokemon.specialAttack
                    pokemonDB.specialDefense = fetchedPokemon.specialDefense
                    pokemonDB.speed = fetchedPokemon.speed
                    pokemonDB.shiny = fetchedPokemon.shiny
                    pokemonDB.sprite = fetchedPokemon.sprite
                    
                    if pokemonDB.id % 2 == 0 {
                        pokemonDB.favorite = true
                    }
                    
                    try viewContext.save()
                } catch {
                    print(error)
                }
            }
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
