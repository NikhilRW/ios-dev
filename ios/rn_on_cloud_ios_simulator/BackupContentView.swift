import SwiftUI

struct ContentView: View {
    var name = "NW"
    @State var isFavourite = false
    @State var practiceSession = 0
    @State var todos = [
        Todo(title:"Swift 2",minutes:40),
        Todo(title:"Kairos 3",minutes:60)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Header(isFavourite: $isFavourite, name: "Nikhil")

            Text("I am learning SwiftUI to build great mobile apps.")
                .foregroundStyle(.secondary)

            Text(
                isFavourite
                    ? "You have marked this as favourite."
                    : "You have not marked this as favourite."
            )
            .foregroundStyle(.secondary)

            HStack {
                Badge(name: "Swift")

                Spacer()

                Badge(name: "Begineer")

                Spacer()

                Badge(name: "Daily")
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.blue.opacity(0.2))
        )
        .padding()

        PracticeSessionCounter(practiceSession:$practiceSession)
        TodoList(todos:$todos)
}

struct Badge: View {
    let name: String

    var body: some View {
        Text(name)
            .foregroundStyle(.white)
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.blue.opacity(0.45))
            )
    }
}

struct PracticeSessionCounter:View{
    @Binding var practiceSession:Int
    var body:some View{
        Text("Practice sessions \(practiceSession)")
            .font(.title2)
            .padding(.horizontal)
            .background()

        HStack {
            Button("Practice") {
                practiceSession += 1
            }

            Button("Reset") {
                practiceSession = 0
            }
        }
    }
    }
}

struct Header: View {
    @Binding var isFavourite: Bool
    let name: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(.purple)
                    .frame(width: 60, height: 60)

                Text(name)
                    .font(.title)
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Nikhil")
                    .font(.headline)

                Text("Aspiring iOS Developer")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            FavouriteButton(isFavourite: $isFavourite)
        }
    }
}

struct FavouriteButton: View {
    @Binding var isFavourite: Bool

    var body: some View {
        Button {
            isFavourite.toggle()
        } label: {
            Label(
                isFavourite ? "Favourited" : "Favourite",
                systemImage: isFavourite ? "star.fill" : "star"
            )
            .foregroundStyle(isFavourite ? .yellow : .gray)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            isFavourite ? "Remove from Favourite" : "Make it Favourite"
        )

        Text(isFavourite ? "Marked Favourite" : "Not marked favourite")
    }
}

#Preview {
    ContentView()
}

struct Todo: Identifiable {
    let id = UUID()
    let title: String
    let minutes: Int
}

struct TodoList:View{
   @Binding var todos:[Todo]
   var body: some View {
    List{
        ForEach(todos) { 
            todo in 
        HStack
        {
            Text("Title " + todo.title)
            Text("Minutes " + String(todo.minutes))
        }
        }
    } 
   }  
}