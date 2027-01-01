import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'providers.dart';

class LoginFormProvider extends ChangeNotifier {
  GlobalKey<FormState> formKey = new GlobalKey<FormState>();

  String email = '';
  String password = '';
  FormErrorType loginError = FormErrorType.none;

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
      loginError = FormErrorType.none;
    } on FirebaseAuthException catch(ex) {
      loginError = (ex.code == "invalid-credential")
        ? FormErrorType.credentialError
        : FormErrorType.systemError;
    }

    // notifyListeners ja ho fa isLoading
    return loginError == FormErrorType.none;
  }

  Future<bool> attemptSignin() async {
    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      loginError = FormErrorType.none;
    } on FirebaseAuthException catch(ex) {
      if(ex.code == "email-already-in-use") {
        loginError = FormErrorType.accountExistsError;
      } else if(ex.code == "invalid-email" || ex.code == "weak-password") {
        loginError = FormErrorType.credentialError;
      } else {
        loginError = FormErrorType.systemError;
      }
    }

    return loginError == FormErrorType.none;
  }
}
