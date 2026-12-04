//
//  ViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth

class SignInViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet var keyboardConstraint: NSLayoutConstraint!


    override func viewDidLoad() {
        super.viewDidLoad()
        keyboardConstraint.isActive = false
        registerForKeyboardNotifications()
    }

    override func keyboardWillShow(_ notification: Notification) {
        keyboardConstraint.isActive = true
    }

    override func keyboardWillHide(_ notification: Notification) {
        keyboardConstraint.isActive = false
    }

    deinit {
        unregisterForKeyboardNotifications()
    }

    @IBAction func signIn(_ sender: Any) {
        let username = usernameTextField.text ?? ""
        let password = passwordTextField.text ?? ""

        Auth.auth().signIn(withEmail: username, password: password) { [unowned self] authResult, error in
            if let error = error {
                // Mostrar error al usuario
                print(error.localizedDescription)
                return
            }

            // Navegar a la Home
            print("User signed in succesfully")
            performSegue(withIdentifier: "NavigateToHome", sender: nil)
        }
    }
}
