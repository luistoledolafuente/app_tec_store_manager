import Foundation
import CoreData
import UIKit

public final class CoreDataStack {
    public static let shared = CoreDataStack()
    
    private init() {}
    
    public var persistentContainer: NSPersistentContainer {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
            fatalError("No se pudo obtener el AppDelegate.")
        }
        return appDelegate.persistentContainer
    }
    
    public var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    public func newBackgroundContext() -> NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }
    
    public func saveContext() {
        let context = viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                NSLog("Unresolved error saving context \(nserror), \(nserror.userInfo)")
            }
        }
    }
}
