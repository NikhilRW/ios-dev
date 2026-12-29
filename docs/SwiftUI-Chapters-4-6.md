# SwiftUI: Chapters 4–6
## Nikhil's next three steps

**A beginner workbook: reusable views, lists and forms, and navigation**

You have already built a profile card with Text, modifiers, stacks, frame and Spacer. You have used @State and buttons, a purple avatar, a favorite star, Swift/Beginner badges, a practice counter and Reset. This workbook grows that same small app one idea at a time.

### Your route through the workbook

- **Chapter 4 · pages 2–5:** extract views, pass read-only inputs with let, and connect a child button to parent-owned state with @Binding.
- **Chapter 5 · pages 6–10:** give list items stable identities, show an array, and edit local values with a Form.
- **Chapter 6 · pages 11–15:** push a detail screen, present a sheet, and understand how those two journeys differ.
- **Practice answers · pages 16–18:** check your work after attempting each chapter.
- **Reference · page 19:** glossary, troubleshooting and a final checklist.

### Before you begin

Use an **iOS SwiftUI app in Xcode**, with an iOS 16 or newer deployment target. NavigationStack requires iOS 16. If your current project targets iOS 15.1, these navigation examples require raising that target in your own SwiftUI practice project. This workbook does not change your repository's project settings.

You can keep the existing app entry point: its WindowGroup should show ContentView(). No preview macro is required, so these examples do not depend on a particular preview feature.

### How to copy examples safely

Each block labeled **Standalone example** is a separate replacement for your ContentView.swift file. Replace that file's contents, keeping the app entry point elsewhere. Do not paste all standalone examples together: they intentionally repeat names such as ContentView and PracticeTopic.

Short teaching snippets and solution patches are not extra standalone apps. Read their labels before copying. A PDF may wrap a long code line with a visual `> ` prefix; that prefix is not Swift. The companion Markdown keeps the original copyable code.

**Pace:** read, predict, type, run, then change one thing. Aim for one chapter per practice session, not memorizing everything in one sitting.

<!-- pagebreak -->

## 4 · Reusable views with let

**Goal:** turn repeated interface pieces into small views without making state harder to follow.

A reusable view is a named piece of UI. Start by extracting something you can describe in a short phrase: a skill badge, a profile header, or a favorite button. You do not need to extract every Text.

### A badge receives an input

**Teaching snippet — this type appears again in the standalone example on page 4.**

```swift
struct SkillBadge: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.caption.bold())
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.purple.opacity(0.12))
            .clipShape(Capsule())
    }
}
```

The declaration `let title: String` says: "The caller supplies some text. This view reads it." It is not a new piece of editable app state. The parent can create two different instances: `SkillBadge(title: "Swift")` and `SkillBadge(title: "Beginner")`.

A let input cannot be reassigned inside this view. That does not freeze the screen forever: SwiftUI can recreate the child with a new title when its parent changes.

### Extracting the header

ProfileHeader will receive `let name: String`. Move the avatar and name into its body, and replace the original header code with `ProfileHeader(name: "Nikhil")`. The parent still decides whose name appears.

**A safe extraction routine**

- Identify the smallest useful group of existing views.
- Move that group into a new struct conforming to View.
- Replace hard-coded differences with let inputs.
- Put the new view where the original group used to be.
- Run again before extracting the next piece.

**Checkpoint:** if you want a second badge reading "Daily", do you copy its styling or create another SkillBadge? Create another instance. Shared styling stays in one definition.

<!-- pagebreak -->

## 4 · State belongs somewhere

Your favorite star changes when tapped. That changing value needs an owner. In this chapter, **ContentView owns the Boolean with @State**. A child favorite button only receives permission to read and write that same value.

### The connection is a Binding

**Teaching snippet — read with the complete example on the next page.**

```swift
// In the parent:
@State private var isFavorite = false

// Inside the parent's body:
FavoriteButton(isFavorite: $isFavorite)

// A separate child view:
struct FavoriteButton: View {
    @Binding var isFavorite: Bool

    var body: some View {
        Button {
            isFavorite.toggle()
        } label: {
            Label(
                isFavorite ? "Favorited" : "Favorite",
                systemImage: isFavorite ? "star.fill" : "star"
            )
        }
    }
}
```

These fragments show three locations, not one block to paste at file level.

### What does the dollar sign mean?

- `isFavorite` reads the current Bool, such as false.
- `$isFavorite` accesses a Binding to that state: a connection that can read and write the value.
- `@Binding var isFavorite: Bool` declares the child's connection. It does not create a separate saved Bool.

Think of @State as the parent's notebook. A Binding permits editing one entry. A plain Bool is a photocopy: suitable for display, not a write-back connection.

When the button toggles its binding, the parent's state changes. SwiftUI then refreshes views that depend on that state. You do not call a manual redraw function.

**Common mistake:** a second `@State` inside FavoriteButton creates another owner. Use let for display-only inputs, @State for ownership, and @Binding to edit someone else's state.

**Predict:** if Reset in the parent sets isFavorite to false, will the child's star update? Yes: both views refer to the same underlying state.

<!-- pagebreak -->

## 4 · The reusable profile card

**Standalone example A — replace ContentView.swift.** All four types belong together here. Do not also paste the earlier teaching definitions.

```swift
import SwiftUI
struct ContentView: View {
    @State private var isFavorite = false
    @State private var practiceCount = 0
    var body: some View {
        VStack(spacing: 16) {
            ProfileHeader(name: "Nikhil")
            HStack {
                SkillBadge(title: "Swift")
                SkillBadge(title: "Beginner")
            }
            FavoriteButton(isFavorite: $isFavorite)
            Text("Practice sessions: \(practiceCount)")
            Button("Practice +1") { practiceCount += 1 }
            Button("Reset") {
                practiceCount = 0
                isFavorite = false
            }
        }
        .padding()
    }
}
struct ProfileHeader: View {
    let name: String
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "person.fill")
                .font(.largeTitle).foregroundStyle(.white)
                .frame(width: 80, height: 80)
                .background(Color.purple).clipShape(Circle())
            Text(name).font(.title.bold())
        }
    }
}
struct SkillBadge: View {
    let title: String
    var body: some View {
        Text(title)
            .font(.caption.bold()).padding(8)
            .background(Color.purple.opacity(0.12)).clipShape(Capsule())
    }
}
struct FavoriteButton: View {
    @Binding var isFavorite: Bool
    var body: some View {
        Button { isFavorite.toggle() } label: {
            Label("Favorite", systemImage: isFavorite ? "star.fill" : "star")
        }
        .tint(.purple)
    }
}
```

<!-- pagebreak -->

## 4 · Read it, test it, change it

### Trace one tap

1. ContentView starts with isFavorite equal to false.

2. It passes `$isFavorite` to FavoriteButton.

3. Tapping Favorite runs the child's action and toggles the binding.

4. The parent's Bool becomes true. The label now uses star.fill.

5. Reset changes the parent's two state values. The counter becomes zero and the star becomes unfilled.

ProfileHeader and SkillBadge do not edit their inputs, so they need no Binding.

### Try this on the simulator

- Tap Practice +1 three times. Expect 3.
- Tap Favorite once. Expect a filled star.
- Tap Reset. Expect 0 and an outlined star.
- Change the header input to another name. Expect only the displayed name to change.
- Increase Dynamic Type in the simulator's accessibility settings. Notice whether your layout still has enough room.

### Exercises — answers on page 16

**4.1 · Another badge.** Add a "Daily" badge next to Swift and Beginner. Reuse the existing type.

**4.2 · A more informative favorite.** Change the favorite button's text so it reads "Favorited" when true and "Favorite" when false. Keep the star behavior.

**4.3 · Show the parent's knowledge.** Under FavoriteButton, display "Saved to favorites" or "Not saved yet" using the parent's state. Do not add another @State.

**4.4 · Explain before coding.** Why does ProfileHeader use let while FavoriteButton uses @Binding? Write one sentence for each.

### Troubleshooting

If Xcode says it cannot convert Bool to Binding<Bool>, inspect the call site: did you pass `isFavorite` instead of `$isFavorite`?

If Xcode reports an invalid redeclaration, look for duplicate ContentView, SkillBadge or FavoriteButton definitions. Keep one copy of each type for the example you are running.

If only one star changes when you expected two controls to stay in sync, check whether you accidentally created a second @State. One shared value should have one owner.

**Ready to move on?** You can point to the owner of each changing value, explain the dollar sign, and reuse a view without copying its body.

<!-- pagebreak -->

## 5 · From a stack to a list

**Goal:** display a collection of practice topics, then build a small form that edits local state.

A VStack is convenient for a few hand-written views. A List gives rows scrolling and standard list behavior. ForEach describes a row for each item in a collection.

### First, give each item a stable identity

**Teaching snippet — the same model appears in standalone examples B and D.**

```swift
struct PracticeTopic: Identifiable {
    let id = UUID()
    let title: String
    let minutes: Int
}
```

This simple struct is a model: it describes data, not layout. Identifiable means each topic supplies an id. UUID() creates a unique identifier when that topic instance is created, and stored `let id` keeps it unchanged during that instance's life.

Do not write `var id: UUID { UUID() }`. That computes a new identity on every access. SwiftUI could mistake the same row for a new row, losing track of row continuity.

Also avoid rebuilding an entire collection inside body just to draw it. In our example, the parent keeps its array in @State. Identity remains stable while those stored items remain in that state. This is not persistence: starting a new app run can create new items and new IDs.

### Describe rows rather than manually appending views

```swift
List {
    ForEach(topics) { topic in
        Text(topic.title)
    }
}
```

This is a teaching snippet assuming a topics array already exists. `topic in` names the current item for the row closure. ForEach creates views from identifiable data; it is not an ordinary Swift for loop used to append views to an array.

SwiftUI uses a **ViewBuilder** in places such as a stack's content. It lets you describe multiple child views and conditional content. You do not need to learn its implementation today; use ForEach for a collection of views and normal Swift loops for ordinary data-processing tasks.

**Checkpoint:** can two rows have the same title? Yes. Their stored IDs still distinguish them. A display title is not a reliable identity if titles can repeat or change.

<!-- pagebreak -->

## 5 · Your practice topic list

**Standalone example B — replace ContentView.swift.** This example does not include the profile card. It teaches the list separately.

```swift
import SwiftUI

struct PracticeTopic: Identifiable {
    let id = UUID()
    let title: String
    let minutes: Int
}

struct ContentView: View {
    @State private var topics = [
        PracticeTopic(title: "Text and modifiers", minutes: 10),
        PracticeTopic(title: "Stacks and spacing", minutes: 15),
        PracticeTopic(title: "State and buttons", minutes: 20)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Nikhil's practice")
                .font(.title.bold())
                .padding(.horizontal)
            Button("Add reusable views") {
                topics.append(
                    PracticeTopic(title: "Reusable views", minutes: 15)
                )
            }
            .padding(.horizontal)
            List {
                ForEach(topics) { topic in
                    HStack {
                        Text(topic.title)
                        Spacer()
                        Text("\(topic.minutes) min")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.top)
    }
}
```

### What to notice

The @State array owns the current collection. The Add button appends a new PracticeTopic; SwiftUI updates the list. Each tap creates a separate item with its own ID, even if its title matches a previous row.

The row uses familiar tools: HStack puts the title and duration side by side, and Spacer pushes the duration to the trailing side. You are reusing chapters 1–3, not replacing them.

**Run check:** start with three rows. Tap Add once and expect four. Tap again and expect five. The duplicates are intentional here; preventing duplicates is a separate product decision.

<!-- pagebreak -->

## 5 · Forms are editors for state

A Form groups input controls using platform-standard spacing and appearance. It does not save your data automatically. In this chapter, changes live only in @State.

### Three controls, the same idea

**Teaching snippets — these are gathered into example C on the next page.**

```swift
@State private var name = "Nikhil"
@State private var remindersEnabled = false
@State private var dailyMinutes = 15
```

These declarations belong inside ContentView, outside body. Each one owns a different kind of value: String, Bool and Int.

```swift
TextField("Your name", text: $name)
Toggle("Practice reminders", isOn: $remindersEnabled)
Stepper("Daily goal: \(dailyMinutes) min",
        value: $dailyMinutes, in: 5...60, step: 5)
```

These controls belong inside the Form's content. TextField needs a Binding<String>, Toggle needs a Binding<Bool>, and this Stepper needs a Binding<Int>. The dollar sign provides those writable connections.

### Read a control out loud

`TextField("Your name", text: $name)` means "Show an editable text field, using name as both the source of text and the destination of edits."

The Stepper's title uses the **plain value** dailyMinutes to display a sentence. Its value parameter uses **$dailyMinutes** so the plus and minus buttons can edit it. The range limits values to 5 through 60; the step changes the value by five.

The Toggle in this lesson stores a preference only. It does not request notification permission or schedule actual reminders. UI labels and real system behavior are separate responsibilities.

### Form versus List

- Choose a List when the main task is browsing repeated rows.
- Choose a Form when the main task is entering or editing settings.
- Both can contain sections and other views. Start with the simplest container that matches the task.

**Predict:** after you type a different name, does a Text view reading name need a separate binding? No. Text only displays the value; the input control needs the writable connection.

<!-- pagebreak -->

## 5 · A small practice settings form

**Standalone example C — replace ContentView.swift.** No model type is needed here.

```swift
import SwiftUI

struct ContentView: View {
    @State private var name = "Nikhil"
    @State private var remindersEnabled = false
    @State private var dailyMinutes = 15

    var body: some View {
        Form {
            Section("Profile") {
                TextField("Your name", text: $name)
                Text(name.isEmpty ? "Hello, learner!" : "Hello, \(name)!")
            }

            Section("Practice plan") {
                Toggle("Practice reminders", isOn: $remindersEnabled)
                Stepper(
                    "Daily goal: \(dailyMinutes) min",
                    value: $dailyMinutes,
                    in: 5...60,
                    step: 5
                )
                Text("This toggle stores a preference only.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Summary") {
                Text("Goal: \(dailyMinutes) minutes per day")
                Text(
                    remindersEnabled
                        ? "Reminder preference: on"
                        : "Reminder preference: off"
                )
                Button("Reset settings") {
                    name = "Nikhil"
                    remindersEnabled = false
                    dailyMinutes = 15
                }
            }
        }
    }
}
```

### Test the connections

Change the name and watch the greeting. Turn the toggle on and watch the summary. Increase the goal and check that both the Stepper label and summary update. Reset should restore all three initial values.

These are ordinary local values, not an account profile or saved settings database. A new app run starts with the initial values again. Persistence and networking are deliberately outside these chapters.

<!-- pagebreak -->

## 5 · Practice and common surprises

### Read the data flow

For the list, the parent owns an array. ForEach reads each item and constructs a row. Appending an item changes the array, and SwiftUI reflects the new collection.

For the form, the parent owns three simple values. Each editing control receives a binding. Summary Text views read ordinary values. One owner can feed several readers and editors.

### Exercises — answers on page 17

**5.1 · Count the topics.** In example B, add a Text just above List that shows "Topics: 3" initially and updates when the Add button is tapped. Do not maintain a separate count variable.

**5.2 · Start with navigation practice.** Add a fourth topic to the initial array: "Navigation", 20 minutes. Give it an ID through the existing initializer; do not type an ID manually.

**5.3 · Smaller daily steps.** In example C, let the Stepper increase by one minute instead of five. Keep its range from 5 to 60 and initial value at 15.

**5.4 · A gentle reminder.** Under the Toggle, show "Plan a time to practice today." only when remindersEnabled is true. This is a conditional Text, not a real notification.

**5.5 · Explain identity.** What is wrong with a computed id that calls UUID() every time? Why is the stored let version different?

### Common surprises

- **TextField does not update the greeting:** make sure the greeting reads name, not the literal string "Nikhil".
- **Cannot convert String to Binding<String>:** use `$name` for the TextField's text argument.
- **Cannot assign to property:** a let property is read-only. In these examples, edit the parent's @State rather than changing a model's let fields.
- **Identifiable error:** ensure PracticeTopic declares `: Identifiable` and includes its stored id.
- **Rows look duplicated:** the sample Add button allows repeated titles. Each new item is distinct because its ID is different.
- **Edits disappear after relaunch:** expected. @State manages current UI state, not durable storage.

**Checkpoint:** explain why Text("Goal: ...") uses dailyMinutes but Stepper's value parameter uses $dailyMinutes. If you can explain the read/write difference, you understand the key connection.

<!-- pagebreak -->

## 6 · Moving to another screen

**Goal:** tap a practice topic to open a detail screen, then learn a different pattern for presenting a temporary sheet.

### A navigation stack is a journey

NavigationStack provides a container for a root screen and the screens pushed above it. NavigationLink is the tappable doorway to a destination. In our example:

**Topic list → selected topic detail → Back to list**

```swift
NavigationStack {
    List {
        NavigationLink {
            Text("A detail screen")
                .navigationTitle("Detail")
        } label: {
            Text("Open detail")
        }
    }
    .navigationTitle("Practice")
}
```

**Teaching snippet — replace it with the full example on page 12 when coding.**

The destination closure describes the next screen. The label closure describes the row the user taps. SwiftUI provides the back button for a normal push; do not build a separate Back button for this basic case.

### Passing a selected topic

The detail view will declare `let topic: PracticeTopic`. The parent creates it with `TopicDetailView(topic: topic)`. This is the same let-input pattern as ProfileHeader: the detail displays information and does not edit the original item.

Because PracticeTopic is a struct, this passes a value for display, not a writable connection to an element of the parent's array. If you later need editing, that deserves a deliberate data-flow design; it is not needed here.

### Where should navigationTitle go?

Put it on the screen's content inside NavigationStack. In our example, the List gets "Practice" and the detail VStack gets the selected topic's title. You usually need one NavigationStack around the flow, not another stack inside every pushed detail.

**Compatibility:** NavigationStack is available on iOS 16+. Older iOS 15.1 projects need a different navigation approach, such as NavigationView, or a higher deployment target. This workbook teaches NavigationStack and does not modify your project.

<!-- pagebreak -->

## 6 · Push a topic detail screen

**Standalone example D — replace ContentView.swift.** This includes its own PracticeTopic definition; remove the earlier example before pasting.

```swift
import SwiftUI

struct PracticeTopic: Identifiable {
    let id = UUID()
    let title: String
    let minutes: Int
}

struct ContentView: View {
    @State private var topics = [
        PracticeTopic(title: "Reusable views", minutes: 15),
        PracticeTopic(title: "Lists and forms", minutes: 20),
        PracticeTopic(title: "Navigation", minutes: 20)
    ]
    var body: some View {
        NavigationStack {
            List {
                ForEach(topics) { topic in
                    NavigationLink {
                        TopicDetailView(topic: topic)
                    } label: {
                        HStack {
                            Text(topic.title)
                            Spacer()
                            Text("\(topic.minutes) min")
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Practice")
        }
    }
}
struct TopicDetailView: View {
    let topic: PracticeTopic
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.fill")
                .font(.largeTitle).foregroundStyle(.purple)
            Text(topic.title).font(.title2.bold())
            Text("Practice for \(topic.minutes) minutes.")
            Text("Try one small change, then run your app.")
                .foregroundStyle(.secondary)
        }
        .padding().navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
```

**Run check:** tap Lists and forms. Expect its title and 20 minutes. Tap Back, then Reusable views. Expect 15 minutes. The selected row determines the detail input.

<!-- pagebreak -->

## 6 · A sheet is a different kind of visit

A **push** continues a navigation journey. A **sheet** presents a separate task over the current screen: for example, a short practice tip or a small editor. Closing the sheet returns to the screen underneath; it is not the same as pushing another item onto the navigation stack.

### Presentation is state-driven

**Teaching snippets — the complete separate app is on page 14.**

```swift
@State private var showingTip = false
```

The parent owns the presentation state. A toolbar button sets it to true. The sheet modifier watches a binding to that state:

```swift
.sheet(isPresented: $showingTip) {
    PracticeTipView()
}
```

When showingTip becomes true, SwiftUI presents the sheet. When it is dismissed, SwiftUI updates the presentation binding. You do not manually create or remove a window.

### Close from inside the presented view

```swift
@Environment(\.dismiss) private var dismiss

// Inside the presented view's body:
Button("Done") {
    dismiss()
}
```

Environment is SwiftUI's way to provide context-dependent values and actions to a view. Here, dismiss is an action supplied for the presented screen. Read it **inside PracticeTipView**, where it refers to that presentation, rather than reading it in the presenting parent.

You do not need a dismiss action in the basic pushed detail example because the navigation back button already handles going back. Dismiss can also have navigation uses, but that is not needed for these first lessons.

### What does toolbar do?

The toolbar modifier adds controls to a screen's navigation bar when used inside a navigation container. We will add a trailing Tip button. The sheet gets its own NavigationStack so it can have a title and Done toolbar button; it is a separate presented flow, not a nested pushed detail.

**Optional learning step:** master example D's push and Back first. Then try the standalone sheet example. Combining them is a later exercise, not a prerequisite.

<!-- pagebreak -->

## 6 · Present a practice tip

**Standalone example E — replace ContentView.swift.** A separate, small sheet demo.

```swift
import SwiftUI

struct ContentView: View {
    @State private var showingTip = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Text("Welcome, Nikhil").font(.title2.bold())
                Text("Open a short tip before your next session.")
            }
            .padding()
            .navigationTitle("Practice")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Tip") {
                        showingTip = true
                    }
                }
            }
            .sheet(isPresented: $showingTip) {
                PracticeTipView()
            }
        }
    }
}

struct PracticeTipView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: "lightbulb.fill")
                    .font(.largeTitle).foregroundStyle(.purple)
                Text("Change one thing at a time.").font(.headline)
                Text("Predict the result, run the app, then compare.")
            }
            .padding()
            .navigationTitle("Practice tip")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
```

**Run check:** tap Tip, then Done. Open the sheet again. You can normally also swipe down to dismiss an iPhone sheet. On other device sizes, presentation appearance may differ.

<!-- pagebreak -->

## 6 · Choose the right journey

### Push versus sheet

- **Push:** the topic detail belongs deeper in the topic-browsing hierarchy. Use NavigationLink within NavigationStack. The user goes Back.
- **Sheet:** a tip is a separate, temporary visit over the current screen. Set presentation state and use .sheet. The user closes or dismisses it.
- **Not interchangeable:** the current lesson's sheet does not become another item in the list screen's navigation history.

A sheet may contain its own navigation flow; a pushed screen may present a sheet. Those patterns can coexist, but learning them separately makes the data flow easier to see.

### Exercises — answers on page 18

**6.1 · Personalize the detail.** In example D, add a sentence to TopicDetailView that reads "Today's focus: " followed by the selected topic's title. Use the let input; do not hard-code "Navigation".

**6.2 · Rename a toolbar button.** In example E, change Tip to Practice tip. Verify it still opens the same sheet. Does changing a label change what its action does?

**6.3 · Combine the examples.** Start with example D. Add showingTip state to ContentView. Add a Tip toolbar button and .sheet modifier after the List's navigationTitle. Copy PracticeTipView from example E exactly once. Keep TopicDetailView. Do not paste a second ContentView.

**6.4 · Describe the trip.** In your combined app, open a topic, go Back, then open the tip and close it. Explain which transition was a push and which was a sheet.

### Troubleshooting

If tapping a NavigationLink does not navigate, verify it is inside NavigationStack. If the title does not appear, check that navigationTitle is attached to the screen content within the stack.

If the Tip button is missing, confirm toolbar is attached to content inside a NavigationStack. If Done does nothing, verify the dismiss environment action is declared in the presented PracticeTipView.

If NavigationStack is unavailable, check the SwiftUI project's deployment target. Do not replace an unrelated React Native project's application source with these SwiftUI examples.

**Chapter checkpoint:** you can identify the parent-owned presentation state, the selected detail's read-only input, and the two different ways a user returns to the previous screen.

<!-- pagebreak -->

## Answers · Chapter 4

Try the exercises first. These are **patch snippets**, not additional full programs. Apply each to example A; do not paste duplicate type definitions.

### 4.1 · Reuse the badge

Inside the existing badge HStack, add one more instance:

```swift
SkillBadge(title: "Daily")
```

There is still only one SkillBadge definition. Changing its styling changes all three instances. Inputs vary the content; the type supplies the shared layout.

### 4.2 · Reflect the favorite state in text

Replace the existing Label inside FavoriteButton with:

```swift
Label(
    isFavorite ? "Favorited" : "Favorite",
    systemImage: isFavorite ? "star.fill" : "star"
)
```

The `condition ? valueIfTrue : valueIfFalse` expression chooses one value. Both title and symbol now read the same Boolean. The button's action remains unchanged.

### 4.3 · Read state from the parent

Immediately after FavoriteButton in ContentView's VStack, add:

```swift
Text(isFavorite ? "Saved to favorites" : "Not saved yet")
    .foregroundStyle(.secondary)
```

No dollar sign is needed for Text. It reads, but does not edit, the Bool. The child edits through the Binding and this parent label reacts to the same state.

### 4.4 · Why different property wrappers?

ProfileHeader uses let because it receives a name to display and has no responsibility for changing it. FavoriteButton uses @Binding because it must edit the favorite value owned by ContentView.

**Verification task:** tap Favorite, then Reset. Both the child's title and the parent's status must return to their false-state text. If they disagree, look for two separate state properties or a hard-coded string.

**One more thought:** a view can have both let inputs and bindings. For example, a button might receive a read-only title and a binding to a Boolean. The choice depends on what each individual property needs to do.

<!-- pagebreak -->

## Answers · Chapter 5

These are **patch snippets** for examples B and C, not a new standalone file.

### 5.1 · Derive the topic count

Inside example B's VStack, immediately before List:

```swift
Text("Topics: \(topics.count)")
    .padding(.horizontal)
```

The array already knows its count. A separate counter would create another value that could accidentally fall out of sync when items are added or removed.

### 5.2 · Add an initial topic

Replace example B's initial array with this version:

```swift
@State private var topics = [
    PracticeTopic(title: "Text and modifiers", minutes: 10),
    PracticeTopic(title: "Stacks and spacing", minutes: 15),
    PracticeTopic(title: "State and buttons", minutes: 20),
    PracticeTopic(title: "Navigation", minutes: 20)
]
```

The model's stored property initializes each id. Titles are user-facing content; IDs identify items. Notice the comma after the third element.

### 5.3 · Change the step

In example C's existing Stepper, replace `step: 5` with `step: 1`. Keep `in: 5...60`. The starting value remains 15 because that is the @State property's initial value.

### 5.4 · Show a conditional message

Inside the Practice plan Section, after the Toggle:

```swift
if remindersEnabled {
    Text("Plan a time to practice today.")
        .font(.caption)
}
```

SwiftUI's view-building content supports this conditional. The message appears only when the value is true. No manual loop or separate visibility state is necessary.

### 5.5 · Explain stable identity

A computed `var id: UUID { UUID() }` generates a fresh value whenever read, so an existing topic appears to change identity. Stored `let id = UUID()` runs when the topic is created and keeps the same ID for that instance. Creating a new topic intentionally creates a new identity.

<!-- pagebreak -->

## Answers · Chapter 6

These are **patch snippets** for examples D and E. Keep only one definition of each type in the file.

### 6.1 · Read the selected input

Add this Text to TopicDetailView's existing VStack:

```swift
Text("Today's focus: \(topic.title)")
```

Selecting a different row passes a different topic into the same detail-view type. There is no need for a separate detail struct for every subject.

### 6.2 · Rename the button

Change `Button("Tip")` to `Button("Practice tip")`. Keep the action `showingTip = true`. A label describes a control; its action determines what happens when tapped.

### 6.3 · Combine push and sheet

In example D's ContentView, below its topics state declaration:

```swift
@State private var showingTip = false
```

After the existing List's `.navigationTitle("Practice")`, add:

```swift
.toolbar {
    ToolbarItem(placement: .navigationBarTrailing) {
        Button("Tip") {
            showingTip = true
        }
    }
}
.sheet(isPresented: $showingTip) {
    PracticeTipView()
}
```

Then copy the complete PracticeTipView type from page 14 below TopicDetailView. Do not copy example E's ContentView. The resulting file has four types: PracticeTopic, ContentView, TopicDetailView and PracticeTipView.

### 6.4 · Explain and verify the journey

The topic row pushes TopicDetailView onto the existing navigation stack. Back removes that detail screen from the stack. Tip presents PracticeTipView as a sheet over the root screen; Done dismisses that presentation.

**Combined run check:** open each topic and confirm its own title; return to the list; open Tip; close it with Done; reopen and swipe it down. Topic browsing and the temporary tip should remain separate behaviors.

<!-- pagebreak -->

## Keep beside your keyboard

### Small glossary

- **View:** a type describing a piece of interface. Its body describes other views.
- **Modifier:** a method such as padding or navigationTitle that returns a modified view.
- **let input:** a read-only value supplied by the caller, such as a profile name.
- **@State:** storage owned by a view for changing local UI state.
- **Binding / @Binding:** a readable, writable connection to a value owned elsewhere.
- **$value:** for the @State properties in this workbook, the binding passed to an editor.
- **Model:** a data type describing something, such as a PracticeTopic.
- **Identifiable:** a protocol requiring an id so items can be distinguished.
- **UUID:** a type used here to generate unique item identities.
- **List / ForEach:** a row container / a way to create views from a collection.
- **Form / Section:** an input-oriented container / a titled grouping of content.
- **NavigationStack / NavigationLink:** a navigation container / a control opening a destination.
- **Push / sheet:** a deeper screen in a stack / a separate presented task.
- **Environment dismiss:** a context-provided action used here to close a sheet.

### Final self-check

Can you extract one useful view, pass a name with let, and explain why an editing child receives a Binding? Can you add a row with stable identity and connect three form controls to state? Can you show a detail screen and close a sheet without confusing the two navigation patterns?

If not, repeat the matching example. Networking, persistence and advanced architecture can wait.

### Files and reproducible PDF

This Markdown is the editable source. The companion generator uses Python 3.10+ and ReportLab. From the repository root, install the dependency and regenerate:

```text
python -m pip install reportlab==4.4.10
python docs/generate_swiftui_pdf.py
```

The generator measures every block and code line, adds page numbers, and fails if a page overflows. It uses built-in PDF fonts and needs no downloaded assets. Change the Markdown, then regenerate the PDF; do not edit the binary PDF manually.

**Scope note:** examples have not been compiled in Xcode on Windows. Run them in a SwiftUI practice target on a Mac. This workbook changes no app source or deployment settings.
