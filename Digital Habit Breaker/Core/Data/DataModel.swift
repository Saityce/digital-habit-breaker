import CoreData

enum CoreDataModelBuilder {
    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        
        // AppUsage
        let appUsage = NSEntityDescription()
        appUsage.name = "AppUsage"
        appUsage.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        appUsage.properties = [
            makeAttribute(name: "id", type: .UUIDAttributeType, isOptional: false, isIndexed: true),
            makeAttribute(name: "appName", type: .stringAttributeType),
            makeAttribute(name: "usageTime", type: .doubleAttributeType),
            makeAttribute(name: "sessions", type: .integer16AttributeType),
            makeAttribute(name: "timestamp", type: .dateAttributeType)
        ]
        
        // MindfulPause
        let mindfulPause = NSEntityDescription()
        mindfulPause.name = "MindfulPause"
        mindfulPause.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        mindfulPause.properties = [
            makeAttribute(name: "id", type: .UUIDAttributeType, isOptional: false, isIndexed: true),
            makeAttribute(name: "triggerTime", type: .dateAttributeType),
            makeAttribute(name: "duration", type: .doubleAttributeType),
            makeAttribute(name: "completed", type: .booleanAttributeType)
        ]
        
        // UserGoals
        let userGoals = NSEntityDescription()
        userGoals.name = "UserGoals"
        userGoals.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        userGoals.properties = [
            makeAttribute(name: "id", type: .UUIDAttributeType, isOptional: false, isIndexed: true),
            makeAttribute(name: "dailyLimit", type: .doubleAttributeType),
            makeAttribute(name: "weeklyTarget", type: .doubleAttributeType),
            makeAttribute(name: "customGoal", type: .stringAttributeType, isOptional: true)
        ]
        
        // HabitPattern
        let habitPattern = NSEntityDescription()
        habitPattern.name = "HabitPattern"
        habitPattern.managedObjectClassName = NSStringFromClass(NSManagedObject.self)
        habitPattern.properties = [
            makeAttribute(name: "id", type: .UUIDAttributeType, isOptional: false, isIndexed: true),
            makeAttribute(name: "patternName", type: .stringAttributeType),
            makeAttribute(name: "successRate", type: .doubleAttributeType),
            makeAttribute(name: "lastDetected", type: .dateAttributeType)
        ]
        
        model.entities = [appUsage, mindfulPause, userGoals, habitPattern]
        return model
    }
    
    private static func makeAttribute(name: String, type: NSAttributeType, isOptional: Bool = false, isIndexed: Bool = false) -> NSAttributeDescription {
        let attr = NSAttributeDescription()
        attr.name = name
        attr.attributeType = type
        attr.isOptional = isOptional
        if isIndexed {
            attr.isIndexed = true
        }
        return attr
    }
}
