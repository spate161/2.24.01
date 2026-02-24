// BarJoy Games App - Full Code (Apple-grade UI)
// Copy into ContentView.swift in Xcode

import SwiftUI
import AVFoundation
import GoogleMobileAds

@main
struct BarJoyGamesApp: App {
    var body: some Scene {
        WindowGroup {
            HomePageView()
        }
    }
}

// MARK: - THEME HELPERS
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Color.black, Color(white: 0.06)],
            startPoint: .top,
            endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.white.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.white.opacity(0.08), lineWidth: 1)
                    )
            )
            .shadow(color: Color.white.opacity(0.04), radius: 10, y: 6)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    let color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 20, weight: .bold))
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(color)
            .cornerRadius(16)
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .shadow(color: color.opacity(0.35), radius: 12, y: 8)
    }
}

extension View {
    func glassCard() -> some View { modifier(GlassCard()) }
}

// MARK: - AD BANNER VIEW
struct AdBannerView: UIViewRepresentable {
    let adUnitID: String

    func makeUIView(context: Context) -> BannerView {
        let bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = adUnitID
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            bannerView.rootViewController = rootVC
        }
        
        bannerView.load(Request())
        return bannerView
    }
    
    func updateUIView(_ uiView: BannerView, context: Context) {}
}

// MARK: - HOME VIEW
struct HomePageView: View {
    @State private var showingInstructions = false
    
    private let games: [(title: String, icon: String, color: Color, destination: AnyView)] = [
        ("Wavelength", "waveform.circle.fill", .blue, AnyView(WavelengthView())),
        ("Beat the Cube", "cube.fill", .pink, AnyView(BeatTheCubeView())),
        ("Kings", "crown.fill", .yellow, AnyView(KingsView())),
        ("Forehead", "person.fill.questionmark", .purple, AnyView(ForeheadView())),
        ("Slevens", "dice.fill", .green, AnyView(SlevensView())),
        ("SpyMuz", "eye.slash.fill", .orange, AnyView(SpyMuzView())),
        ("Fingers", "hand.tap.fill", .cyan, AnyView(FingersView())),
        ("Wheel of Muz", "circle.hexagongrid.circle.fill", .red, AnyView(ChooserView()))
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                AppBackground()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        VStack(spacing: 10) {
                            Text("BarJoy Games")
                                .font(.system(size: 40, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                                .tracking(0.5)
                                .frame(maxWidth: .infinity, alignment: .center)
                            
                            Text("bar games, beautifully simple")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.white.opacity(0.6))
                                .frame(maxWidth: .infinity, alignment: .center)
                        }
                        .padding(.top, 26)
                        .padding(.horizontal, 24)
                        
                        VStack(spacing: 12) {
                            ForEach(games, id: \.title) { g in
                                NavigationLink(destination: g.destination) {
                                    GameButton(title: g.title, icon: g.icon, color: g.color)
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 24)
                    }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    VStack(spacing: 8) {
                        AdBannerView(adUnitID: "ca-app-pub-6351132856457089/4284263231")
                            .frame(height: 50)
                        
                        Text("Created by Shaan Patel")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.45))
                            .padding(.bottom, 6)
                    }
                    .frame(maxWidth: .infinity)
                    .background(Color.clear)
                }
                
                VStack {
                    HStack {
                        Spacer()
                        Button(action: { showingInstructions.toggle() }) {
                            Image(systemName: "info.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(.white)
                                .padding(10)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                        .padding(.trailing, 16)
                        .padding(.top, 6)
                    }
                    Spacer()
                }
            }
            .sheet(isPresented: $showingInstructions) {
                InstructionsView()
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct GameButton: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.25))
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Text(title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.5))
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .glassCard()
    }
}

// MARK: - INSTRUCTIONS
struct InstructionsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selectedGame: String? = nil
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 18) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                    Text("Instructions")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Color.clear.frame(width: 44, height: 44)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(["Wavelength", "Beat the Cube", "Kings", "Forehead", "Slevens", "SpyMuz", "Fingers", "Wheel of Muz"], id: \.self) { game in
                            Button(action: {
                                withAnimation(.spring()) {
                                    selectedGame = selectedGame == game ? nil : game
                                }
                            }) {
                                VStack(spacing: 0) {
                                    HStack {
                                        Text(game)
                                            .font(.system(size: 18, weight: .semibold))
                                            .foregroundColor(.white)
                                        Spacer()
                                        Image(systemName: selectedGame == game ? "chevron.up" : "chevron.down")
                                            .foregroundColor(.white.opacity(0.6))
                                    }
                                    .padding()
                                    
                                    if selectedGame == game {
                                        Text(getInstructions(for: game))
                                            .font(.system(size: 15))
                                            .foregroundColor(.white.opacity(0.8))
                                            .padding([.horizontal, .bottom])
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                    }
                                }
                                .glassCard()
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
    
    func getInstructions(for game: String) -> String {
        switch game {
        case "Wavelength": return "Put phone on forehead, tap Next. Others see a 1-10 number. Give a category, they respond based on the number."
        case "Beat the Cube": return "9 cards face up. Pick one, guess Higher/Lower/Push. Correct = card updates. Wrong = spot dies. Survive with 1+ spots alive. Ace = 1."
        case "Kings": return "Classic Kings Cup. Draw cards and follow your house rules. Paranoia cards (6) now have a coin flip!"
        case "Forehead": return "Put phone on forehead. Ask yes/no questions to guess who you are."
        case "Slevens": return "Roll dice. Screen flashes on 7, 11, or doubles."
        case "SpyMuz": return "Spies don't know the location. Everyone else does. Find the spy!"
        case "Fingers": return "Place fingers on screen. Screen lights up with neon glows. Count shows how many fingers are touching."
        case "Wheel of Muz": return "Add player names. Spin to eliminate players until one winner remains."
        default: return ""
        }
    }
}

// MARK: - FINGERS GAME
struct TouchPoint: Identifiable {
    let id = UUID()
    let location: CGPoint
    let color: Color
}

struct FingersView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var touches: [TouchPoint] = []
    @State private var fingerCount = 0
    
    let neonColors: [Color] = [
        .cyan, .pink, .yellow, .green, .purple,
        .orange, .blue, .red, .mint, .indigo,
        .teal, .brown, .gray, .white, .cyan.opacity(0.7),
        .pink.opacity(0.7), .yellow.opacity(0.7), .green.opacity(0.7),
        .purple.opacity(0.7), .orange.opacity(0.7)
    ]
    
    var body: some View {
        ZStack {
            AppBackground()
            
            TouchDetectionView { locations in
                updateTouches(locations)
            }
            .zIndex(0)
            
            ForEach(touches) { touch in
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                touch.color.opacity(0.9),
                                touch.color.opacity(0.4),
                                touch.color.opacity(0.0)
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 90
                        )
                    )
                    .frame(width: 180, height: 180)
                    .position(touch.location)
                    .blur(radius: 20)
            }
            
            VStack {
                Text("\(fingerCount)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .cyan, radius: 20)
                    .padding(.top, 80)
                
                Spacer()
            }
            
            VStack {
                Spacer()
                Text("\(fingerCount)")
                    .font(.system(size: 120, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .cyan, radius: 20)
                    .rotationEffect(.degrees(180))
                    .padding(.bottom, 80)
            }
            
            VStack {
                Spacer()
                Text("Place one finger")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
                    .padding(.bottom, 20)
            }
            
            topBackButton
                .zIndex(1)
        }
        .navigationBarHidden(true)
    }
    
    var topBackButton: some View {
        VStack {
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                        .padding(12)
                        .background(.ultraThinMaterial, in: Circle())
                }
                Spacer()
            }
            .padding(.leading, 14)
            .padding(.top, 6)
            Spacer()
        }
    }
    
    func updateTouches(_ locations: [CGPoint]) {
        fingerCount = locations.count
        touches = locations.enumerated().map { index, location in
            TouchPoint(
                location: location,
                color: neonColors[index % neonColors.count]
            )
        }
    }
}

struct TouchDetectionView: UIViewRepresentable {
    var onTouchChange: ([CGPoint]) -> Void
    
    func makeUIView(context: Context) -> TouchableView {
        let view = TouchableView()
        view.onTouchChange = onTouchChange
        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = true
        return view
    }
    
    func updateUIView(_ uiView: TouchableView, context: Context) {}
}

class TouchableView: UIView {
    var onTouchChange: (([CGPoint]) -> Void)?
    private var activeTouches: Set<UITouch> = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isMultipleTouchEnabled = true
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        self.isMultipleTouchEnabled = true
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        activeTouches.formUnion(touches)
        reportTouches()
    }
    
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        reportTouches()
    }
    
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        activeTouches.subtract(touches)
        reportTouches()
    }
    
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        activeTouches.subtract(touches)
        reportTouches()
    }
    
    private func reportTouches() {
        let locations = activeTouches.map { $0.location(in: self) }
        onTouchChange?(locations)
    }
}

// MARK: - WAVELENGTH
struct WavelengthView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var currentNumber: Int? = nil
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack {
                topBackButton
                
                Spacer()
                
                if let number = currentNumber {
                    Text("\(number)")
                        .font(.system(size: 200, weight: .black))
                        .foregroundColor(.cyan)
                        .shadow(color: .cyan.opacity(0.5), radius: 20)
                } else {
                    Text("Tap Next")
                        .font(.system(size: 28, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        currentNumber = Int.random(in: 1...10)
                    }
                }) {
                    Text("NEXT")
                }
                .buttonStyle(PrimaryButtonStyle(color: .blue))
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarHidden(true)
    }
    
    var topBackButton: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(.ultraThinMaterial, in: Circle())
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.top, 6)
    }
}

// MARK: - BEAT THE CUBE
struct CubeCard: Identifiable {
    let value: Int
    let suit: String
    var id: Int { value * 10 + (suit == "spades" ? 0 : suit == "hearts" ? 1 : suit == "diamonds" ? 2 : 3) }
    
    var rankString: String {
        switch value {
        case 1: return "A"
        case 11: return "J"
        case 12: return "Q"
        case 13: return "K"
        default: return "\(value)"
        }
    }
}

class BeatTheCubeViewModel: ObservableObject {
    @Published var deck: [CubeCard] = []
    @Published var gridCards: [CubeCard?] = Array(repeating: nil, count: 9)
    @Published var activeCards: [Bool] = Array(repeating: true, count: 9)
    @Published var lastCards: [CubeCard?] = Array(repeating: nil, count: 9)
    @Published var nextCardIndex: Int = 0
    @Published var gameStatus: String? = nil
    
    var cardsLeft: Int { deck.count - nextCardIndex }
    
    init() { newGame() }
    
    func newGame() {
        gameStatus = nil
        activeCards = Array(repeating: true, count: 9)
        lastCards = Array(repeating: nil, count: 9)
        deck = (1...13).flatMap { value in
            ["spades", "hearts", "diamonds", "clubs"].map { CubeCard(value: value, suit: $0) }
        }.shuffled()
        gridCards = Array(deck.prefix(9))
        deck.removeFirst(9)
        nextCardIndex = 0
    }
    
    func guess(for index: Int, guess: String) {
        guard nextCardIndex < deck.count, activeCards[index], let currentCard = gridCards[index] else {
            checkGameEnd()
            return
        }
        let nextCard = deck[nextCardIndex]
        nextCardIndex += 1
        
        let correct: Bool
        switch guess {
        case "Higher": correct = nextCard.value > currentCard.value
        case "Lower": correct = nextCard.value < currentCard.value
        case "Push": correct = nextCard.value == currentCard.value
        default: correct = false
        }
        
        if correct {
            gridCards[index] = nextCard
        } else {
            activeCards[index] = false
            lastCards[index] = nextCard
        }
        checkGameEnd()
    }
    
    private func checkGameEnd() {
        if !activeCards.contains(true) {
            gameStatus = "Game Over!"
        } else if nextCardIndex >= deck.count {
            gameStatus = "You Won!"
        }
    }
}

struct BeatTheCubeView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var vm = BeatTheCubeViewModel()
    @State private var selectedIndex: Int? = nil
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack(spacing: 16) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                    Text("\(vm.cardsLeft) cards left")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                
                Spacer()
                
                if let status = vm.gameStatus {
                    Text(status)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.pink)
                }
                
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 12) {
                    ForEach(0..<9, id: \.self) { i in
                        Button(action: { if vm.activeCards[i] { selectedIndex = i } }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(vm.activeCards[i] ? Color.white.opacity(0.14) : Color.white.opacity(0.05))
                                    .frame(height: 100)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .stroke(selectedIndex == i ? Color.pink : Color.clear, lineWidth: 3)
                                    )
                                
                                if let card = vm.gridCards[i], vm.activeCards[i] {
                                    Text(card.rankString)
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(.white)
                                } else if let last = vm.lastCards[i] {
                                    Text(last.rankString)
                                        .font(.system(size: 36, weight: .bold))
                                        .foregroundColor(.white.opacity(0.3))
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                HStack(spacing: 12) {
                    Button("HIGHER") { makeGuess("Higher") }
                        .buttonStyle(PrimaryButtonStyle(color: .green))
                    Button("LOWER") { makeGuess("Lower") }
                        .buttonStyle(PrimaryButtonStyle(color: .pink))
                    Button("PUSH") { makeGuess("Push") }
                        .buttonStyle(PrimaryButtonStyle(color: .yellow))
                }
                .padding(.horizontal, 20)
                
                Button("New Game") {
                    vm.newGame()
                    selectedIndex = nil
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white.opacity(0.8))
                .padding(.top, 6)
                
                Text("*Ace is low")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.5))
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
    
    func makeGuess(_ guess: String) {
        if let i = selectedIndex {
            vm.guess(for: i, guess: guess)
            selectedIndex = nil
        }
    }
}

// MARK: - KINGS
struct KingsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var deck: [CubeCard] = []
    @State private var currentCard: CubeCard? = nil
    
    @State private var aceSeconds = 60
    @State private var aceTimerRunning = false
    @State private var aceTimer: Timer?
    
    // Coin flip states
    @State private var showCoin = false
    @State private var coinResult: String? = nil
    @State private var isFlipping = false
    @State private var flipAnimation = false
    
    init() {
        _deck = State(initialValue: (1...13).flatMap { v in
            ["spades", "hearts", "diamonds", "clubs"].map { CubeCard(value: v, suit: $0) }
        }.shuffled())
    }
    
    var instructionText: String {
        guard let card = currentCard else { return "" }
        switch card.value {
        case 2: return "You"
        case 3: return "Me"
        case 4: return "FMK"
        case 5: return "Drive"
        case 6: return "Paranoia"
        case 7: return "Heaven"
        case 8: return "Mate"
        case 9: return "Rhyme"
        case 10: return "Categories"
        case 11: return "Yeehaw or NHIE"
        case 12: return "Question Master?"
        case 13: return "Chose a rule"
        case 1: return "Hot seat"
        default: return ""
        }
    }
    
    var isAce: Bool {
        currentCard?.value == 1
    }
    
    var isParanoia: Bool {
        currentCard?.value == 6
    }
    
    var aceTimerText: String {
        let m = aceSeconds / 60
        let s = aceSeconds % 60
        return String(format: "%d:%02d", m, s)
    }
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                    
                    // Coin flip button (only shows when paranoia card is drawn)
                    if showCoin {
                        Button(action: flipCoin) {
                            ZStack {
                                Circle()
                                    .fill(Color.yellow)
                                    .frame(width: 50, height: 50)
                                    .shadow(color: .yellow.opacity(0.4), radius: 8, y: 4)
                                
                                if isFlipping {
                                    Text("?")
                                        .font(.system(size: 24, weight: .black))
                                        .foregroundColor(.black)
                                        .rotationEffect(.degrees(flipAnimation ? 720 : 0))
                                } else if let result = coinResult {
                                    Text(result == "Heads" ? "H" : "T")
                                        .font(.system(size: 24, weight: .black))
                                        .foregroundColor(.black)
                                } else {
                                    Image(systemName: "questionmark")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.black)
                                }
                            }
                        }
                        .disabled(isFlipping)
                    }
                    
                    Spacer()
                    
                    if isAce {
                        Text(aceTimerText)
                            .font(.system(size: 20, weight: .bold, design: .monospaced))
                            .foregroundColor(.yellow)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(10)
                            .onTapGesture { startAceTimer() }
                    } else {
                        // Invisible spacer to balance layout when timer isn't showing
                        Color.clear.frame(width: 88, height: 32)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                
                Spacer()
                
                if let card = currentCard {
                    VStack(spacing: 12) {
                        PlayingCardView(card: card)
                        
                        Text(instructionText)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white.opacity(0.9))
                        
                        // Show coin flip result when it's a paranoia card
                        if isParanoia && showCoin {
                            if let result = coinResult {
                                Text(result)
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(.yellow)
                                    .padding(.top, 8)
                            } else if !isFlipping {
                                Text("Tap the coin to flip")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                                    .padding(.top, 4)
                            }
                        }
                    }
                } else {
                    Text("KINGS")
                        .font(.system(size: 48, weight: .black))
                        .foregroundColor(.yellow)
                        .shadow(color: .yellow.opacity(0.4), radius: 20)
                }
                
                Spacer()
                
                Button(action: {
                    if !deck.isEmpty {
                        withAnimation {
                            currentCard = deck.removeFirst()
                            
                            // Reset coin state
                            coinResult = nil
                            isFlipping = false
                            flipAnimation = false
                            
                            if currentCard?.value == 1 {
                                // Ace card
                                resetAceTimer()
                                showCoin = false
                            } else if currentCard?.value == 6 {
                                // Paranoia card - show coin
                                showCoin = true
                                aceTimerRunning = false
                                aceTimer?.invalidate()
                            } else {
                                // Other cards
                                showCoin = false
                                aceTimerRunning = false
                                aceTimer?.invalidate()
                            }
                        }
                    }
                }) {
                    Text("DEAL")
                }
                .buttonStyle(PrimaryButtonStyle(color: .yellow))
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarHidden(true)
        .onDisappear { aceTimer?.invalidate() }
    }
    
    func resetAceTimer() {
        aceSeconds = 60
        aceTimerRunning = false
        aceTimer?.invalidate()
    }
    
    func startAceTimer() {
        guard isAce, !aceTimerRunning else { return }
        aceTimerRunning = true
        aceTimer?.invalidate()
        aceTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            if aceSeconds > 0 {
                aceSeconds -= 1
            } else {
                aceTimer?.invalidate()
                aceTimerRunning = false
            }
        }
    }
    
    func flipCoin() {
        guard !isFlipping else { return }
        
        isFlipping = true
        coinResult = nil
        
        // Start flip animation
        withAnimation(.easeInOut(duration: 1.0)) {
            flipAnimation = true
        }
        
        // Show result after animation
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            coinResult = Bool.random() ? "Heads" : "Tails"
            isFlipping = false
            
            // Reset animation for next flip
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                flipAnimation = false
            }
        }
    }
}

struct PlayingCardView: View {
    let card: CubeCard
    
    var suitSymbol: String {
        switch card.suit {
        case "spades": return "♠"
        case "hearts": return "♥"
        case "diamonds": return "♦"
        case "clubs": return "♣"
        default: return ""
        }
    }
    
    var cardColor: Color {
        card.suit == "hearts" || card.suit == "diamonds" ? .red : .black
    }
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.white)
                .frame(width: 230, height: 310)
            
            VStack {
                HStack {
                    VStack(alignment: .leading) {
                        Text(card.rankString).font(.system(size: 36, weight: .bold)).foregroundColor(cardColor)
                        Text(suitSymbol).font(.system(size: 32)).foregroundColor(cardColor)
                    }
                    Spacer()
                }
                .padding(20)
                
                Spacer()
                Text(suitSymbol).font(.system(size: 100)).foregroundColor(cardColor)
                Spacer()
            }
            .frame(width: 230, height: 310)
        }
        .shadow(color: .black.opacity(0.35), radius: 20, y: 12)
    }
}

// MARK: - FOREHEAD
struct ForeheadView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isReady = true
    @State private var currentPerson = ""
    @State private var people: [String] = []
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                
                Spacer()
                
                if isReady {
                    Text("Ready?")
                        .font(.system(size: 60, weight: .black))
                        .foregroundColor(.white)
                } else {
                    Text(currentPerson)
                        .font(.system(size: 56, weight: .black))
                        .foregroundColor(.purple)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                Button(action: {
                    withAnimation {
                        if isReady { isReady = false }
                        fetchPerson()
                    }
                }) {
                    Text("NEXT")
                }
                .buttonStyle(PrimaryButtonStyle(color: .purple))
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarHidden(true)
        .onAppear { loadPeople() }
    }
    
    func loadPeople() {
        people = "Taylor Swift, Beyoncé, Drake, Billie Eilish, Kanye West, Rihanna, Justin Bieber, Ariana Grande, Michael Jackson, Elvis Presley, John Lennon, Paul McCartney, Tupac Shakur, Kurt Cobain, Whitney Houston, Prince, Freddie Mercury, Adele, Post Malone, Lady Gaga, Eminem, Leonardo DiCaprio, Jennifer Lawrence, Dwayne Johnson, Zendaya, Tom Hanks, Brad Pitt, Angelina Jolie, Robert Downey Jr., Meryl Streep, Marilyn Monroe, Johnny Depp, Will Smith, Denzel Washington, Scarlett Johansson, Ryan Reynolds, Margot Robbie, Chris Evans, Robin Williams, Heath Ledger, James Dean, LeBron James, Michael Jordan, Tom Brady, Serena Williams, Cristiano Ronaldo, Lionel Messi, Kobe Bryant, Muhammad Ali, Stephen Curry, Simone Biles, Abraham Lincoln, Martin Luther King Jr., George Washington, John F. Kennedy, Barack Obama, Donald Trump, Joe Biden, Kamala Harris, Hillary Clinton, Ronald Reagan, MrBeast, Kylie Jenner, Kim Kardashian, Charli D'Amelio, Logan Paul, Jake Paul, PewDiePie, Addison Rae, David Dobrik, Emma Chamberlain, Oprah Winfrey, Ellen DeGeneres, Walt Disney, Steve Jobs, Elon Musk, Bill Gates, Mark Zuckerberg, Greta Thunberg, Malala Yousafzai, Albert Einstein, Kevin Hart, Dave Chappelle, Jimmy Fallon, Stephen Colbert, Jerry Seinfeld, J.K. Rowling, Stephen King, Stan Lee, George R.R. Martin, Dr. Seuss, Mahatma Gandhi, Nelson Mandela, Jesus Christ, Cleopatra, Adolf Hitler, Chadwick Boseman, Selena Gomez, Chris Hemsworth, Miley Cyrus, Timothée Chalamet, Ed Sheeran, Nicki Minaj, Bruno Mars, SZA, The Weeknd, Cardi B, Travis Scott, Dua Lipa, Jay-Z, Madonna, Bob Dylan, Aretha Franklin, Stevie Wonder, Mariah Carey, David Bowie, Notorious B.I.G., Amy Winehouse, Bob Marley, Jimi Hendrix, Dolly Parton, Alicia Keys, Snoop Dogg, Lil Wayne, Shakira, Jennifer Lopez, Chris Pratt, Ryan Gosling, Natalie Portman, Anne Hathaway, Hugh Jackman, Keanu Reeves, Sandra Bullock, Julia Roberts, George Clooney, Matthew McConaughey, Mark Wahlberg, Christian Bale, Emma Watson, Daniel Radcliffe, Robert Pattinson, Kristen Stewart, Zac Efron, Vanessa Hudgens, Samuel L. Jackson, Morgan Freeman, Jamie Foxx, Will Ferrell, Adam Sandler, Melissa McCarthy, Eddie Murphy, Jim Carrey, Paul Rudd, Ben Affleck, Matt Damon, Tom Cruise, Nicolas Cage, Sylvester Stallone, Arnold Schwarzenegger, Bruce Willis, Harrison Ford, Natalie Wood, Audrey Hepburn, Viola Davis, Lupita Nyong'o, Emma Stone, Kevin Durant, Giannis Antetokounmpo, Patrick Mahomes, Aaron Rodgers, Tiger Woods, Naomi Osaka, Venus Williams, Usain Bolt, Michael Phelps, Katie Ledecky, Alex Morgan, Megan Rapinoe, Wayne Gretzky, Jackie Robinson, Babe Ruth, Derek Jeter, Billie Jean King, Roger Federer, Rafael Nadal, Novak Djokovic, Franklin D. Roosevelt, Thomas Jefferson, Theodore Roosevelt, Bill Clinton, George W. Bush, Michelle Obama, Alexandria Ocasio-Cortez, Bernie Sanders, Nancy Pelosi, Ruth Bader Ginsburg, Winston Churchill, Angela Merkel, Vladimir Putin, Justin Trudeau, Boris Johnson, Princess Diana, Kate Middleton, Prince William, Prince Harry, Meghan Markle, Dalai Lama, Pope Francis, Mother Teresa, Phil Jackson, Bill Belichick, Alex Rodriguez, David Beckham, Pelé, Mia Hamm, Conor McGregor, Ronda Rousey, Bruce Lee, Jackie Chan, Steven Spielberg, Christopher Nolan, Quentin Tarantino, Martin Scorsese, James Cameron, Ava DuVernay, Greta Gerwig, Jordan Peele, Tyler Perry, George Lucas, Charlie Chaplin, Lucille Ball, Betty White, Carol Burnett, Tina Fey, Amy Poehler, Maya Angelou, Toni Morrison, Ernest Hemingway, William Shakespeare, Jane Austen, Mark Twain, Harper Lee, Andy Warhol, Pablo Picasso, Frida Kahlo, Leonardo da Vinci, Justin Timberlake, Britney Spears, Christina Aguilera, Gwen Stefani, Pitbull, Frank Sinatra, Louis Armstrong, Ray Charles, James Brown, Marvin Gaye, Diana Ross, Mick Jagger, Bono, Chris Martin, Adam Levine, Harry Styles, Zayn Malik, Niall Horan, Liam Payne, Louis Tomlinson, Camila Cabello, Demi Lovato, Nick Jonas, Joe Jonas, Kevin Jonas, Lizzo, Megan Thee Stallion, Doja Cat, Olivia Rodrigo, Sabrina Carpenter, Chappell Roan, Ice Spice, Jack Harlow, Lil Nas X, Bad Bunny, J Balvin, Maluma, Michael B. Jordan, Robert De Niro, Al Pacino, Marlon Brando, Jack Nicholson, Clint Eastwood, Anthony Hopkins, Joaquin Phoenix, Adam Driver, Florence Pugh, Saoirse Ronan, Anya Taylor-Joy, Hailee Steinfeld, Millie Bobby Brown, Sophie Turner, Maisie Williams, Bella Thorne, Dove Cameron, Sydney Sweeney, Jacob Elordi, Glen Powell, Simone Biles, Gabby Douglas, Aly Raisman, Sunisa Lee, Jordan Chiles, Laurie Hernandez, James Harden, Damian Lillard, Anthony Davis, Devin Booker, Jayson Tatum, Luka Dončić, Nikola Jokić, Ja Morant, Zion Williamson, Caitlin Clark, Breanna Stewart, A'ja Wilson, Diana Taurasi, Candace Parker, Josh Allen, Lamar Jackson, Jalen Hurts, Dak Prescott, Christian McCaffrey, Saquon Barkley, Travis Kelce, Davante Adams, Tyreek Hill, Justin Jefferson, CeeDee Lamb, Ja'Marr Chase, Peyton Manning, Joe Montana, Drew Brees, Jim Brown, Walter Payton, Emmitt Smith, Jerry Rice"
            .components(separatedBy: ",")
    }
    
    func fetchPerson() {
        currentPerson = people.randomElement() ?? "Unknown"
    }
}

// MARK: - SLEVENS
struct SlevensView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var dice = (1, 1)
    @State private var isRolling = false
    @State private var flashOpacity = 0.0
    @State private var rollProgress: Double = 0.0
    @State private var remainingTime: Double = 0.0
    @State private var timer: Timer?
    @State private var tempDice = (1, 1)
    @State private var rollDuration: Double = 2.0
    
    var body: some View {
        ZStack {
            AppBackground()
            
            Rectangle()
                .fill(Color.green.opacity(flashOpacity))
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.2), value: flashOpacity)
            
            VStack(spacing: 22) {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                
                Text("Slevens")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Spacer()
                
                HStack(spacing: 22) {
                    DieView(value: isRolling ? tempDice.0 : dice.0)
                    DieView(value: isRolling ? tempDice.1 : dice.1)
                }
                
                if isRolling {
                    Text(String(format: "%.2f", remainingTime))
                        .font(.system(size: 32, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                    
                    ProgressView(value: rollProgress, total: 1.0)
                        .progressViewStyle(LinearProgressViewStyle(tint: .green))
                        .frame(width: 220)
                } else {
                    VStack(spacing: 8) {
                        Text("Sum: \(dice.0 + dice.1)")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)
                        if dice.0 == dice.1 {
                            Text("DOUBLES!")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.green)
                        }
                    }
                }
                
                Spacer()
                
                Button(action: rollDice) {
                    Text(isRolling ? "ROLLING..." : "ROLL")
                }
                .buttonStyle(PrimaryButtonStyle(color: isRolling ? .gray : .green))
                .disabled(isRolling)
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
        }
        .navigationBarHidden(true)
    }
    
    func rollDice() {
        rollDuration = Double.random(in: 1.5...2.5)
        isRolling = true
        rollProgress = 0.0
        remainingTime = rollDuration
        tempDice = (Int.random(in: 1...6), Int.random(in: 1...6))
        
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            rollProgress += 0.05 / rollDuration
            remainingTime -= 0.05
            
            if rollProgress >= 1.0 || remainingTime <= 0 {
                timer?.invalidate()
                finishRoll()
            } else {
                tempDice = (Int.random(in: 1...6), Int.random(in: 1...6))
            }
        }
    }
    
    func finishRoll() {
        isRolling = false
        dice = (Int.random(in: 1...6), Int.random(in: 1...6))
        tempDice = dice
        
        let sum = dice.0 + dice.1
        if sum == 7 || sum == 11 || dice.0 == dice.1 {
            flash()
        }
    }
    
    func flash() {
        var count = 0
        Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { timer in
            flashOpacity = flashOpacity == 0 ? 0.6 : 0
            count += 1
            if count >= 6 {
                timer.invalidate()
                flashOpacity = 0
            }
        }
    }
}

struct DieView: View {
    let value: Int
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white)
                .frame(width: 110, height: 110)
            DieDots(value: value)
        }
        .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
    }
}

struct DieDots: View {
    let value: Int
    
    var body: some View {
        GeometryReader { g in
            let size = g.size.width
            let dot: CGFloat = size / 9
            let s = size / 4
            let m = size / 2
            
            ZStack {
                if value == 1 {
                    Circle().fill(Color.black).frame(width: dot).position(x: m, y: m)
                } else if value == 2 {
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: size-s)
                } else if value == 3 {
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: m, y: m)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: size-s)
                } else if value == 4 {
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: size-s)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: size-s)
                } else if value == 5 {
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: size-s)
                    Circle().fill(Color.black).frame(width: dot).position(x: m, y: m)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: size-s)
                } else if value == 6 {
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: m)
                    Circle().fill(Color.black).frame(width: dot).position(x: s, y: size-s)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: s)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: m)
                    Circle().fill(Color.black).frame(width: dot).position(x: size-s, y: size-s)
                }
            }
        }
        .frame(width: 110, height: 110)
    }
}

// MARK: - SPYMUZ
struct Player: Identifiable {
    let id: Int
    let name: String
    let isSpy: Bool
    let location: String?
    var isRevealed = false
}

struct SpyMuzView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var playerCount = ""
    @State private var spyCount = ""
    @State private var useTimer = false
    @State private var timerMinutes = ""
    @State private var gameStarted = false
    @State private var players: [Player] = []
    @State private var selectedLocation = ""
    @State private var errorMessage: String?
    @State private var showingRole = false
    @State private var selectedPlayer: Player?
    @State private var showingLocations = false
    @State private var timeRemaining = 0
    @State private var timer: Timer?
    
    let locations = ["Airplane", "Bank", "Casino", "Circus Tent", "Corporate Party", "Day Spa", "Hospital", "Hotel", "Military Base", "Movie Studio", "Passenger Train", "Pirate Ship", "Police Station", "Restaurant", "School", "International Space Station", "Submarine", "Supermarket", "Theater", "University", "Amusement Park", "Cathedral", "Zoo", "Art Museum", "Candy Factory", "Strip Club", "Football Stadium", "Epstein Island", "Igloo", "RV", "Area 51", "OnlyFans Studio", "Weed Dispensary", "Oval Office", "Frat House", "Yacht", "Limo", "Private Jet", "Treehouse", "Ski Lodge", "Nude Beach", "Wine Cellar", "Houseboat", "7/11", "Lair of the Golden Bear", "Clout House", "Zohran Mamdani Rally", "January 6th", "Gaza", "Target", "Raising Canes", "Nobu", "Guantanamo Bay", "Oscars", "Grammys", "Mosque", "Alcatraz", "Magic City", "Vegas", "SeaWorld", "North Korea", "Apple HQ", "Israel", "Joe Rogans Studio", "Underground Bunker", "Trader Joes", "Whole Foods", "Fortnite World", "Nantucket", "Almafli Coast", "Greyhound Bus", "Mango Deck", "Drake's Mansion", "Golf Course", "Barstow, CA", "Lake Tahoe", "Manana & Juan's House", "Taco Bell", "Taco Bell Cantina", "Omakase Bar", "Library", "Mall", "Beach", "Park", "Gym", "Airport", "Post Office", "Bar", "Bakery", "Aquarium", "Haunted House", "Karaoke Lounge", "Bowling Alley", "Arcade", "Water Park", "Carnival", "Skate Park", "Concert Venue", "Flea Market", "Courtroom", "News Studio", "Fire Station", "Laboratory", "Parliament", "Factory", "Office Building", "Construction Site", "Jungle", "Volcano", "Desert Oasis", "Arctic Research Station", "Shipwreck", "Mountain Peak", "Safari", "Space Colony", "Escape Room", "Doomsday Prepper Compound", "Anime Convention", "UFO Crash Site", "Influencer's Ring Light Setup", "Time Machine", "Mermaid Cove", "Flat Earth Society HQ", "Crypto Mining Farm", "Secret Society Lodge", "Wedding Venue", "Dive Bar", "Botanical Garden", "Antique Shop", "Roller Rink", "Comic Book Store", "Ghost Town", "Lighthouse", "Observatory", "Pawn Shop", "Jazz Club", "Medieval Castle", "Hacker's Basement", "Pop-Up Shop", "Boardwalk", "Trampoline Park", "Rooftop Bar", "Pet Store", "Farmers Market", "Sushi Conveyor Belt", "Vintage Car Show", "Black Market", "Abandoned Mall", "Tattoo Parlor", "Bioluminescent Bay", "Witch's Lair", "Luxury Penthouse", "Street Food Market", "Skydiving Drop Zone", "Floating Market", "Reindeer Sled Camp", "Virtual Reality Arcade", "Underground Fight Club", "Glassblowing Studio", "Polar Bear Plunge", "Bouncy Castle", "Cat Cafe", "Moon Base", "Zombie Apocalypse Safehouse", "K-Pop Concert", "Bikini Car Wash", "Haunted Asylum", "Speakeasy", "Drag Show", "Corn Maze", "Burning Man", "Himalayan Monastery", "Bermuda Triangle", "Pawn Stars Shop", "Tesla Gigafactory", "Hobbit Village", "Coachella", "Meth Lab", "Alien Zoo", "TikTok House", "Cryotherapy Spa", "Vampire Coven", "Luxury Dojo", "Rave Cave", "Shark Cage", "Blue Lagoon", "Shibuya Crossing", "Hermes Store"]
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                    Text("SpyMuz")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { showingLocations = true }) {
                        Text("View locations")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                
                if !gameStarted {
                    setupView
                } else {
                    gameView
                }
            }
            
            if showingRole, let player = selectedPlayer {
                rolePopup(player)
            }
            
            if showingLocations {
                locationsPopup
            }
        }
        .navigationBarHidden(true)
        .onDisappear { timer?.invalidate() }
    }
    
    var setupView: some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Players (3-15)").foregroundColor(.white.opacity(0.8))
                    TextField("8", text: $playerCount)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color.white.opacity(0.08))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Spies (1-3)").foregroundColor(.white.opacity(0.8))
                    TextField("2", text: $spyCount)
                        .keyboardType(.numberPad)
                        .padding()
                        .background(Color.white.opacity(0.08))

                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                
                Toggle("Use Timer", isOn: $useTimer)
                    .foregroundColor(.white)
                
                if useTimer {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Minutes").foregroundColor(.white.opacity(0.8))
                        TextField("8", text: $timerMinutes)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color.white.opacity(0.08))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                
                if let error = errorMessage {
                    Text(error).foregroundColor(.red)
                }
                
                Button("START GAME") {
                    startGame()
                }
                .buttonStyle(PrimaryButtonStyle(color: .orange))
            }
            .padding(24)
        }
    }
    
    var gameView: some View {
        VStack {
            if timeRemaining > 0 {
                Text(String(format: "%d:%02d", timeRemaining/60, timeRemaining%60))
                    .font(.system(size: 46, weight: .bold))
                    .foregroundColor(.orange)
                    .padding(.top, 4)
            }
            
            Text("Tap to reveal role")
                .foregroundColor(.white.opacity(0.6))
                .padding(.bottom, 8)
            
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach($players) { $p in
                        Button(action: {
                            if !p.isRevealed {
                                selectedPlayer = p
                                showingRole = true
                            }
                        }) {
                            Text(p.name)
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(p.isRevealed ? Color.gray : Color.orange)
                                .cornerRadius(14)
                        }
                    }
                }
                .padding(20)
            }
        }
    }
    
    func rolePopup(_ player: Player) -> some View {
        ZStack {
            Color.black.opacity(0.8).ignoresSafeArea().onTapGesture {
                closePopup()
            }
            
            VStack(spacing: 24) {
                Text(player.isSpy ? "SPY" : player.location ?? "")
                    .font(.system(size: player.isSpy ? 60 : 34, weight: .black))
                    .foregroundColor(player.isSpy ? .orange : .white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 12)
                
                Button("Got It") { closePopup() }
                    .buttonStyle(PrimaryButtonStyle(color: .orange))
            }
            .padding(28)
            .background(Color(white: 0.12))
            .cornerRadius(20)
            .padding(.horizontal, 24)
        }
    }
    
    var locationsPopup: some View {
        ZStack {
            Color.black.opacity(0.8).ignoresSafeArea().onTapGesture {
                showingLocations = false
            }
            
            VStack {
                Text("Possible Locations")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 12)
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(locations, id: \.self) { loc in
                            Text("• \(loc)")
                                .foregroundColor(.white.opacity(0.9))
                        }
                    }
                    .padding()
                }
            }
            .frame(maxWidth: 320, maxHeight: 500)
            .background(Color(white: 0.12))
            .cornerRadius(20)
            .padding()
        }
    }
    
    func startGame() {
        guard let total = Int(playerCount), let spies = Int(spyCount),
              total >= 3, total <= 15, spies >= 1, spies <= 3, spies < total else {
            errorMessage = "Invalid input"
            return
        }
        
        if useTimer {
            guard let mins = Int(timerMinutes), mins > 0 else {
                errorMessage = "Invalid timer"
                return
            }
            timeRemaining = mins * 60
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if timeRemaining > 0 {
                    timeRemaining -= 1
                } else {
                    timer?.invalidate()
                }
            }
        }
        
        errorMessage = nil
        selectedLocation = locations.randomElement()!
        let spyIndices = Set(Array(0..<total).shuffled().prefix(spies))
        
        players = (1...total).map { i in
            Player(id: i, name: "Player \(i)", isSpy: spyIndices.contains(i-1), location: spyIndices.contains(i-1) ? nil : selectedLocation)
        }
        
        gameStarted = true
    }
    
    func closePopup() {
        if let p = selectedPlayer, let idx = players.firstIndex(where: { $0.id == p.id }) {
            players[idx].isRevealed = true
        }
        showingRole = false
        selectedPlayer = nil
    }
}

// MARK: - WHEEL OF MUZ
struct ChooserView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var playerNames: [String] = [""]
    @State private var activePlayers: [String] = []
    @State private var isSpinning = false
    @State private var highlighted: Int?
    @State private var gameStarted = false
    @State private var eliminatedPlayer: String?
    @State private var timer: Timer?
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack {
            AppBackground()
            
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)
                            .padding(12)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                }
                .padding(.horizontal, 14)
                .padding(.top, 6)
                
                Text("Wheel of Muz")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.top, 4)
                
                if !gameStarted {
                    setupView
                } else if activePlayers.count > 1 {
                    gameView
                } else {
                    winnerView
                }
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onDisappear { timer?.invalidate() }
    }
    
    var setupView: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Add Player Names")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white.opacity(0.9))
                    .padding(.top)
                
                ForEach(playerNames.indices, id: \.self) { index in
                    HStack {
                        TextField("Name \(index + 1)", text: $playerNames[index])
                            .padding()
                            .background(Color.white.opacity(0.08))
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        
                        if playerNames.count > 1 {
                            Button(action: { playerNames.remove(at: index) }) {
                                Image(systemName: "minus.circle.fill")
                                    .font(.system(size: 26))
                                    .foregroundColor(.red)
                            }
                        }
                    }
                }
                
                Button(action: { playerNames.append("") }) {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 22))
                        Text("Add Player")
                            .font(.system(size: 17, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.12))
                    .cornerRadius(12)
                }
                
                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
                
                Button("START") { startGame() }
                    .buttonStyle(PrimaryButtonStyle(color: .red))
            }
            .padding(.horizontal, 24)
        }
    }
    
    var gameView: some View {
        VStack {
            WheelViewWithNames(players: activePlayers, highlighted: highlighted)
                .frame(height: 300)
                .padding(.top, 8)
            
            if let eliminated = eliminatedPlayer {
                Text("\(eliminated) OUT!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.red)
                    .padding(.top, 8)
            }
            
            Button(isSpinning ? "SPINNING..." : "SPIN") { spin() }
                .buttonStyle(PrimaryButtonStyle(color: isSpinning ? .gray : .red))
                .disabled(isSpinning)
                .padding(.horizontal, 24)
                .padding(.top, 6)
        }
    }
    
    var winnerView: some View {
        VStack(spacing: 20) {
            Image(systemName: "crown.fill")
                .font(.system(size: 80))
                .foregroundColor(.yellow)
            Text("WINNER!")
                .font(.system(size: 32, weight: .black))
                .foregroundColor(.white)
            Text(activePlayers.first ?? "")
                .font(.system(size: 38, weight: .black))
                .foregroundColor(.red)
            Button("NEW GAME") { resetGame() }
                .buttonStyle(PrimaryButtonStyle(color: .white.opacity(0.2)))
        }
    }
    
    func startGame() {
        let names = playerNames.filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        
        guard names.count >= 2 else {
            errorMessage = "Need at least 2 players"
            return
        }
        
        activePlayers = names
        gameStarted = true
        errorMessage = nil
    }
    
    func spin() {
        isSpinning = true
        eliminatedPlayer = nil
        
        var idx = 0
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            highlighted = idx
            idx = (idx + 1) % activePlayers.count
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            timer?.invalidate()
            let selected = Int.random(in: 0..<activePlayers.count)
            highlighted = selected
            eliminatedPlayer = activePlayers[selected]
            isSpinning = false
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                activePlayers.remove(at: selected)
                highlighted = nil
                eliminatedPlayer = nil
            }
        }
    }
    
    func resetGame() {
        gameStarted = false
        playerNames = [""]
        activePlayers = []
        highlighted = nil
        eliminatedPlayer = nil
    }
}

struct WheelViewWithNames: View {
    let players: [String]
    let highlighted: Int?
    
    var body: some View {
        GeometryReader { g in
            let radius = min(g.size.width, g.size.height) * 0.4
            let center = CGPoint(x: g.size.width/2, y: g.size.height/2)
            let angle = 360.0 / Double(players.count)
            
            ZStack {
                ForEach(players.indices, id: \.self) { i in
                    Path { path in
                        path.move(to: center)
                        path.addArc(center: center, radius: radius,
                                    startAngle: .degrees(Double(i) * angle),
                                    endAngle: .degrees(Double(i+1) * angle),
                                    clockwise: false)
                        path.closeSubpath()
                    }
                    .fill(i == highlighted ? Color.red : Color.white.opacity(0.08))
                    
                    Text(players[i])
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(width: 60)
                        .position(
                            x: center.x + cos(Angle(degrees: Double(i) * angle + angle/2).radians) * radius * 0.6,
                            y: center.y + sin(Angle(degrees: Double(i) * angle + angle/2).radians) * radius * 0.6
                        )
                }
            }
        }
    }
}