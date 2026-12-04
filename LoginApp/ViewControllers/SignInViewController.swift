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
        // Do any additional setup after loading the view
        
        if Auth.auth().currentUser != nil {
            navigateToHome()
        }
        
        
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
            navigateToHome()
        }
    }
    
    @IBAction func signInWithGoogle(_ sender: Any) {
        guard let clientID = FirebaseApp.app()?.options.clientID else { return }
        
        // Create Google Sign In configuration object.
        let config = GIDConfiguration(clientID: clientID)
        GIDSignIn.sharedInstance.configuration = config
        
        // Start the sign in flow!
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { result, error in
            if let error = error {
                // Mostrar error al usuario
                print(error.localizedDescription)
                return
            }
            
            guard let user = result?.user,
                  let idToken = user.idToken?.tokenString
                    else {
                return
            }
            
            let credential = GoogleAuthProvider.credential(withIDToken: idToken,
                                                           accessToken: user.accessToken.tokenString)
            
            self.signIn(with: credential)
        }
    }
    
    func signIn(with credential: AuthCredential) {
        Auth.auth().signIn(with: credential) { [unowned self] result, error in
            if let error = error {
                // Mostrar error al usuario
                print(error.localizedDescription)
                return
            }
            
            // Navegar a la Home
            print("User signed in succesfully")
            navigateToHome()
        }
    }
    
    func navigateToHome() {
        performSegue(withIdentifier: "NavigateToHome", sender: nil)
    }
}
