//
//  AppDelegate.swift
//  TecStoreManager
//
//  Created by Tecsup on 8/06/26.
//

import UIKit
import CoreData

@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

    // MARK: - Core Data stack

    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "TecStoreManager")
        
        let storeURL = NSPersistentContainer.defaultDirectoryURL().appendingPathComponent("TecStoreManager.sqlite")
        let description = NSPersistentStoreDescription(url: storeURL)
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        container.persistentStoreDescriptions = [description]
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Si la migración falla (error 134140, 134110, 134130 o similar), destruimos físicamente la BD incompatible y la recreamos
                if error.domain == NSCocoaErrorDomain && (error.code == 134140 || error.code == 134110 || error.code == 134130 || error.code == 134504) {
                    let fileManager = FileManager.default
                    let walURL = storeURL.appendingPathExtension("wal")
                    let shmURL = storeURL.appendingPathExtension("shm")
                    
                    try? fileManager.removeItem(at: storeURL)
                    try? fileManager.removeItem(at: walURL)
                    try? fileManager.removeItem(at: shmURL)
                    
                    // Reintentamos cargar el store de nuevo de forma limpia
                    container.loadPersistentStores(completionHandler: { (storeDescription2, error2) in
                        if let error2 = error2 {
                            fatalError("Error irrecuperable de Core Data: \(error2)")
                        }
                    })
                    return
                }
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()

    // MARK: - Core Data Saving support

    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }

}

