//
//  ViewController.swift
//  LoginApp
//
//  Created by Turno Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth
import GoogleSignIn
import FirebaseCore

class SignInViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet var keyboardConstraint: NSLayoutConstraint!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        keyboardConstraint.isActive = false
        registerForKeyboardNotifications()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if Auth.auth().currentUser != nil {
            navigateToHome()
        }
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
        let username = usernameTextField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordTextField.text ?? ""
        
        guard !username.isEmpty, !password.isEmpty else {
            print("Introduce un correo y una contraseña")
            return
        }
        
        Auth.auth().signIn(withEmail: username, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    // Mostrar error al usuario
                    print(error.localizedDescription)
                    return
                }
                
                // Navegar a la Home
                print("User signed in succesfully")
                self.navigateToHome()
            }
        }
    }
    
    @IBAction func signInWithGoogle(_ sender: Any) {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        
        // Create Google Sign In configuration object.
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        // Start the sign in flow!
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                // Mostrar error al usuario
                print(error.localizedDescription)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString else {
                return
            }
            
            let accessToken = user.accessToken.tokenString
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: accessToken)
            
            self.signIn(with: credential)
        }
    }
    
    func signIn(with credential: AuthCredential) {
        Auth.auth().signIn(with: credential) { [weak self] result, error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    // Mostrar error al usuario
                    print(error.localizedDescription)
                    return
                }
                
                // Navegar a la Home
                print("User signed in succesfully")
                self.navigateToHome()
            }
        }
    }
    
    func navigateToHome() {
        performSegue(withIdentifier: "NavigateToHome", sender: nil)
    }
}
