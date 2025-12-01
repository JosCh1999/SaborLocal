import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Auth state changes stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<String?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    String role = UserRole.customer,
  }) async {
    String? userId;

    try {
      // Create user in Firebase Auth
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      userId = userCredential.user!.uid;
      print('✅ Usuario creado en Auth: $userId');

      // Create user document in Firestore directly
      await _firestore.collection(Collections.users).doc(userId).set({
        'uid': userId,
        'email': email,
        'name': name,
        'phone': phone,
        'role': role,
        'createdAt': Timestamp.now(),
        'orderHistory': [],
      });

      print('✅ Usuario guardado en Firestore exitosamente');

      return userId;
    } on FirebaseAuthException catch (e) {
      print('❌ Error de autenticación: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Error general al crear cuenta: $e');

      // If user was created in Auth but Firestore failed, try to delete
      if (userId != null) {
        try {
          final user = _auth.currentUser;
          if (user != null && user.uid == userId) {
            await user.delete();
            print('🗑️ Usuario eliminado de Auth debido a error en Firestore');
          }
        } catch (deleteError) {
          print('⚠️ No se pudo eliminar usuario de Auth: $deleteError');
        }
      }

      throw 'Error al crear cuenta: $e';
    }
  }

  // Sign in with email and password
  Future<UserModel?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);

      // Get user data from Firestore
      final userDoc = await _firestore
          .collection(Collections.users)
          .doc(userCredential.user!.uid)
          .get();

      if (userDoc.exists) {
        return UserModel.fromDocument(userDoc);
      }

      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Error al iniciar sesión: $e';
    }
  }

  // Get user data
  Future<UserModel?> getUserData(String uid) async {
    try {
      final userDoc = await _firestore
          .collection(Collections.users)
          .doc(uid)
          .get();

      if (userDoc.exists) {
        return UserModel.fromDocument(userDoc);
      }

      return null;
    } catch (e) {
      throw 'Error al obtener datos del usuario: $e';
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;

      if (updates.isNotEmpty) {
        await _firestore.collection(Collections.users).doc(uid).update(updates);
      }
    } catch (e) {
      throw 'Error al actualizar perfil: $e';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'Error al enviar correo de recuperación: $e';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw 'Error al cerrar sesión: $e';
    }
  }

  // Check user role
  Future<String> getUserRole(String uid) async {
    try {
      final userDoc = await _firestore
          .collection(Collections.users)
          .doc(uid)
          .get();

      if (userDoc.exists) {
        return userDoc.data()?['role'] ?? UserRole.customer;
      }

      return UserRole.customer;
    } catch (e) {
      return UserRole.customer;
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'email-already-in-use':
        return 'Este correo ya está registrado';
      case 'invalid-email':
        return 'Correo electrónico inválido';
      case 'user-not-found':
        return 'Usuario no encontrado';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada';
      case 'too-many-requests':
        return 'Demasiados intentos. Intente más tarde';
      case 'operation-not-allowed':
        return 'Operación no permitida';
      default:
        return 'Error de autenticación: ${e.message}';
    }
  }
}
