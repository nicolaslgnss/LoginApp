//
//  SettingsViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 04/12/2026.
//

import UIKit
import FirebaseAuth

class SettingsViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    }

    @IBAction func signOut(_ sender: Any) {
        do {
            try Auth.auth().signOut()
            goToRootViewController()
        } catch let signOutError as NSError {
            print("Error signing out: %@", signOutError)
            showAlert(
                title: "Error al cerrar sesión",
                message: signOutError.localizedDescription
            )
        }
    }

    private func goToRootViewController() {
        /*let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let rootVC = storyboard.instantiateViewController(withIdentifier: "RootViewController")

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first {
            window.rootViewController = rootVC
            window.makeKeyAndVisible()
        }*/
        
        navigationController?.navigationController?.popToRootViewController(animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alert, animated: true)
    }
}
