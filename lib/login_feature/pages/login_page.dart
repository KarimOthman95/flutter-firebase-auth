import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            FlutterLogo(size: 100),
            CustomTextFiled(
              labelText: 'Email',
              hintText: 'yourensample@example.com',
              prefixIcon: Icons.email,
            ),
            CustomTextFiled(
              labelText: 'Password',
              hintText: '*********',
              prefixIcon: Icons.lock,
              isPassword: true,
            ),
            TextButton(
              onPressed: () async {
                try {
                  await FirebaseAuth.instance
                      .signInWithEmailAndPassword(
                        email: "emailAddress",
                        password: "password",
                      );
                } on FirebaseAuthException catch (e) {
                  if (e.code == 'user-not-found') {
                        debugPrint('No user found for that email.');
                  } else if (e.code == 'wrong-password') {
                        debugPrint('Wrong password provided for that user.');
                  }
                }
              },
              child: Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomTextFiled extends StatefulWidget {
  final String labelText;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  const CustomTextFiled({
    super.key,
    required this.labelText,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
  });

  @override
  State<CustomTextFiled> createState() => _CustomTextFiledState();
}

class _CustomTextFiledState extends State<CustomTextFiled> {
  bool _isObscuredText = false;

  @override
  void initState() {
    super.initState();
    _isObscuredText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      validator: (value) {
        if (value == null) {
          return 'Email is required';
        }
        return null ;
      },
      obscureText: _isObscuredText,
      decoration: InputDecoration(
        labelText: widget.labelText,
        labelStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
        hintText: widget.hintText,
        hintStyle: TextStyle(color: Colors.grey, fontWeight: FontWeight.w300),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: const Color.fromARGB(255, 255, 0, 0)),
          borderRadius: BorderRadius.circular(8),
        ),
        prefix: Icon(widget.prefixIcon, color: Colors.grey),
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(Icons.visibility),
                onPressed: () {
                  setState(() {
                    _isObscuredText = !_isObscuredText;
                  });
                },
              )
            : null,
      ),
    );
  }
}
