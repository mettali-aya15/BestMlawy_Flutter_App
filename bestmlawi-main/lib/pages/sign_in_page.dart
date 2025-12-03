import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/utils/button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:bestmlawi/utils/auth_header.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart' as model;



class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _formKey = GlobalKey<FormState>();
  late bool rememberMe = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AuthHeader(
                          title: 'Sign in',
                          description: 'Sign in to your account'
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Enter your email',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                  return 'Please enter a valid email address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              keyboardType: TextInputType.visiblePassword,
                              textInputAction: TextInputAction.done,
                              obscureText: true,
                              enableSuggestions: false,
                              autocorrect: false,
                              decoration: const InputDecoration(
                                labelText: 'Enter your password',
                                prefixIcon: Icon(Icons.lock),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your password';
                                }
                                if (value.length < 6) {
                                  return 'Password must be at least 6 characters long';
                                }
                                return null;
                              },
                            ),                              Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Checkbox(
                                        value: rememberMe,
                                        onChanged: onChanged
                                    ),
                                    Text('remember me',
                                      style: TextStyle(
                                          fontSize: 14
                                      ),
                                    )
                                  ],
                                ),
                                TextButton(
                                    onPressed: () => onForgotMyPasswordPressed(),
                                    child: Text(
                                      'forgot password?',
                                      style: TextStyle(
                                          fontSize: 14
                                      ),
                                    )
                                )
                              ],
                            ),
                            SizedBox(
                                width: double.infinity,
                                child: Button(
                                    label: "Sign in",
                                    onPressed: () => signInWithEmail()
                                )
                            )
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          child: Column(
                            spacing: 12,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Padding(
                                      padding:EdgeInsets.symmetric(horizontal:10.0),
                                      child:Container(
                                        height:1.0,
                                        color: textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                  Text('Sign in with Social Media'),

                                  Flexible(
                                    child: Padding(
                                      padding:EdgeInsets.symmetric(horizontal:10.0),
                                      child:Container(
                                        height:1.0,
                                        color: textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Button(
                                label: "Sign in with Google",
                                status: 'Secondry',
                                onPressed: () => signInWithGoogle(),
                                hasIcon: true,
                                icon: FontAwesomeIcons.google,
                              ),
                              Button(
                                label: "Sign in with Facebook",
                                status: 'Secondry',
                                onPressed: () => signInWithFacebook(),
                                hasIcon: true,
                                icon: FontAwesomeIcons.facebook,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Not a member, "),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () => goToSignUpPage(),
                                    child: Text("Create an account now"),
                                  )
                                ],
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        )

        )
    ;
  }



  void onChanged(bool? value) {
    setState(() {
      rememberMe = !rememberMe;
    });
  }


  void signInWithEmail() async {
    if (_formKey.currentState!.validate()) {
      print('Email: ${_emailController.text}');
      print('Password: ${_passwordController.text}');
      try {
        final userCredential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim()
        );

        print(userCredential);

        bool? isNew = userCredential.additionalUserInfo?.isNewUser;
        if (isNew == null) {
          const snackBar = SnackBar(content: Text('Error while signing in to the account'));
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        }
        else if (isNew == false) {
          const snackBar = SnackBar(content: Text('User Logged in successfully'));
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
          Navigator.pop(context);
          Navigator.pushNamed(context, '/home');
        }
        else if (isNew == true) {
          const snackBar = SnackBar(content: Text('User Logged in successfully'));
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
          Navigator.pushNamed(context, '/signupsecond');
        }
      } on FirebaseAuthException catch (e) {
        if (e.code == 'user-not-found') {
          const snackBar = SnackBar(content: Text('User with this email does not exist'));
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        } else if (e.code == 'wrong-password') {
          const snackBar = SnackBar(content: Text('Wrong cedentical'));
          ScaffoldMessenger.of(context).showSnackBar(snackBar);
        }
      } catch (e) {
        print('Error creating user: $e');
      }

    }
  }

  void goToSignUpPage() {
    Navigator.pop(context);
    Navigator.pushNamed(context, '/signup');
  }

  void signInWithFacebook() async {
    try {
      final LoginResult loginResult = await FacebookAuth.instance.login();

      if (loginResult.status != LoginStatus.success) {
        _showSnackBar('Facebook login failed. Please try again.');
        return;
      }

      final accessToken = loginResult.accessToken;
      if (accessToken == null) {
        _showSnackBar('Facebook access token is missing.');
        return;
      }

      final OAuthCredential facebookAuthCredential = FacebookAuthProvider
          .credential(accessToken.token);
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(facebookAuthCredential);

      final bool isNewUser = userCredential.additionalUserInfo?.isNewUser ??
          false;
      final User? firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        _showSnackBar('Authentication succeeded but user data is missing.');
        return;
      }


      if (isNewUser) {
        final String displayName = firebaseUser.displayName ?? 'Facebook User';
        final String email = firebaseUser.email ?? '';

        final model.User newUser = model.User(
          id: firebaseUser.uid,
          name: displayName,
          email: email,
          createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
          phoneNumber: '',
          role: model.UserRole.client,
          photoUrl: firebaseUser.photoURL,
        );

        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(newUser.id)
              .set(newUser.toMap());
        } catch (firestoreError) {
          _showSnackBar(
              'Account created, but profile save failed. Please update later.');
          print('Firestore save error (Facebook): $firestoreError');
        }
      }


      _showSnackBar(isNewUser
          ? 'Account created with Facebook!'
          : 'Signed in with Facebook!');


      if (isNewUser) {
        Navigator.pushNamed(context, '/signupsecond');
      } else {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Sign-in failed';
      switch (e.code) {
        case 'account-exists-with-different-credential':
          message = 'Email already in use with another provider.';
          break;
        case 'invalid-credential':
          message = 'Invalid Google credential.';
          break;
        case 'operation-not-allowed':
          message = 'Google sign-in is not enabled.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        default:
          message = e.message ?? 'Unknown error occurred.';
      }
      _showSnackBar(message);
    } catch (e) {
      _showSnackBar('Failed to sign in with Facebook. Please try again.');
    }
  }


  void signInWithGoogle() async {
    try {

      final GoogleSignIn googleSignIn = GoogleSignIn();
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        return;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      final bool isNewUser = userCredential.additionalUserInfo?.isNewUser ?? false;
      final User? firebaseUser = userCredential.user;

      if (isNewUser) {
        final model.User newUser = model.User(
          id: firebaseUser!.uid,
          name: firebaseUser.displayName ?? googleUser.displayName ?? 'Unknown',
          email: firebaseUser.email ?? googleUser.email ?? '',
          createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
          phoneNumber: firebaseUser.phoneNumber ?? '',
          role: model.UserRole.client,
          photoUrl: firebaseUser.photoURL ?? googleUser.photoUrl,
        );

        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(newUser.id)
              .set(newUser.toMap());
        } catch (firestoreError) {
          _showSnackBar('Profile created, but failed to save details. Please update profile later.');
          print('Firestore save error: $firestoreError');
        }
      }

      _showSnackBar(isNewUser ? 'Account created successfully!' : 'Signed in successfully!');

      if (isNewUser) {
        Navigator.pushNamed(context, '/signupsecond'); // or '/home' if no second step
      } else {
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      }
    } on FirebaseAuthException catch (e) {
      String message = 'Sign-in failed';
      switch (e.code) {
        case 'account-exists-with-different-credential':
          message = 'Email already in use with another provider.';
          break;
        case 'invalid-credential':
          message = 'Invalid Google credential.';
          break;
        case 'operation-not-allowed':
          message = 'Google sign-in is not enabled.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        default:
          message = e.message ?? 'Unknown error occurred.';
      }
      _showSnackBar(message);
    } catch (e) {
      print('Google sign-in error: $e');
      _showSnackBar('Failed to sign in with Google. Please try again.');
    }
  }

  void onForgotMyPasswordPressed() {}

  void _showSnackBar(String message) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
}
