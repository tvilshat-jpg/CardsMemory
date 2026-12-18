import SwiftUI

@main
struct CardsMemoryApp: App {
    var body: some Scene {
        WindowGroup { HomeView() }
    }
}

// MARK: - Design system
private enum MemoryStyle {
    static let background = Color(red: 0.035, green: 0.027, blue: 0.047)
    static let surface = Color(red: 0.085, green: 0.067, blue: 0.105)
    static let surfaceRaised = Color(red: 0.12, green: 0.095, blue: 0.15)
    static let lavender = Color(red: 0.82, green: 0.73, blue: 0.98)
    static let lilac = Color(red: 0.70, green: 0.53, blue: 0.96)
    static let violet = Color(red: 0.57, green: 0.34, blue: 0.91)
    static let muted = Color(red: 0.66, green: 0.62, blue: 0.72)
    static let white = Color(red: 0.97, green: 0.95, blue: 0.99)
    static let gradient = LinearGradient(colors: [lavender, lilac, violet], startPoint: .topLeading, endPoint: .bottomTrailing)
}

private struct ScreenBackground: View {
    var body: some View {
        ZStack {
            MemoryStyle.background.ignoresSafeArea()
            RadialGradient(colors: [MemoryStyle.violet.opacity(0.17), .clear], center: .topTrailing, startRadius: 10, endRadius: 360)
                .ignoresSafeArea()
        }
    }
}

private struct BrandMark: View {
    var compact = false
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: compact ? 12 : 17, style: .continuous)
                .fill(MemoryStyle.gradient)
                .frame(width: compact ? 40 : 54, height: compact ? 40 : 54)
            Image(systemName: "rectangle.stack.fill")
                .font(.system(size: compact ? 18 : 24, weight: .medium))
                .foregroundStyle(.white)
        }
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.black.opacity(0.88))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(MemoryStyle.gradient, in: RoundedRectangle(cornerRadius: 19, style: .continuous))
            .shadow(color: MemoryStyle.violet.opacity(configuration.isPressed ? 0.12 : 0.28), radius: configuration.isPressed ? 8 : 20, y: 8)
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

private struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundStyle(MemoryStyle.lavender)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(MemoryStyle.surfaceRaised.opacity(configuration.isPressed ? 0.7 : 1), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(MemoryStyle.lavender.opacity(0.16), lineWidth: 1))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.spring(response: 0.28, dampingFraction: 0.75), value: configuration.isPressed)
    }
}

// MARK: - Data model and original parsing logic
struct Card: Identifiable {
    let id: String
    let front: String
    let back: String
    let note: String
}

func parse(_ text: String) -> [Card] {
    var seen = Set<String>()
    return text.components(separatedBy: .newlines).compactMap { raw in
        let line = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !line.isEmpty else { return nil }
        let parts = line.split(separator: "/", maxSplits: 2, omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        guard parts.count >= 2, !parts[0].isEmpty, !parts[1].isEmpty,
              seen.insert(line).inserted else { return nil }
        return Card(id: line, front: parts[0], back: parts[1], note: parts.count > 2 ? parts[2] : "")
    }
}

func ids(_ text: String) -> Set<String> {
    Set(text.components(separatedBy: .newlines)
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty })
}

// MARK: - Home
struct HomeView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("selected") private var selected = ""
    @State private var studying = false
    @State private var showingEmptyAlert = false

    private var chosen: [Card] {
        let selectedIDs = ids(selected)
        return parse(base).filter { selectedIDs.contains($0.id) }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                ScreenBackground()
                VStack(spacing: 0) {
                    HStack(spacing: 12) {
                        BrandMark(compact: true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("CardsMemory")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(MemoryStyle.white)
                            Text("ТВОЯ ПАМЯТЬ. ТВОЙ ТЕМП.")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(1.7)
                                .foregroundStyle(MemoryStyle.muted)
                        }
                        Spacer()
                    }
                    .padding(.top, 12)

                    Spacer(minLength: 30)

                    ZStack {
                        RoundedRectangle(cornerRadius: 34, style: .continuous)
                            .fill(MemoryStyle.violet.opacity(0.10))
                            .frame(width: 260, height: 310)
                            .blur(radius: 28)
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(MemoryStyle.violet.opacity(0.82))
                            .frame(width: 178, height: 238)
                            .rotationEffect(.degrees(13))
                            .offset(x: 32, y: -14)
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(MemoryStyle.lavender)
                            .frame(width: 178, height: 238)
                            .rotationEffect(.degrees(-8))
                            .offset(x: -20, y: -2)
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .fill(Color(red: 0.95, green: 0.92, blue: 0.97))
                            .frame(width: 178, height: 238)
                            .rotationEffect(.degrees(-17))
                            .overlay {
                                Image(systemName: "sparkle")
                                    .font(.system(size: 42, weight: .light))
                                    .foregroundStyle(MemoryStyle.violet.opacity(0.8))
                                    .rotationEffect(.degrees(-17))
                            }
                            .offset(x: -48, y: 28)
                    }
                    .frame(height: 320)
                    .accessibilityHidden(true)

                    VStack(spacing: 10) {
                        Text("Запоминай легко.")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .tracking(-0.8)
                            .foregroundStyle(MemoryStyle.white)
                        Text("Несколько карточек каждый день —\nи знания остаются с тобой.")
                            .font(.system(size: 15, weight: .regular, design: .rounded))
                            .lineSpacing(5)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(MemoryStyle.muted)
                    }
                    .padding(.top, 12)

                    Spacer(minLength: 34)

                    VStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "rectangle.stack")
                                .foregroundStyle(MemoryStyle.lavender)
                            Text("Выбрано карточек: \(chosen.count)")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundStyle(MemoryStyle.muted)
                        }
                        Button {
                            if chosen.isEmpty { showingEmptyAlert = true }
                            else { studying = true }
                        } label: {
                            HStack(spacing: 10) {
                                Text("Начать обучение")
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 14, weight: .bold))
                            }
                        }
                        .buttonStyle(PrimaryButtonStyle())

                        NavigationLink {
                            BaseView()
                        } label: {
                            HStack(spacing: 9) {
                                Image(systemName: "square.grid.2x2")
                                Text("Моя база карточек")
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 15)
                            .foregroundStyle(MemoryStyle.white)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                        }
                    }
                    .padding(.bottom, 12)
                }
                .padding(.horizontal, 25)
            }
            .toolbar(.hidden, for: .navigationBar)
            .alert("Пока нет выбранных карточек", isPresented: $showingEmptyAlert) {
                Button("Понятно", role: .cancel) { }
            } message: {
                Text("Откройте базу и отметьте карточки, которые хотите изучить.")
            }
            .fullScreenCover(isPresented: $studying) {
                StudyView(queue: chosen.shuffled())
            }
        }
        .tint(MemoryStyle.lavender)
    }
}

// MARK: - Card library
struct BaseView: View {
    @AppStorage("base") private var base = ""
    @AppStorage("selected") private var selected = ""
    @State private var editing = false
    @State private var draft = ""

    var body: some View {
        let cards = parse(base)
        let selectedIDs = ids(selected)
        let nonEmptyLines = base.components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

        ZStack {
            ScreenBackground()
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    HStack {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("Твоя библиотека")
                                .font(.system(size: 27, weight: .bold, design: .rounded))
                                .foregroundStyle(MemoryStyle.white)
                            Text("Управляй словами и выбирай, что повторить")
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(MemoryStyle.muted)
                        }
                        Spacer(minLength: 0)
                        BrandMark(compact: true)
                    }
                    .padding(.top, 12)

                    HStack(spacing: 10) {
                        libraryStat(value: "\(cards.count)", title: "Всего")
                        libraryStat(value: "\(selectedIDs.intersection(Set(cards.map(\.id))).count)", title: "Выбрано")
                    }

                    Button {
                        draft = base
                        editing = true
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "square.and.pencil")
                            Text(base.isEmpty ? "Добавить карточки" : "Редактировать базу")
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(MemoryStyle.white)
                        .padding(17)
                        .background(MemoryStyle.surfaceRaised, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(MemoryStyle.lavender.opacity(0.2), lineWidth: 1))
                    }
                    .buttonStyle(.plain)

                    if !cards.isEmpty {
                        HStack {
                            Text("КАРТОЧКИ")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .tracking(1.5)
                                .foregroundStyle(MemoryStyle.muted)
                            Spacer()
                            Button(cards.allSatisfy { selectedIDs.contains($0.id) } ? "Снять все" : "Выбрать все") {
                                let allSelected = cards.allSatisfy { selectedIDs.contains($0.id) }
                                selected = allSelected ? "" : cards.map(\.id).joined(separator: "\n")
                            }
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(MemoryStyle.lavender)
                        }
                        VStack(spacing: 9) {
                            ForEach(cards) { card in
                                let isSelected = selectedIDs.contains(card.id)
                                Button {
                                    var updated = selectedIDs
                                    if updated.contains(card.id) { updated.remove(card.id) }
                                    else { updated.insert(card.id) }
                                    selected = cards.filter { updated.contains($0.id) }.map(\.id).joined(separator: "\n")
                                } label: {
                                    HStack(spacing: 13) {
                                        ZStack {
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .fill(isSelected ? MemoryStyle.lilac : MemoryStyle.surfaceRaised)
                                                .frame(width: 34, height: 34)
                                            Image(systemName: isSelected ? "checkmark" : "plus")
                                                .font(.system(size: 13, weight: .bold))
                                                .foregroundStyle(isSelected ? Color.black : MemoryStyle.muted)
                                        }
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(card.front)
                                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                                .foregroundStyle(MemoryStyle.white)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            Text(card.back)
                                                .font(.system(size: 13, design: .rounded))
                                                .foregroundStyle(MemoryStyle.muted)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        Image(systemName: "chevron.right")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(MemoryStyle.muted.opacity(0.7))
                                    }
                                    .padding(13)
                                    .background(isSelected ? MemoryStyle.violet.opacity(0.13) : MemoryStyle.surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(isSelected ? MemoryStyle.lilac.opacity(0.48) : Color.white.opacity(0.055), lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "rectangle.stack")
                                .font(.system(size: 30, weight: .light))
                                .foregroundStyle(MemoryStyle.lavender)
                            Text("Здесь пока пусто")
                                .font(.system(size: 18, weight: .semibold, design: .rounded))
                                .foregroundStyle(MemoryStyle.white)
                            Text("Добавь первые слова, чтобы начать обучение.")
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(MemoryStyle.muted)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 38)
                        .background(MemoryStyle.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    if nonEmptyLines.count > cards.count {
                        Text("Не добавлено строк: \(nonEmptyLines.count - cards.count) — проверь формат или повторы.")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(Color.orange.opacity(0.9))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $editing) {
            NavigationStack {
                ZStack {
                    ScreenBackground()
                    VStack(alignment: .leading, spacing: 13) {
                        Text("Каждая карточка — с новой строки. Формат:")
                            .font(.system(size: 13, design: .rounded))
                            .foregroundStyle(MemoryStyle.muted)
                        Text("exchange/обмен/произношение")
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundStyle(MemoryStyle.lavender)
                        TextEditor(text: $draft)
                            .scrollContentBackground(.hidden)
                            .font(.system(size: 15, design: .rounded))
                            .foregroundStyle(MemoryStyle.white)
                            .padding(10)
                            .background(MemoryStyle.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(MemoryStyle.lavender.opacity(0.18), lineWidth: 1))
                    }
                    .padding(20)
                }
                .navigationTitle("Моя база")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Отмена") { editing = false }
                            .foregroundStyle(MemoryStyle.muted)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Сохранить") {
                            let newCards = parse(draft)
                            let oldSelection = ids(selected)
                            selected = newCards.filter { oldSelection.contains($0.id) }.map(\.id).joined(separator: "\n")
                            base = draft
                            editing = false
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(MemoryStyle.lavender)
                    }
                }
            }
            .tint(MemoryStyle.lavender)
        }
    }

    private func libraryStat(value: String, title: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(value).font(.system(size: 23, weight: .bold, design: .rounded)).foregroundStyle(MemoryStyle.white)
            Text(title).font(.system(size: 12, weight: .medium, design: .rounded)).foregroundStyle(MemoryStyle.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(MemoryStyle.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.05), lineWidth: 1))
    }
}

// MARK: - Study session
struct StudyView: View {
    @State private var queue: [Card]
    @State private var flipped = false
    @State private var drag: CGFloat = 0
    @State private var isCompleting = false
    @State private var showFinishContent = false
    @Environment(\.dismiss) private var dismiss

    init(queue: [Card]) {
        _queue = State(initialValue: queue)
    }

    var body: some View {
        ZStack {
            ScreenBackground()
            if isCompleting {
                completionView
                    .transition(.opacity.combined(with: .scale(scale: 0.94)))
            } else {
                studyContent
                    .transition(.opacity)
            }
        }
        .preferredColorScheme(.dark)
        .animation(.spring(response: 0.55, dampingFraction: 0.82), value: isCompleting)
    }

    private var studyContent: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MemoryStyle.white)
                        .frame(width: 42, height: 42)
                        .background(MemoryStyle.surfaceRaised, in: Circle())
                }
                Spacer()
                VStack(spacing: 3) {
                    Text("CARDSMEMORY")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(1.8)
                        .foregroundStyle(MemoryStyle.muted)
                    Text("Осталось: \(queue.count)")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(MemoryStyle.white)
                        .monospacedDigit()
                }
                Spacer()
                BrandMark(compact: true).opacity(0.9)
            }
            .padding(.top, 12)

            HStack(spacing: 5) {
                ForEach(0..<max(1, min(queue.count, 12)), id: \.self) { index in
                    Capsule().fill(index == 0 ? MemoryStyle.lilac : MemoryStyle.surfaceRaised)
                        .frame(height: 3)
                }
            }
            .padding(.top, 24)

            Spacer(minLength: 24)

            if let card = queue.first {
                ZStack {
                    RoundedRectangle(cornerRadius: 29, style: .continuous)
                        .fill(MemoryStyle.violet.opacity(0.22))
                        .frame(height: 390)
                        .rotationEffect(.degrees(4))
                        .padding(.horizontal, 12)
                        .offset(y: 8)
                    RoundedRectangle(cornerRadius: 29, style: .continuous)
                        .fill(MemoryStyle.lavender.opacity(0.72))
                        .frame(height: 390)
                        .rotationEffect(.degrees(-2))
                        .padding(.horizontal, 6)
                    VStack(spacing: 0) {
                        HStack {
                            Text(flipped ? "ПЕРЕВОД" : "КАРТОЧКА")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .tracking(1.7)
                                .foregroundStyle(MemoryStyle.violet.opacity(0.8))
                            Spacer()
                            Image(systemName: flipped ? "arrow.uturn.backward" : "rectangle.portrait")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(MemoryStyle.violet.opacity(0.8))
                        }
                        Spacer()
                        Text(flipped ? card.back : card.front)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .tracking(-0.6)
                            .foregroundStyle(Color(red: 0.12, green: 0.08, blue: 0.18))
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.55)
                            .lineLimit(5)
                            .frame(maxWidth: .infinity)
                            .contentTransition(.opacity)
                        if flipped && !card.note.isEmpty {
                            Text(card.note)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundStyle(MemoryStyle.violet)
                                .multilineTextAlignment(.center)
                                .padding(.top, 16)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        Spacer()
                        HStack(spacing: 7) {
                            Image(systemName: "hand.tap")
                            Text(flipped ? "Нажми, чтобы увидеть слово" : "Нажми, чтобы перевернуть")
                        }
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(MemoryStyle.violet.opacity(0.75))
                    }
                    .padding(25)
                    .frame(height: 390)
                    .background(
                        LinearGradient(colors: [Color(red: 0.96, green: 0.93, blue: 0.99), Color(red: 0.84, green: 0.77, blue: 0.96)], startPoint: .topLeading, endPoint: .bottomTrailing),
                        in: RoundedRectangle(cornerRadius: 29, style: .continuous)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 29, style: .continuous).stroke(Color.white.opacity(0.7), lineWidth: 1))
                    .shadow(color: MemoryStyle.violet.opacity(0.18), radius: 28, y: 16)
                    .contentShape(RoundedRectangle(cornerRadius: 29, style: .continuous))
                    .offset(y: drag * 0.72)
                    .rotationEffect(.degrees(Double(drag / 32)))
                    .opacity(1.0 - min(Double(abs(drag)) / 650.0, 0.35))
                    .onTapGesture {
                        withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) { flipped.toggle() }
                    }
                    .gesture(
                        DragGesture(minimumDistance: 12)
                            .onChanged { value in
                                if abs(value.translation.height) > abs(value.translation.width) {
                                    drag = value.translation.height
                                }
                            }
                            .onEnded { value in
                                let vertical = value.translation.height
                                if abs(vertical) > 85 && abs(vertical) > abs(value.translation.width) {
                                    swipe(vertical)
                                } else {
                                    withAnimation(.spring(response: 0.42, dampingFraction: 0.72)) { drag = 0 }
                                }
                            }
                    )
                    .animation(.spring(response: 0.34, dampingFraction: 0.78), value: flipped)
                }
                .padding(.horizontal, 18)
                .id(card.id)
                .transition(.asymmetric(insertion: .move(edge: .bottom).combined(with: .opacity), removal: .move(edge: .top).combined(with: .opacity)))
            }

            Spacer(minLength: 26)

            VStack(spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.up")
                    Text("Запомнил")
                    Spacer()
                    Text("Повторить")
                    Image(systemName: "arrow.down")
                }
                .font(.system(size: 12, weight: .semibold, design: .rounded))
                .foregroundStyle(MemoryStyle.muted)
                HStack(spacing: 10) {
                    swipeHint(symbol: "arrow.up", title: "Знаю", subtitle: "Свайп вверх", tint: MemoryStyle.lavender)
                    swipeHint(symbol: "arrow.down", title: "Повторить", subtitle: "Свайп вниз", tint: MemoryStyle.white)
                }
            }
            .padding(.bottom, 16)
        }
        .padding(.horizontal, 20)
    }

    private var completionView: some View {
        ZStack {
            ForEach(0..<18, id: \.self) { index in
                Circle()
                    .fill([MemoryStyle.lavender, MemoryStyle.lilac, MemoryStyle.violet][index % 3].opacity(0.75))
                    .frame(width: CGFloat(5 + (index % 4) * 3), height: CGFloat(5 + (index % 4) * 3))
                    .offset(x: showFinishContent ? CGFloat((index * 37) % 280 - 140) : 0,
                            y: showFinishContent ? CGFloat((index * 53) % 390 - 195) : 0)
                    .opacity(showFinishContent ? 0.8 : 0)
                    .animation(.easeOut(duration: 1.05).delay(Double(index) * 0.018), value: showFinishContent)
            }
            VStack(spacing: 18) {
                ZStack {
                    Circle().fill(MemoryStyle.violet.opacity(0.15)).frame(width: 142, height: 142)
                    Circle().stroke(MemoryStyle.lavender.opacity(0.35), lineWidth: 1).frame(width: 118, height: 118)
                    Image(systemName: "checkmark")
                        .font(.system(size: 42, weight: .medium))
                        .foregroundStyle(MemoryStyle.lavender)
                        .scaleEffect(showFinishContent ? 1 : 0.35)
                        .rotationEffect(.degrees(showFinishContent ? 0 : -35))
                        .animation(.spring(response: 0.65, dampingFraction: 0.55).delay(0.12), value: showFinishContent)
                }
                .padding(.bottom, 8)
                Text("Так держать!!!")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .tracking(-0.7)
                    .foregroundStyle(MemoryStyle.white)
                    .scaleEffect(showFinishContent ? 1 : 0.86)
                    .opacity(showFinishContent ? 1 : 0)
                    .animation(.spring(response: 0.55, dampingFraction: 0.72).delay(0.22), value: showFinishContent)
                Text("Сессия завершена. Отличная работа!")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(MemoryStyle.muted)
                    .opacity(showFinishContent ? 1 : 0)
                    .animation(.easeOut(duration: 0.45).delay(0.38), value: showFinishContent)
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 9) {
                        Image(systemName: "arrow.left")
                        Text("Вернуться в меню")
                    }
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.top, 18)
                .opacity(showFinishContent ? 1 : 0)
                .offset(y: showFinishContent ? 0 : 14)
                .animation(.spring(response: 0.55, dampingFraction: 0.8).delay(0.48), value: showFinishContent)
            }
            .padding(.horizontal, 30)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.3).delay(0.08)) { showFinishContent = true }
        }
    }

    private func swipeHint(symbol: String, title: String, subtitle: String, tint: Color) -> some View {
        VStack(spacing: 7) {
            Image(systemName: symbol)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(tint)
            Text(title)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(MemoryStyle.white)
            Text(subtitle)
                .font(.system(size: 10, design: .rounded))
                .foregroundStyle(MemoryStyle.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 13)
        .background(MemoryStyle.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Color.white.opacity(0.05), lineWidth: 1))
    }

    private func swipe(_ height: CGFloat) {
        guard !queue.isEmpty else { return }
        let card = queue.first!
        let direction: CGFloat = height < 0 ? -1 : 1
        withAnimation(.spring(response: 0.34, dampingFraction: 0.82)) {
            drag = direction * 700
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            if height > 0 { queue.append(card) }
            if !queue.isEmpty { queue.removeFirst() }
            flipped = false
            drag = 0
            if queue.isEmpty {
                withAnimation(.spring(response: 0.58, dampingFraction: 0.82)) {
                    isCompleting = true
                }
            }
        }
    }
}
