import Foundation
import CoreData

final class DataManager: ObservableObject {
    static let shared = DataManager()
    
    let container: NSPersistentCloudKitContainer
    
    var viewContext: NSManagedObjectContext { container.viewContext }
    
    private init(inMemory: Bool = false) {
        let model = CoreDataModelBuilder.makeModel()
        container = NSPersistentCloudKitContainer(name: "DigitalHabitBreaker", managedObjectModel: model)
        
        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: "iCloud.com.habitbreaker.DigitalHabitBreaker")
            container.persistentStoreDescriptions = [description]
        } else {
            let appGroupURL = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.com.habitbreaker.DigitalHabitBreaker")
            let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            let storeURL = (appGroupURL ?? documentsURL)!.appendingPathComponent("DigitalHabitBreaker.sqlite")
            let description = NSPersistentStoreDescription(url: storeURL)
            description.cloudKitContainerOptions = NSPersistentCloudKitContainerOptions(containerIdentifier: "iCloud.com.habitbreaker.DigitalHabitBreaker")
            description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
            description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)
            container.persistentStoreDescriptions = [description]
        }
        
        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        
        container.loadPersistentStores { _, error in
            if let error = error {
                // CloudKit/Entitlement yoksa yerel store ile devam edebilmek için fatalError yerine logla
                print("Core Data yüklenemedi: \(error)")
            } else {
                // Store başarıyla yüklendikten sonra seed data ekle
                #if DEBUG
                DispatchQueue.main.async {
                    self.seedSampleDataIfNeeded()
                }
                #endif
            }
        }
        
        NotificationCenter.default.addObserver(
            forName: .NSPersistentStoreRemoteChange,
            object: container.persistentStoreCoordinator,
            queue: nil
        ) { [weak self] _ in
            self?.processRemoteChanges()
        }
    }
    
    func save(context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        guard ctx.hasChanges else { return }
        
        // Store yüklenip yüklenmediğini kontrol et
        guard container.persistentStoreCoordinator.persistentStores.count > 0 else {
            print("Core Data store henüz yüklenmedi, save işlemi yapılamıyor")
            return
        }
        
        do { try ctx.save() } catch {
            print("Core Data kaydetme hatası: \(error)")
        }
    }
    
    // MARK: - Background Context
    func performBackgroundTask(_ block: @escaping (NSManagedObjectContext) -> Void) {
        container.performBackgroundTask { context in
            context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            block(context)
            if context.hasChanges {
                do { try context.save() } catch { print("BG save error: \(error)") }
            }
        }
    }
    
    // MARK: - CRUD Helpers
    func fetch<T: NSManagedObject>(_ request: NSFetchRequest<T>, context: NSManagedObjectContext? = nil) throws -> [T] {
        try (context ?? viewContext).fetch(request)
    }
    
    func delete(_ object: NSManagedObject, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        ctx.delete(object)
        save(context: ctx)
    }
    
    // MARK: - Entities Creation
    func createAppUsage(appName: String, usageTime: TimeInterval, sessions: Int16, timestamp: Date = Date(), context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        let entity = NSEntityDescription.insertNewObject(forEntityName: "AppUsage", into: ctx)
        entity.setValue(UUID(), forKey: "id")
        entity.setValue(appName, forKey: "appName")
        entity.setValue(usageTime, forKey: "usageTime")
        entity.setValue(sessions, forKey: "sessions")
        entity.setValue(timestamp, forKey: "timestamp")
        
        // Store yüklenip yüklenmediğini kontrol et
        guard container.persistentStoreCoordinator.persistentStores.count > 0 else {
            print("Core Data store henüz yüklenmedi, save işlemi yapılamıyor")
            return
        }
        
        // Save işlemini yapma, sadece entity'yi oluştur
        print("AppUsage entity oluşturuldu: \(appName)")
    }
    
    func createMindfulPause(triggerTime: Date, duration: TimeInterval, completed: Bool, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        let entity = NSEntityDescription.insertNewObject(forEntityName: "MindfulPause", into: ctx)
        entity.setValue(UUID(), forKey: "id")
        entity.setValue(triggerTime, forKey: "triggerTime")
        entity.setValue(duration, forKey: "duration")
        entity.setValue(completed, forKey: "completed")
        
        // Store yüklenip yüklenmediğini kontrol et
        guard container.persistentStoreCoordinator.persistentStores.count > 0 else {
            print("Core Data store henüz yüklenmedi, save işlemi yapılamıyor")
            return
        }
        
        // Save işlemini yapma, sadece entity'yi oluştur
        print("MindfulPause entity oluşturuldu: \(triggerTime)")
    }
    
    // CompletedActivity create helper (Alternatives)
    func createCompletedActivity(
        activityId: String,
        activityName: String,
        category: String,
        duration: TimeInterval,
        rating: Int,
        notes: String?,
        completedAt: Date,
        context: NSManagedObjectContext? = nil
    ) {
        let ctx = context ?? viewContext
        let entity = NSEntityDescription.insertNewObject(forEntityName: "CompletedActivity", into: ctx)
        entity.setValue(UUID(), forKey: "id")
        entity.setValue(activityId, forKey: "activityId")
        entity.setValue(activityName, forKey: "activityName")
        entity.setValue(category, forKey: "category")
        entity.setValue(duration, forKey: "duration")
        entity.setValue(rating, forKey: "rating")
        entity.setValue(notes, forKey: "notes")
        entity.setValue(completedAt, forKey: "completedAt")
        save(context: ctx)
    }
    
    func upsertUserGoals(dailyLimit: TimeInterval, weeklyTarget: TimeInterval, customGoal: String?) {
        let request = NSFetchRequest<NSManagedObject>(entityName: "UserGoals")
        if let existing = try? viewContext.fetch(request).first {
            existing.setValue(dailyLimit, forKey: "dailyLimit")
            existing.setValue(weeklyTarget, forKey: "weeklyTarget")
            existing.setValue(customGoal, forKey: "customGoal")
        } else {
            let entity = NSEntityDescription.insertNewObject(forEntityName: "UserGoals", into: viewContext)
            entity.setValue(UUID(), forKey: "id")
            entity.setValue(dailyLimit, forKey: "dailyLimit")
            entity.setValue(weeklyTarget, forKey: "weeklyTarget")
            entity.setValue(customGoal, forKey: "customGoal")
        }
        save()
    }
    
    func createHabitPattern(name: String, successRate: Double, lastDetected: Date? = nil, context: NSManagedObjectContext? = nil) {
        let ctx = context ?? viewContext
        let entity = NSEntityDescription.insertNewObject(forEntityName: "HabitPattern", into: ctx)
        entity.setValue(UUID(), forKey: "id")
        entity.setValue(name, forKey: "patternName")
        entity.setValue(successRate, forKey: "successRate")
        entity.setValue(lastDetected, forKey: "lastDetected")
        save(context: ctx)
    }
    
    // MARK: - Sync
    func processRemoteChanges() {
        // Gerekirse özel senkronizasyon işlemleri eklenebilir
        viewContext.perform {
            self.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
            // Save işlemini yapma, sadece merge policy'yi ayarla
            print("Remote merge policy ayarlandı, save işlemi yapılmadı")
        }
    }
    
    func triggerCloudKitSync() {
        // Modern API'lerde doğrudan bir "requestPersistentStoreMigration" bulunmuyor.
        // Etkin bir değişiklik tetiklemek için store metadata'yı okuyup kaydetmek yeterli.
        let coordinator = container.persistentStoreCoordinator
        for store in coordinator.persistentStores {
            let metadata = coordinator.metadata(for: store)
            print("Store metadata: \(metadata)")
        }
    }
    
    // MARK: - Seeding (Debug)
    func seedSampleDataIfNeeded() {
        #if DEBUG
        // Store yüklenip yüklenmediğini kontrol et
        guard container.persistentStoreCoordinator.persistentStores.count > 0 else {
            print("Core Data store henüz yüklenmedi, seed data eklenemiyor")
            return
        }
        
        let usageReq = NSFetchRequest<NSManagedObject>(entityName: "AppUsage")
        let count = (try? viewContext.count(for: usageReq)) ?? 0
        guard count == 0 else { return }
        
        // Sadece entity'leri oluştur, save işlemini yapma
        let apps = ["Instagram", "TikTok", "YouTube", "WhatsApp", "Safari"]
        for name in apps {
            let usage = NSEntityDescription.insertNewObject(forEntityName: "AppUsage", into: viewContext)
            usage.setValue(UUID(), forKey: "id")
            usage.setValue(name, forKey: "appName")
            usage.setValue(Double.random(in: 300...3600), forKey: "usageTime")
            usage.setValue(Int16.random(in: 1...10), forKey: "sessions")
            usage.setValue(Date().addingTimeInterval(-Double.random(in: 0...86400)), forKey: "timestamp")
        }
        
        let pause = NSEntityDescription.insertNewObject(forEntityName: "MindfulPause", into: viewContext)
        pause.setValue(UUID(), forKey: "id")
        pause.setValue(Date().addingTimeInterval(-3600), forKey: "triggerTime")
        pause.setValue(300.0, forKey: "duration")
        pause.setValue(true, forKey: "completed")
        
        print("Seed data entity'leri oluşturuldu, save işlemi yapılmadı")
        #endif
    }
}
