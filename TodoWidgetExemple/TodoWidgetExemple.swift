//
//  TodoWidgetExemple.swift
//  TodoWidgetExemple
//
//  Created by Madalin Zaharia on 01.11.2025.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(
            date: Date(),
            todos: [
                .placeholder(0),
                .placeholder(1)
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        Task {
            do {
                let todos = try await TodoService.shared.getAllTodos()
                let fiveTodos = Array(todos.prefix(5))
                let entry = SimpleEntry(date: .now, todos: fiveTodos)

                completion(entry)
            } catch {
                completion(SimpleEntry(date: .now, todos: [.placeholder(0)]))
            }
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        Task {
            do {
                let allTodos = try await TodoService.shared.getAllTodos()
                let fiveTodos = Array(allTodos.prefix(5))

                let entry = SimpleEntry(date: .now, todos: fiveTodos)
                let timeline = Timeline(entries: [entry], policy: .after(.now.advanced(by: 60 * 60 * 30))) // every 30 minutes

                completion(timeline)
            } catch {
                let entries = [SimpleEntry(date: .now, todos: [.placeholder(0)])]
                let timeline = Timeline(entries: entries, policy: .after(.now.advanced(by: 60 * 60 * 30)))

                completion(timeline)
            }
        }
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let todos: [Todo]
}

struct TodoWidgetExempleEntryView: View {
    @Environment(\.widgetFamily) var widgetFamily

    var entry: Provider.Entry

    var body: some View {
        switch widgetFamily {
        case .systemMedium:
            TodoWidgetMediumSize(entry: entry)

        case .systemLarge:
            TodoWidgetLargeSize(entry: entry)

        default:
            Text("Not implemented!")
        }
    }
}

struct TodoWidgetMediumSize: View {

    var entry: SimpleEntry

    var body: some View {
        GroupBox {
            HStack {
                Image(systemName: "person")
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.secondary)

                Divider()

                if let todo = entry.todos.first {
                    VStack(alignment: .leading) {
                        Text(todo.title)
                            .font(.headline)

                        Text(todo.completed ? "Completed" : "Open")
                            .font(.subheadline)
                    }
                }

                Spacer()
            }
            .padding()
        } label: {
            Label("My Todos", systemImage: "list.dash")
        }
        .widgetURL(URL(string: "myapp//todo/\(entry.todos.first?.id ?? 0)")) // deeplink
    }
}

struct TodoWidgetLargeSize: View {

    var entry: SimpleEntry

    var body: some View {
        VStack {
            HStack(spacing: 16) {
                Text("My Todos")
                Text(Date.now, format: .dateTime)
                Spacer()
            }
            .padding(8)
            .background(.blue)
            .foregroundColor(.white)
            .clipped()
            .shadow(radius: 5)

            ForEach(entry.todos) { todo in
                Link(destination: URL(string: "myapp://todo/\(todo.id)")!) {
                    HStack {
                        Circle()
                            .stroke(lineWidth: 2)
                            .frame(width: 30, height: 30)
                            .overlay {
                                if todo.completed {
                                    Image(systemName: "checkmark")
                                }
                            }

                        Text(todo.title)

                        Spacer()
                    }
                    .padding(.horizontal)
                }

                Divider()
            }

            Spacer()
        }
    }
}

struct TodoWidgetExemple: Widget {
    let kind: String = "TodoWidgetExemple"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                TodoWidgetExempleEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                TodoWidgetExempleEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .supportedFamilies([.systemMedium, .systemLarge])
        .configurationDisplayName("My Todos")
        .description("View your latest todo(s)")
    }
}

struct TodoWidgetExemple_Previews: PreviewProvider {
    static var previews: some View {
        TodoWidgetExempleEntryView(entry: SimpleEntry(date: .now, todos: []))
    }
}
