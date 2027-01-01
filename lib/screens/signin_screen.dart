import 'package:flutter/material.dart';
import 'package:productes_app/ui/input_decorations.dart';
import 'package:productes_app/widgets/widgets.dart';
import 'package:provider/provider.dart';
import 'package:productes_app/providers/providers.dart';

class SigninScreen extends StatelessWidget {
  const SigninScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuthBackground(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 250),
              CardContainer(
                child: Column(
                  children: [
                    SizedBox(height: 10),
                    Text('Sign in',
                        style: Theme.of(context).textTheme.headlineMedium),
                    SizedBox(height: 30),
                    ChangeNotifierProvider(
                      create: (_) => SigninFormProvider(),
                      child: _SigninForm(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 50),
              TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, "login"),
                child: const Text(
                  'Iniciar sessió',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                ),
              ),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class _SigninForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final signinForm = Provider.of<SigninFormProvider>(context);
    return Container(
      child: Form(
        key: signinForm.formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            TextFormField(
              autocorrect: false,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecorations.authInputDecoration(
                hintText: 'john.doe@gmail.com',
                labelText: 'Correu electrònic',
                prefixIcon: Icons.alternate_email_outlined,
              ),
              onChanged: (value) => signinForm.email = value,
              validator: (value) {
                String pattern =
                    r'^(([^<>()[\]\\.,;:\s@\"]+(\.[^<>()[\]\\.,;:\s@\"]+)*)|(\".+\"))@((\[[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\])|(([a-zA-Z\-0-9]+\.)+[a-zA-Z]{2,}))$';
                RegExp regExp = new RegExp(pattern);
                return regExp.hasMatch(value!) ? null : 'No es de tipus correu';
              },
            ),
            SizedBox(height: 30),
            TextFormField(
              autocorrect: false,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecorations.authInputDecoration(
                hintText: '*****',
                labelText: 'Contrasenya',
                prefixIcon: Icons.lock_outline,
              ),
              onChanged: (value) => signinForm.password = value,
              validator: (value) {
                return (value != null && value.length >= 6)
                    ? null
                    : 'La contrasenya ha de ser de 6 caràcters';
              },
            ),
            SizedBox(height: 30),
            TextFormField(
              autocorrect: false,
              obscureText: true,
              keyboardType: TextInputType.visiblePassword,
              decoration: InputDecorations.authInputDecoration(
                hintText: '*****',
                labelText: 'Repeteix la contrasenya',
                prefixIcon: Icons.lock_outline,
              ),
              onChanged: (value) => signinForm.repeatedPassword = value,
              validator: (value) {
                return (value != null && value == signinForm.password)
                    ? null
                    : 'Repeteix la contrasenya.';
              },
            ),
            SizedBox(height: 30),
            MaterialButton(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              disabledColor: Colors.grey,
              elevation: 0,
              color: Colors.deepPurple,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 80, vertical: 15),
                child: Text(
                  signinForm.isLoading ? 'Esperi' : 'Crear compte',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              onPressed: signinForm.isLoading
                  ? null
                  : () async {
                      // Deshabilitam el teclat
                      FocusScope.of(context).unfocus();

                      if (signinForm.isValidForm()) {
                        signinForm.isLoading = true;
                        final bool success = await signinForm.attemptSignin();
                        await Future.delayed(Duration(seconds: 2));
                        signinForm.isLoading = false;
                        
                        if(success) Navigator.pushReplacementNamed(context, 'home');
                      }
                    },
            ),
            SizedBox(height: 10),
            if(signinForm.signinError != FormErrorType.none)
              Text(
                (signinForm.signinError == FormErrorType.accountExistsError) ?
                "El compte ja existeix." : 
                (signinForm.signinError == FormErrorType.credentialError) ? 
                "Les dades no son valides."
                : "Hi ha hagut un error per part del servidor.",
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold
                ),
              )
          ],
        ),
      ),
    );
  }
}
