import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/models/user_model.dart' as model;
import 'package:bestmlawi/utils/auth_header.dart';
import 'package:bestmlawi/utils/button.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Form(
          key: _formKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AuthHeader(
                            title: 'Sign Up',
                            description: 'Create an account'
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _fullNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Enter your fullname',
                                  prefixIcon: Icon(Icons.person),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your full name';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _phoneNumberController,
                                decoration: const InputDecoration(
                                  labelText: 'Enter your phone number',
                                  prefixIcon: Icon(Icons.phone),
                                ),
                                keyboardType: TextInputType.phone,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Please enter your phone number';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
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
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                  width: double.infinity,
                                  child: Button(
                                      label: "Sign Up",
                                      onPressed: () => signUpWithEmail()
                                  )
                              )
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            children: [
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal:10.0),
                                      child: Container(
                                        height:1.0,
                                        color: textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                  const Text('Sign in with Social Media'),
                                  Flexible(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal:10.0),
                                      child: Container(
                                        height:1.0,
                                        color: textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Button(
                                label: "Sign up with Google",
                                status: 'Secondry',
                                onPressed: () => signUpWithGoogle(),
                                hasIcon: true,
                                icon: FontAwesomeIcons.google,
                              ),
                              const SizedBox(height: 12),
                              Button(
                                label: "Sign up with Facebook",
                                status: 'Secondry',
                                onPressed: () => signUpWithFacebook(),
                                hasIcon: true,
                                icon: FontAwesomeIcons.facebook,
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Have an account, "),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    onPressed: () => goToSignInPage(),
                                    child: const Text("sign in now"),
                                  )
                                ],
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        )
    );
  }

  void signUpWithEmail() async {
    if (_formKey.currentState!.validate()) {
      try {
        final userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
            email: _emailController.text.trim(),
            password: _passwordController.text.trim()
        );
        model.User user = model.User(
          id: userCredential.user!.uid,
          name: _fullNameController.text.trim(),
          email: userCredential.user!.email!,
          createdAt: userCredential.user!.metadata.creationTime!,
          phoneNumber: _phoneNumberController.text.trim(),
          role: model.UserRole.client,
        );
        await FirebaseFirestore.instance.collection('users').doc(user.id).set(user.toMap());

        print(userCredential);
        const snackBar = SnackBar(content: Text('User created successfully'));
        ScaffoldMessenger.of(context).showSnackBar(snackBar);
        Navigator.pop(context);
        Navigator.pushNamed(context, '/signin');
      } on FirebaseAuthException catch (e) {
        String message = 'An error occurred';
        switch (e.code) {
          case 'invalid-email':
            message = 'Invalid email address';
            break;
          case 'email-already-in-use':
            message = 'Email already in use';
            break;
          case 'weak-password':
            message = 'Password is too weak';
            break;
          default:
            message = e.message ?? 'Sign-up failed';
        }
        _showSnackBar(message);
      } catch (e) {
        print('Error creating user: $e');
      }

    }
  }

  void signUpWithFacebook() async {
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
          // Optional: photoUrl: firebaseUser.photoURL,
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

  void signUpWithGoogle() async {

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
          //photoUrl: firebaseUser.photoURL ?? googleUser.photoUrl,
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

  void goToSignInPage() {
    Navigator.pop(context);
    Navigator.of(context).pushNamed('/signin');
  }

  void _showSnackBar(String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}