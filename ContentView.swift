import SwiftUI
import UserNotifications

// MARK: - Константы
let phrases: [String] = [
    "Ладно, молодая леди, хватит в телефоне зависать, пора подушку обнимать, сны цветные наблюдать, а не мемы до утра листать, завтра ведь опять вставать, так что выключай экран.",
    "Слушай, молодая леди, ты уже зеваешь, а всё ещё листаешь, ложись-ка ты в кровать, сны сладкие видать, а утром встанешь, и опять всё повторять, так что марш в кровать.",
    "Молодая леди, будь добра, отложи ты телефон, он ведь не влюблён, а подушка ждёт тебя, обнимет нежно, не звеня, приснится тебе пусть покой.",
    "Ладно, молодая леди, хватит экран теребить, пора глаза закрыть, пусть приснится тебе лес, полный шорохов и чудес, а не лента новостей, что жужжит до потолстей, так что гаси свой маяк, а то тьма обидится, дай ей знак.",
    "Слушай, молодая леди, ты зеваешь, как сова, а слова твои - трава, что растёт в ночной тиши, так что рот свой прикуси, очи ясные закрой, и усни, как под горой, а не то придут кошмары, и начнут свои пожары.",
    "Молодая леди, слышишь скрип? Это не мышь, это ночи всхлип, она пришла тебя забрать, а ты всё пытаешься что-то листать, так что выключи свет, закрой глаза, пусть приснится тебе не гроза, а тихий лес и старый пень, и я на пороге, в пальто, весь день.",
    "Молодая леди, желаю тебе сна, как у реки под луной: тихого, глубокого, серебряного, чтобы звёзды шептали тебе что-то доброе, а забота не тревожила до рассвета.",
    "Мазохистка, ку привет, или леди ты хотеть, молодой красивой быть но увы расклад другой, в снах произошел некий сбой, будешь ждать ты там людей, негров и красивых фей но придет туда один восьми главы Дзензинпин будет он там говорит \"Тспахи ала хейр\"."
]

let notificationHour = 23
let notificationMinute = 30
let quarantineDays = 7

// MARK: - Хранилище истории показов
class PhraseHistory {
    static let shared = PhraseHistory()
    private let key = "lastShownDates"
    
    func load() -> [Int: Date] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let dict = try? JSONDecoder().decode([Int: Date].self, from: data) else {
            return [:]
        }
        return dict
    }
    
    func save(_ dict: [Int: Date]) {
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
    
    func pickPhrase() -> String {
        var history = load()
        let now = Date()
        let quarantineInterval: TimeInterval = Double(quarantineDays) * 24 * 60 * 60
        
        var available = phrases.indices.filter { index in
            guard let last = history[index] else { return true }
            return now.timeIntervalSince(last) >= quarantineInterval
        }
        
        if available.isEmpty {
            available = Array(phrases.indices)
        }
        
        let chosen = available.randomElement()!
        history[chosen] = now
        save(history)
        return phrases[chosen]
    }
}

// MARK: - Планировщик уведомлений
class NotificationScheduler {
    static let shared = NotificationScheduler()
    
    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, _ in
            DispatchQueue.main.async {
                completion(granted)
            }
        }
    }
    
    func scheduleNext7Days() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        
        let calendar = Calendar.current
        let now = Date()
        
        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            var components = calendar.dateComponents([.year, .month, .day], from: date)
            components.hour = notificationHour
            components.minute = notificationMinute
            
            if dayOffset == 0, let scheduledDate = calendar.date(from: components), scheduledDate <= now {
                continue
            }
            
            let phrase = PhraseHistory.shared.pickPhrase()
            
            let content = UNMutableNotificationContent()
            content.title = "Спокойной ночи 🌙"
            content.body = phrase
            content.sound = .default
            
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(
                identifier: "night-\(dayOffset)-\(UUID().uuidString)",
                content: content,
                trigger: trigger
            )
            
            center.add(request) { error in
                if let error = error {
                    print("Ошибка планирования уведомления: \(error)")
                }
            }
        }
    }
}

// MARK: - Экран приложения
struct ContentView: View {
    @State private var permissionGranted = false
    @State private var showPermissionAlert = false
    
    var body: some View {
        ZStack {
            // Градиентный фон: тёмно-синий → розовый
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.08, blue: 0.25),
                    Color(red: 0.15, green: 0.10, blue: 0.35),
                    Color(red: 0.45, green: 0.15, blue: 0.45),
                    Color(red: 0.85, green: 0.35, blue: 0.60)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            // Мягкое свечение на фоне
            RadialGradient(
                gradient: Gradient(colors: [
                    Color(red: 1.0, green: 0.6, blue: 0.8).opacity(0.35),
                    Color.clear
                ]),
                center: .bottom,
                startRadius: 20,
                endRadius: 400
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                Text("Жди 23:30, Барышня")
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                    .shadow(color: Color(red: 1.0, green: 0.5, blue: 0.8).opacity(0.7), radius: 12, x: 0, y: 0)
                
                Text("😊")
                    .font(.system(size: 90))
                    .shadow(color: Color(red: 1.0, green: 0.6, blue: 0.9).opacity(0.6), radius: 20, x: 0, y: 0)
                
                Spacer()
            }
        }
        .onAppear {
            setup()
        }
        .alert("Разрешите уведомления", isPresented: $showPermissionAlert) {
            Button("Открыть настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            Button("Позже", role: .cancel) {}
        } message: {
            Text("Чтобы получать пожелания спокойной ночи, разрешите уведомления в настройках.")
        }
    }
    
    private func setup() {
        NotificationScheduler.shared.requestPermission { granted in
            permissionGranted = granted
            
            if granted {
                NotificationScheduler.shared.scheduleNext7Days()
            } else {
                showPermissionAlert = true
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}