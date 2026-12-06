import Foundation

struct AlternativeActivityDatabase {
    static let allActivities: [AlternativeActivity] = [
        // Quick Activities (2-5 minutes)
        AlternativeActivity(
            id: "quick_1",
            name: "Nefes Egzersizi",
            description: "Derin nefes alıp vererek sakinleşin",
            category: .quick,
            estimatedDuration: 120,
            difficulty: .easy,
            tags: ["nefes", "sakinlik", "meditasyon"],
            averageRating: 4.5,
            totalRatings: 12
        ),
        
        AlternativeActivity(
            id: "quick_2",
            name: "Göz Egzersizi",
            description: "20 saniye uzaklara bakarak gözlerinizi dinlendirin",
            category: .quick,
            estimatedDuration: 60,
            difficulty: .easy,
            tags: ["göz sağlığı", "dinlenme"],
            averageRating: 4.2,
            totalRatings: 8
        ),
        
        AlternativeActivity(
            id: "quick_3",
            name: "Hızlı Stretching",
            description: "Boyun ve omuz kaslarınızı esnetin",
            category: .quick,
            estimatedDuration: 180,
            difficulty: .easy,
            tags: ["esneme", "kas", "rahatlama"],
            averageRating: 4.0,
            totalRatings: 15
        ),
        
        AlternativeActivity(
            id: "quick_4",
            name: "Su İçme Molası",
            description: "Bir bardak su için ve vücudunuzu dinlendirin",
            category: .quick,
            estimatedDuration: 60,
            difficulty: .easy,
            tags: ["hidrasyon", "sağlık"],
            averageRating: 4.8,
            totalRatings: 20
        ),
        
        AlternativeActivity(
            id: "quick_5",
            name: "Mikro Meditasyon",
            description: "2 dakika sessizce oturup zihninizi temizleyin",
            category: .quick,
            estimatedDuration: 120,
            difficulty: .medium,
            tags: ["meditasyon", "zihin", "sakinlik"],
            averageRating: 4.3,
            totalRatings: 18
        ),
        
        // Longer Activities (15-30 minutes)
        AlternativeActivity(
            id: "longer_1",
            name: "Yoga Seansı",
            description: "Temel yoga pozları ile vücudunuzu esnetin",
            category: .longer,
            estimatedDuration: 1800,
            difficulty: .medium,
            tags: ["yoga", "esneme", "denge"],
            averageRating: 4.6,
            totalRatings: 25
        ),
        
        AlternativeActivity(
            id: "longer_2",
            name: "Yürüyüş",
            description: "Dışarıda veya evde tempolu yürüyüş yapın",
            category: .longer,
            estimatedDuration: 2400,
            difficulty: .easy,
            tags: ["kardiyo", "fiziksel", "enerji"],
            averageRating: 4.4,
            totalRatings: 30
        ),
        
        AlternativeActivity(
            id: "longer_3",
            name: "Kitap Okuma",
            description: "Favori kitabınızdan birkaç sayfa okuyun",
            category: .longer,
            estimatedDuration: 1800,
            difficulty: .easy,
            tags: ["okuma", "bilgi", "eğlence"],
            averageRating: 4.7,
            totalRatings: 22
        ),
        
        AlternativeActivity(
            id: "longer_4",
            name: "Müzik Dinleme",
            description: "Favori şarkılarınızı dinleyin ve dans edin",
            category: .longer,
            estimatedDuration: 1500,
            difficulty: .easy,
            tags: ["müzik", "eğlence", "hareket"],
            averageRating: 4.5,
            totalRatings: 28
        ),
        
        AlternativeActivity(
            id: "longer_5",
            name: "Puzzle Çözme",
            description: "Zeka oyunu veya bulmaca çözün",
            category: .longer,
            estimatedDuration: 2000,
            difficulty: .medium,
            tags: ["zeka", "odaklanma", "eğlence"],
            averageRating: 4.1,
            totalRatings: 16
        ),
        
        // Morning Activities
        AlternativeActivity(
            id: "morning_1",
            name: "Sabah Ritüeli",
            description: "Güne başlarken ilk 30 dakika ekran kullanmayın",
            category: .morning,
            estimatedDuration: 1800,
            difficulty: .hard,
            tags: ["sabah", "ritüel", "disiplin"],
            averageRating: 4.2,
            totalRatings: 14
        ),
        
        AlternativeActivity(
            id: "morning_2",
            name: "Kahvaltı Hazırlama",
            description: "Sağlıklı bir kahvaltı hazırlayın",
            category: .morning,
            estimatedDuration: 1200,
            difficulty: .easy,
            tags: ["yemek", "sağlık", "sabah"],
            averageRating: 4.4,
            totalRatings: 19
        ),
        
        AlternativeActivity(
            id: "morning_3",
            name: "Günlük Planlama",
            description: "Gününüzü planlayın ve hedeflerinizi belirleyin",
            category: .morning,
            estimatedDuration: 600,
            difficulty: .medium,
            tags: ["planlama", "organizasyon", "hedef"],
            averageRating: 4.6,
            totalRatings: 21
        ),
        
        // Evening Activities
        AlternativeActivity(
            id: "evening_1",
            name: "Günlük Değerlendirme",
            description: "Gününüzü değerlendirin ve yarın için notlar alın",
            category: .evening,
            estimatedDuration: 900,
            difficulty: .medium,
            tags: ["değerlendirme", "refleksiyon", "planlama"],
            averageRating: 4.3,
            totalRatings: 17
        ),
        
        AlternativeActivity(
            id: "evening_2",
            name: "Rahatlatıcı Müzik",
            description: "Sakinleştirici müzik dinleyin",
            category: .evening,
            estimatedDuration: 1200,
            difficulty: .easy,
            tags: ["müzik", "rahatlama", "sakinlik"],
            averageRating: 4.5,
            totalRatings: 23
        ),
        
        AlternativeActivity(
            id: "evening_3",
            name: "Hafif Okuma",
            description: "Yatmadan önce hafif bir kitap okuyun",
            category: .evening,
            estimatedDuration: 1500,
            difficulty: .easy,
            tags: ["okuma", "rahatlama", "uyku"],
            averageRating: 4.4,
            totalRatings: 26
        ),
        
        // Physical Activities
        AlternativeActivity(
            id: "physical_1",
            name: "Ev Egzersizi",
            description: "Basit ev egzersizleri yapın",
            category: .physical,
            estimatedDuration: 1800,
            difficulty: .medium,
            tags: ["egzersiz", "fiziksel", "sağlık"],
            averageRating: 4.3,
            totalRatings: 29
        ),
        
        AlternativeActivity(
            id: "physical_2",
            name: "Dans",
            description: "Favori müziğinizle dans edin",
            category: .physical,
            estimatedDuration: 1200,
            difficulty: .easy,
            tags: ["dans", "hareket", "eğlence"],
            averageRating: 4.6,
            totalRatings: 31
        ),
        
        AlternativeActivity(
            id: "physical_3",
            name: "Merdiven Çıkma",
            description: "Merdivenleri tempolu bir şekilde çıkın",
            category: .physical,
            estimatedDuration: 600,
            difficulty: .medium,
            tags: ["kardiyo", "güç", "dayanıklılık"],
            averageRating: 4.1,
            totalRatings: 13
        ),
        
        // Mindfulness Activities
        AlternativeActivity(
            id: "mindfulness_1",
            name: "Mindful Yürüyüş",
            description: "Çevrenizi fark ederek yürüyün",
            category: .mindfulness,
            estimatedDuration: 1500,
            difficulty: .medium,
            tags: ["mindfulness", "yürüyüş", "farkındalık"],
            averageRating: 4.4,
            totalRatings: 20
        ),
        
        AlternativeActivity(
            id: "mindfulness_2",
            name: "Günlük Şükran",
            description: "Gününüzde minnettar olduğunuz şeyleri yazın",
            category: .mindfulness,
            estimatedDuration: 600,
            difficulty: .easy,
            tags: ["şükran", "pozitiflik", "refleksiyon"],
            averageRating: 4.7,
            totalRatings: 24
        ),
        
        AlternativeActivity(
            id: "mindfulness_3",
            name: "Vücut Taraması",
            description: "Vücudunuzun her bölümünü fark edin",
            category: .mindfulness,
            estimatedDuration: 900,
            difficulty: .medium,
            tags: ["vücut farkındalığı", "meditasyon", "rahatlama"],
            averageRating: 4.2,
            totalRatings: 18
        ),
        
        // Social Activities
        AlternativeActivity(
            id: "social_1",
            name: "Arkadaş Arama",
            description: "Uzun zamandır görüşmediğiniz bir arkadaşınızı arayın",
            category: .social,
            estimatedDuration: 1800,
            difficulty: .easy,
            tags: ["sosyal", "iletişim", "arkadaşlık"],
            averageRating: 4.8,
            totalRatings: 27
        ),
        
        AlternativeActivity(
            id: "social_2",
            name: "Aile Zamanı",
            description: "Ailenizle kaliteli zaman geçirin",
            category: .social,
            estimatedDuration: 2400,
            difficulty: .easy,
            tags: ["aile", "sosyal", "bağ"],
            averageRating: 4.9,
            totalRatings: 35
        ),
        
        AlternativeActivity(
            id: "social_3",
            name: "Grup Egzersizi",
            description: "Arkadaşlarınızla birlikte egzersiz yapın",
            category: .social,
            estimatedDuration: 2700,
            difficulty: .medium,
            tags: ["sosyal", "egzersiz", "motivasyon"],
            averageRating: 4.5,
            totalRatings: 22
        ),
        
        // Creative Activities
        AlternativeActivity(
            id: "creative_1",
            name: "Çizim",
            description: "Basit çizimler yapın veya boyama yapın",
            category: .creative,
            estimatedDuration: 1800,
            difficulty: .medium,
            tags: ["sanat", "yaratıcılık", "eğlence"],
            averageRating: 4.3,
            totalRatings: 19
        ),
        
        AlternativeActivity(
            id: "creative_2",
            name: "Yazı Yazma",
            description: "Günlük tutun veya kısa bir hikaye yazın",
            category: .creative,
            estimatedDuration: 1500,
            difficulty: .medium,
            tags: ["yazı", "yaratıcılık", "ifade"],
            averageRating: 4.4,
            totalRatings: 16
        ),
        
        AlternativeActivity(
            id: "creative_3",
            name: "Fotoğraf Çekme",
            description: "Çevrenizde ilginç şeylerin fotoğrafını çekin",
            category: .creative,
            estimatedDuration: 1200,
            difficulty: .easy,
            tags: ["fotoğraf", "yaratıcılık", "keşif"],
            averageRating: 4.2,
            totalRatings: 14
        )
    ]
    
    static func getActivities(for category: ActivityCategory) -> [AlternativeActivity] {
        return allActivities.filter { $0.category == category }
    }
    
    static func getRandomActivity(for category: ActivityCategory) -> AlternativeActivity? {
        let categoryActivities = getActivities(for: category)
        return categoryActivities.randomElement()
    }
    
    static func getRandomActivity() -> AlternativeActivity? {
        return allActivities.randomElement()
    }
    
    static func searchActivities(query: String) -> [AlternativeActivity] {
        let lowercasedQuery = query.lowercased()
        return allActivities.filter { activity in
            activity.name.lowercased().contains(lowercasedQuery) ||
            activity.description.lowercased().contains(lowercasedQuery) ||
            activity.tags.contains { $0.lowercased().contains(lowercasedQuery) }
        }
    }
}
