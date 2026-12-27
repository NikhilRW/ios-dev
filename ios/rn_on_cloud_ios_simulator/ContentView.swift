import SwiftUI

struct ContentView: View {
    var name = "NW"
    @State var isFavourite = false
    @State var practiceSession = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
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

                Button {
                    isFavourite.toggle()
                } label: {
                    Image(systemName: isFavourite ? "star.fill" : "star")
                        .foregroundStyle(isFavourite ? .yellow : .gray)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isFavourite ? "Remove from Favourite" : "Make it Favourite"
                )
            }

            Text("I am learning SwiftUI to build great mobile apps.")
                .foregroundStyle(.secondary)

            Text(isFavourite ? "You have marked this as favourite." : "You have not marked this as favourite.").foregroundStyle(.secondary)
            HStack {
                Text("Swift")
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue.opacity(0.45))
                    )

                Spacer()

                Text("Beginner")
                    .foregroundStyle(.white)
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue.opacity(0.45))
                    )
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.blue.opacity(0.2))
        )
        .padding()

        Text("Practice sessions \(practiceSession)")
            .font(.title2)
            .padding(.horizontal)

        HStack{
            Button("Practice"){
             practiceSession += 1;
        }
        Button("Reset"){
                practiceSession = 0
        }

        }
    }
}

#Preview {
    ContentView()
}
