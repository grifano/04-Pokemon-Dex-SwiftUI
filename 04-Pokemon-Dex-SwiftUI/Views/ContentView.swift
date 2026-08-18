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
    
    @FetchRequest<Pokemon>(sortDescriptors: []) private var all
    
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
        if all.isEmpty {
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
                                if pokemon.sprite == nil {
                                    AsyncImage(url: pokemon.spriteUrl) { image in
                                        image
                                            .resizable()
                                            .scaledToFit()
                                    } placeholder: {
                                        ProgressView()
                                    }
                                    .frame(width: 100, height: 100)
                                } else {
                                    pokemon.spriteImage
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 100, height: 100)
                                }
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
                            .swipeActions(edge: .leading) {
                                Button(pokemon.favorite ? "Remove from favorite" : "Add to favorite", systemImage: "star") {
                                    pokemon.favorite.toggle()
                                    do {
                                        try viewContext.save()
                                    } catch {
                                        print(error)
                                    }
                                }
                                .tint(pokemon.favorite ? .gray : .yellow)
                            }
                        }
                    } footer: {
                        if all.count < 151 {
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
                    PokemonDetailsView()
                        .environmentObject(pokemon)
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
                    pokemonDB.shinyUrl = fetchedPokemon.shinyUrl
                    pokemonDB.spriteUrl = fetchedPokemon.spriteUrl
                    
                    try viewContext.save()
                } catch {
                    print(error)
                }
            }
            
            storeSprires()
        }
    }
    
    private func storeSprires() {
        Task {
            do {
                for pokemon in all {
                    pokemon.sprite = try await URLSession.shared.data(from: pokemon.spriteUrl!).0
                    pokemon.shiny = try await URLSession.shared.data(from: pokemon.shinyUrl!).0
                    
                    try viewContext.save()
                    print("Stored sprites: \(pokemon.id): \(pokemon.name!.capitalized)")
                }
            } catch {
                print(error)
            }
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
