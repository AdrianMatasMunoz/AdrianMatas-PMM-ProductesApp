import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'providers.dart';

class SigninFormProvider extends ChangeNotifier {
  GlobalKey<FormState> formKey = new GlobalKey<FormState>();

  String email = '';
  String password = '';
  String repeatedPassword = '';
  FormErrorType signinError = FormErrorType.none;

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

  Future<bool> attemptSignin() async {
    try {
      if(password != repeatedPassword) {
        signinError = FormErrorType.credentialError;
        return false;
      }

      await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      signinError = FormErrorType.none;
    } on FirebaseAuthException catch(ex) {
      if(ex.code == "email-already-in-use") {
        signinError = FormErrorType.accountExistsError;
      } else if(ex.code == "invalid-email" || ex.code == "weak-password") {
        signinError = FormErrorType.credentialError;
      } else {
        signinError = FormErrorType.systemError;
      }
    }

    return signinError == FormErrorType.none;
  }
}
