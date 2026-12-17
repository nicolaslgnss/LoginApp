//
//  TaskListViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 09/12/2026.
//

import FirebaseFirestore
import UIKit
import FirebaseAuth

class TaskListViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    
    @IBOutlet weak var tableView: UITableView!
    
    var items: [ToDo] = []
    
    var listener: ListenerRegistration? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        tableView.dataSource = self
        tableView.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        fetchData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        listener?.remove()
        listener = nil
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Task Cell", for: indexPath) as! TaskViewCell
        let item = items[indexPath.row]
        cell.configure(with: item)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        var item = items[indexPath.row]
        checkTask(task: item)
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let item = UIContextualAction(style: .destructive, title: "Delete") { (contextualAction, view, boolValue) in
            let item = self.items[indexPath.row]
            self.deleteTask(task: item)
        }
        item.image = UIImage(systemName: "trash.fill")
        
        let swipeActions = UISwipeActionsConfiguration(actions: [item])
        
        return swipeActions
    }
    
    @IBAction func addTaskMenuClicked(_ sender: Any) {
        let alertController = UIAlertController(title: "New Task", message: "What should be done?", preferredStyle: .alert)
        
        alertController.addTextField()
        
        let submitAction = UIAlertAction(title: "Create", style: .default) { [unowned alertController, weak self] _ in
            let taskTitle = alertController.textFields![0].text ?? ""
            // Save the task
            self?.createTask(title: taskTitle)
        }
        
        alertController.addAction(submitAction)
        
        present(alertController, animated: true)
    }
    
    func createTask(title: String) {
        let db = Firestore.firestore()
        let userId = Auth.auth().currentUser!.uid
        do {
            let docRef = db.collection("ToDos").document()
            
            let task = ToDo(id: docRef.documentID, title: title, done: false,userId:userId)
            try docRef.setData(from:task)
        } catch let error {
            print("Error writing to do to Firestore: \(error)")
        }
    }
    
    func checkTask(task:ToDo) {
        let db = Firestore.firestore()
        
        var task = task
        task.done = !task.done
        
        do {
            try  db.collection("ToDos").document(task.id).setData(from:task)
            print("Document successfully written!")
        } catch {
            print("Error writing document: \(error)")
        }
    }
    
    func deleteTask(task: ToDo) {
        let db = Firestore.firestore()
        
        Task {
            do {
                try await db.collection("ToDos").document(task.id).delete()
                print("Document successfully removed!")
            } catch {
                print("Error removing document:\(error)")
            }
        }
    }
    
    func fetchData() {
        guard let userId = Auth.auth().currentUser?.uid else {
            self.items = []
            self.tableView.reloadData()
            return
        }
        
        listener?.remove()
        
        let db = Firestore.firestore()
        let snapshotListener = db.collection("ToDos")
            .whereField("userId", isEqualTo: userId)
            .addSnapshotListener { [weak self] querySnapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Error fetching documents: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else { return }
                
                var fetchedItems: [ToDo] = []
                for document in documents {
                    do {
                        let item = try document.data(as: ToDo.self)
                        fetchedItems.append(item)
                    } catch {
                        print("Error decoding document \(document.documentID): \(error)")
                    }
                }
                
                DispatchQueue.main.async {
                    self.items = fetchedItems
                    self.tableView.reloadData()
                }
            }
        
        listener = snapshotListener
    }
}
