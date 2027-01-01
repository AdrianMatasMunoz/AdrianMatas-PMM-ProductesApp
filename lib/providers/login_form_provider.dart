import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum LoginErrorType {
  none,
  credentialError,
  systemError
}

class LoginFormProvider extends ChangeNotifier {
  GlobalKey<FormState> formKey = new GlobalKey<FormState>();

  String email = '';
  String password = '';
  LoginErrorType loginError = LoginErrorType.none;

  bool _isLoading = false;
  bool get isLoading => _isLoading;
  set isLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  bool isValidForm() {
    print('Valor del formulari: ${formKey.currentState?.validate()}');
    print('$email - $password');
    return formKey.currentState?.validate() ?? false;
  }

  Future<bool> attemptLogin() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
      loginError = LoginErrorType.none;
    } on FirebaseAuthException catch(ex) {
      loginError = (ex.code == "invalid-credential")
        ? LoginErrorType.credentialError
        : LoginErrorType.systemError;
    }

    // notifyListeners ja ho fa isLoading
    return loginError == LoginErrorType.none;
  }
}
