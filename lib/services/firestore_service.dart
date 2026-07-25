import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';
import '../models/property.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    try {
      print('Creating user document for: ${user.id}');
      await _firestore.collection('users').doc(user.id).set(user.toMap());
      print('User document created successfully');
    } catch (e) {
      print('Error creating user document: $e');
      throw 'Error creating user: $e';
    }
  }

  Future<UserModel?> getUserData(String userId) async {
    try {
      print('Fetching user data for: $userId');
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists && doc.data() != null) {
        print('User data found');
        return UserModel.fromMap(doc.data()!, doc.id);
      } else {
        print('User document does not exist');
        return null;
      }
    } catch (e) {
      print('Error fetching user data: $e');
      throw 'Error fetching user data: $e';
    }
  }

  Future<void> addProperty(Property property) async {
    await _firestore.collection('properties').add(property.toMap());
  }

  Future<List<Property>> getProperties() async {
    try {
      final querySnapshot = await _firestore
          .collection('properties')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => Property.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw 'Error fetching properties: $e';
    }
  }
}