import SwiftUI
struct PracticeTopic: Identifiable {
    let id = UUID()
    let title: String
    let minutes: Int
}
struct ContentView: View {
    @State private var newTopic = "";
    @State private var minutes:String = "";
    @State private var topics = [
        PracticeTopic(title:"Navigation Practice",minutes:20),
        PracticeTopic(title: "Text and modifiers", minutes: 10),
        PracticeTopic(title: "Stacks and spacing", minutes: 15),
        PracticeTopic(title: "State and buttons", minutes: 20)
    ]
    var body: some View {
            if #available(iOS 16.0, *) {
                NavigationStack {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nikhil's practice")
                .font(.title.bold())
                .padding(.horizontal)
            HStack{
            TextField("Enter your new practice topic",text:$newTopic)
            TextField("Enter your minutes to complete the practice topic",text:$minutes)
            }
            Button("Add reusable views") {
                topics.append(PracticeTopic(title:newTopic,minutes:Int(minutes) ?? 0))
            }
            .padding(.horizontal)
            List {
                ForEach(topics) { topic in
                NavigationLink {
                    TopicDetailScreen(topic:topic)
                } label : {
                    HStack {
                        Text(topic.title)
                        Spacer()
                        Text("\(topic.minutes) min")
                            .foregroundStyle(.secondary)
                    }
                }
              }
            }
            Text("No of topics : \(topics.count)")
        }
        .padding(.top)
        }}
    }
}

struct TopicDetailScreen:View{
   let topic:PracticeTopic
   var body:some View {
    Text(topic.title).padding()
    Text(String(topic.minutes)).padding()
   }
}