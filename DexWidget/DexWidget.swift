////
////  DexWidget.swift
////  DexWidget
////
////  Created by sorlenko on 18/08/2026.
////
//
//import WidgetKit
//import SwiftUI
//import CoreData
//
//struct Provider: TimelineProvider {
//    var randomPokemon: Pokemon {
//        var results: [Pokemon] = []
//        do {
//            results = try PersistenceController.shared.container.viewContext.fetch(Pokemon.fetchRequest())
//        } catch {
//            print("Couldn't fetch \(error)")
//        }
//        
//        if let randomPokemon = results.randomElement() {
//            return randomPokemon
//        }
//        return PersistenceController.previewPokemon
//    }
//    
//    func placeholder(in context: Context) -> SimpleEntry {
//        SimpleEntry.placeholder
//    }
//    
//    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
//        let entry = SimpleEntry.placeholder
//        completion(entry)
//    }
//    
//    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
//        var entries: [SimpleEntry] = []
//        
//        // Generate a timeline consisting of five entries an hour apart, starting from the current date.
//        let currentDate = Date()
//        for hourOffset in 0 ..< 10 {
//            let entryDate = Calendar.current.date(byAdding: .second, value: hourOffset * 5, to: currentDate)!
//            
//            let randomEntry = randomPokemon
//            let entry = SimpleEntry(
//                date: entryDate,
//                name: randomEntry.name!,
//                types: randomEntry.types!,
//                sprite: randomEntry.spriteImage
//            )
//            
//            entries.append(entry)
//        }
//        
//        let timeline = Timeline(entries: entries, policy: .atEnd)
//        completion(timeline)
//    }
//    
//    //    func relevances() async -> WidgetRelevances<Void> {
//    //        // Generate a list containing the contexts this widget is relevant in.
//    //    }
//}
//
//struct SimpleEntry: TimelineEntry {
//    let date: Date
//    let name: String
//    let types: [String]
//    let sprite: Image
//    
//    static var placeholder: SimpleEntry {
//        SimpleEntry(date: .now,
//                    name: "bulbasaur",
//                    types: ["grass", "poison"],
//                    sprite: Image(.bulbasaur))
//    }
//    
//    static var placeholder2: SimpleEntry {
//        SimpleEntry(date: .now,
//                    name: "mew",
//                    types: ["psychic"],
//                    sprite: Image(.mew))
//    }
//}
//
//struct DexWidgetEntryView : View {
//    @Environment(\.widgetFamily) var widgetSizes
//    var entry: Provider.Entry
//    
//    var pokemonImage: some View {
//        entry.sprite
//            .interpolation(.none)
//            .resizable()
//            .scaledToFit()
//            .shadow(color: .black.opacity(0.2), radius: 20)
//    }
//    
//    var pokemonTypes: some View {
//        HStack {
//            ForEach(entry.types, id: \.self) {type in
//                PillTagView(for: type)
//            }
//        }
//        .padding(8)
//        .background(.white)
//        .clipShape(.capsule)
//    }
//    
//    var body: some View {
//        
//        switch widgetSizes {
//        case .systemLarge:
//            ZStack {
//                pokemonImage
//                
//                VStack(alignment: .leading) {
//                    Text(entry.name.capitalized)
//                        .font(.largeTitle)
//                        .lineLimit(1)
//                        .minimumScaleFactor(0.75)
//                    
//                    Spacer()
//                    
//                    HStack {
//                        Spacer()
//                        pokemonTypes
//                    }
//                }
//            }
//        case .systemMedium:
//            HStack {
//                pokemonImage
//                Spacer()
//                VStack(alignment: .leading) {
//                    Text(entry.name.capitalized)
//                        .font(.largeTitle)
//                        .lineLimit(1)
//                        .minimumScaleFactor(0.75)
//                    
//                    pokemonTypes
//                }
//                .layoutPriority(1)
//                Spacer()
//            }
//        default:
//            pokemonImage
//        }
//    }
//}
//
//struct DexWidget: Widget {
//    let kind: String = "DexWidget"
//    
//    var body: some WidgetConfiguration {
//        StaticConfiguration(kind: kind, provider: Provider()) { entry in
//            if #available(iOS 17.0, *) {
//                DexWidgetEntryView(entry: entry)
//                    .containerBackground(Color(entry.types[0].capitalized), for: .widget)
//            } else {
//                DexWidgetEntryView(entry: entry)
//                    .padding()
//                    .background()
//            }
//        }
//        .configurationDisplayName("My Widget")
//        .description("This is an example widget.")
//    }
//}
//
//#Preview(as: .systemLarge) {
//    DexWidget()
//} timeline: {
//    SimpleEntry.placeholder
//    SimpleEntry.placeholder2
//}
//
//#Preview(as: .systemMedium) {
//    DexWidget()
//} timeline: {
//    SimpleEntry.placeholder
//    SimpleEntry.placeholder2
//}
//
//#Preview(as: .systemSmall) {
//    DexWidget()
//} timeline: {
//    SimpleEntry.placeholder
//    SimpleEntry.placeholder2
//}
