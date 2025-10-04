import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mbap_assignment_part_2/models/challenge.dart';
import 'package:mbap_assignment_part_2/models/challenge_filter.dart';

class FirebaseService {
  /// Adds a challenge to the user's joined_challenges subcollection (Join Challenge action).
  /// Used when a user joins a challenge from the UI. The challenge is stored under the user's document.
  Future<void> joinChallenge(String userId, Challenge challenge) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('joined_challenges')
        .doc(challenge.id);
    await docRef.set(challenge.toMap());
  }

  /// Removes a challenge from the user's joined_challenges subcollection (Unjoin Challenge action).
  /// Called when a user leaves a challenge.
  Future<void> unjoinChallenge(String userId, String challengeId) async {
    final docRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('joined_challenges')
        .doc(challengeId);
    await docRef.delete();
  }

  /// Streams the challenges the user has joined.
  /// Used to display a live-updating list of joined challenges in the UI.
  Stream<List<Challenge>> getJoinedChallenges(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('joined_challenges')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => Challenge.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  /// Signs in the user using Google Sign-In and returns the [UserCredential].
  ///
  /// Returns null if the user cancels the sign-in or if an error occurs.
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // Start the Google sign-in process
      GoogleSignInAccount? googleUser =
          await GoogleSignIn(
            clientId:
                '584146712764-gs5ghnuen2bck2kgeeugdcpdbjeh5ed8.apps.googleusercontent.com',
          ).signIn();

      // If the user cancels the sign-in, return null
      if (googleUser == null) {
        return null;
      }

      // Obtain the authentication details from the Google user
      GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential for Firebase using the Google authentication tokens
      OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      return await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
      return null;
    }
  }

  /// Registers a new user with email and password.
  /// Returns the [UserCredential] of the newly created user.
  Future<UserCredential> register(email, password) {
    return FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Saves user data (email and username) to Firestore under the user's UID.
  Future<void> saveUserData(String uid, String email, String username) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'email': email,
      'username': username,
    });
  }

  /// Updates the username for a user in Firestore.
  Future<void> updateUsername(String uid, String newUsername) async {
    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'username': newUsername,
    });
  }

  /// Logs in a user with email and password.
  /// Returns the [UserCredential] if successful.
  Future<UserCredential> login(email, password) {
    return FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  /// Returns a stream of authentication state changes.
  /// Useful for listening to login/logout events.
  Stream<User?> getAuthUser() {
    return FirebaseAuth.instance.authStateChanges();
  }

  /// Returns the currently authenticated user, or null if not signed in.
  User? getCurrentUser() {
    return FirebaseAuth.instance.currentUser;
  }

  /// Logs out the current user from Firebase.
  Future<void> logOut() {
    return FirebaseAuth.instance.signOut();
  }

  /// Sends a password reset email to the given email address.
  Future<void> forgotPassword(email) {
    return FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  }

  /// Adds a new challenge to Firestore, including the current user's UID.
  /// Called when a user creates a new challenge from the UI.
  Future<void> addChallenge(Challenge challenge, String userId) async {
    final data = challenge.toMap();
    data['userId'] = userId;
    await FirebaseFirestore.instance.collection('challenges').add(data);
  }

  /// Streams all challenges, with optional title filter (for search functionality).
  /// Used to display all challenges or search by title in the UI.
  Stream<List<Challenge>> getChallenges({String? filter}) {
    Query query = FirebaseFirestore.instance.collection('challenges');
    if (filter != null && filter.isNotEmpty) {
      query = query
          .where('title', isGreaterThanOrEqualTo: filter)
          .where('title', isLessThanOrEqualTo: filter + '\uf8ff');
    }
    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs
              .map(
                (doc) => Challenge.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList(),
    );
  }

  /// Streams challenges for a specific user, with advanced filtering and sorting.
  /// Used for personalized challenge lists and advanced search/filter in the UI.
  /// Supports multiple filter criteria (same/different fields) and sort order.
  Stream<List<Challenge>> getUserChallenges(
    String userId, {
    ChallengeFilter? filter,
  }) {
    Query query = FirebaseFirestore.instance
        .collection('challenges')
        .where('userId', isEqualTo: userId)
        .orderBy('points', descending: true)
        .orderBy('__name__', descending: true);

    // Apply filters - Firestore limitations:
    // - Only one range query per query
    // - Filters must be applied in the right order
    if (filter != null) {
      // Title filter (equality)
      if (filter.title != null) {
        query = query.where('title', isEqualTo: filter.title);
      }

      // Code filter (equality)
      if (filter.code != null) {
        query = query.where('code', isEqualTo: filter.code);
      }

      // Points range filter - this can work with the existing orderBy
      if (filter.minPoints != null) {
        query = query.where('points', isGreaterThanOrEqualTo: filter.minPoints);
      }
      if (filter.maxPoints != null) {
        query = query.where('points', isLessThanOrEqualTo: filter.maxPoints);
      }

      // Carbon saved range filter - only one range per query allowed
      // We'll prioritize this over other ranges if multiple are specified
      if (filter.minCarbonSaved != null &&
          filter.minWasteSaved == null &&
          filter.minWaterSaved == null) {
        query = query.where(
          'carbonSaved',
          isGreaterThanOrEqualTo: filter.minCarbonSaved,
        );
        if (filter.maxCarbonSaved != null) {
          query = query.where(
            'carbonSaved',
            isLessThanOrEqualTo: filter.maxCarbonSaved,
          );
        }
      }
      // Waste saved range filter - alternative to carbon if no carbon filter
      else if (filter.minWasteSaved != null &&
          filter.minCarbonSaved == null &&
          filter.minWaterSaved == null) {
        query = query.where(
          'wasteSaved',
          isGreaterThanOrEqualTo: filter.minWasteSaved,
        );
        if (filter.maxWasteSaved != null) {
          query = query.where(
            'wasteSaved',
            isLessThanOrEqualTo: filter.maxWasteSaved,
          );
        }
      }
      // Water saved range filter - alternative to carbon and waste
      else if (filter.minWaterSaved != null &&
          filter.minCarbonSaved == null &&
          filter.minWasteSaved == null) {
        query = query.where(
          'waterSaved',
          isGreaterThanOrEqualTo: filter.minWaterSaved,
        );
        if (filter.maxWaterSaved != null) {
          query = query.where(
            'waterSaved',
            isLessThanOrEqualTo: filter.maxWaterSaved,
          );
        }
      }

      // Custom sorting - override the default points sorting
      if (filter.sortBy != null && filter.sortBy != 'points') {
        // For custom sorting, we need to rebuild the query without the default orderBy
        query = FirebaseFirestore.instance
            .collection('challenges')
            .where('userId', isEqualTo: userId);

        // Re-apply filters
        if (filter.title != null) {
          query = query.where('title', isEqualTo: filter.title);
        }
        if (filter.code != null) {
          query = query.where('code', isEqualTo: filter.code);
        }
        if (filter.minPoints != null) {
          query = query.where(
            'points',
            isGreaterThanOrEqualTo: filter.minPoints,
          );
        }
        if (filter.maxPoints != null) {
          query = query.where('points', isLessThanOrEqualTo: filter.maxPoints);
        }

        // Apply custom sorting
        query =
            filter.sortDescending
                ? query.orderBy(filter.sortBy!, descending: true)
                : query.orderBy(filter.sortBy!);
      }
    }

    return query.snapshots().map((snapshot) {
      final challenges =
          snapshot.docs
              .map(
                (doc) => Challenge.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();
      return challenges;
    });
  }

  /// Aggregation: Get sum of points, carbonSaved, wasteSaved, waterSaved for a user (with optional filter).
  /// Used for summary statistics in the UI (e.g., weekly summary, profile stats).
  /// Supports all filter criteria in ChallengeFilter.
  Future<Map<String, double>> aggregateUserChallenges(
    String userId, {
    ChallengeFilter? filter,
  }) async {
    Query query = FirebaseFirestore.instance
        .collection('challenges')
        .where('userId', isEqualTo: userId);

    // Apply filters with same limitations as getUserChallenges
    if (filter != null) {
      // Title filter (equality)
      if (filter.title != null) {
        query = query.where('title', isEqualTo: filter.title);
      }

      // Code filter (equality)
      if (filter.code != null) {
        query = query.where('code', isEqualTo: filter.code);
      }

      // Points range filter
      if (filter.minPoints != null) {
        query = query.where('points', isGreaterThanOrEqualTo: filter.minPoints);
      }
      if (filter.maxPoints != null) {
        query = query.where('points', isLessThanOrEqualTo: filter.maxPoints);
      }

      // Carbon saved range filter - only one range per query allowed
      if (filter.minCarbonSaved != null &&
          filter.minWasteSaved == null &&
          filter.minWaterSaved == null) {
        query = query.where(
          'carbonSaved',
          isGreaterThanOrEqualTo: filter.minCarbonSaved,
        );
        if (filter.maxCarbonSaved != null) {
          query = query.where(
            'carbonSaved',
            isLessThanOrEqualTo: filter.maxCarbonSaved,
          );
        }
      }
      // Waste saved range filter - alternative to carbon if no carbon filter
      else if (filter.minWasteSaved != null &&
          filter.minCarbonSaved == null &&
          filter.minWaterSaved == null) {
        query = query.where(
          'wasteSaved',
          isGreaterThanOrEqualTo: filter.minWasteSaved,
        );
        if (filter.maxWasteSaved != null) {
          query = query.where(
            'wasteSaved',
            isLessThanOrEqualTo: filter.maxWasteSaved,
          );
        }
      }
      // Water saved range filter - alternative to carbon and waste
      else if (filter.minWaterSaved != null &&
          filter.minCarbonSaved == null &&
          filter.minWasteSaved == null) {
        query = query.where(
          'waterSaved',
          isGreaterThanOrEqualTo: filter.minWaterSaved,
        );
        if (filter.maxWaterSaved != null) {
          query = query.where(
            'waterSaved',
            isLessThanOrEqualTo: filter.maxWaterSaved,
          );
        }
      }
    }

    final snapshot = await query.get();
    double totalPoints = 0;
    double totalCarbon = 0;
    double totalWaste = 0;
    double totalWater = 0;
    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;
      totalPoints += (data['points'] ?? 0).toDouble();
      totalCarbon +=
          double.tryParse(data['carbonSaved']?.toString() ?? '0') ?? 0;
      totalWaste += double.tryParse(data['wasteSaved']?.toString() ?? '0') ?? 0;
      totalWater += double.tryParse(data['waterSaved']?.toString() ?? '0') ?? 0;
    }
    return {
      'points': totalPoints,
      'carbonSaved': totalCarbon,
      'wasteSaved': totalWaste,
      'waterSaved': totalWater,
    };
  }

  /// Removes a challenge by document ID (Delete Challenge action).
  /// Used when a user deletes a challenge from the UI.
  Future<void> removeChallenge(Challenge challenge) async {
    if (challenge.id.isNotEmpty) {
      await FirebaseFirestore.instance
          .collection('challenges')
          .doc(challenge.id)
          .delete();
    } else {
      // If no id is set, try to delete by matching fields (not recommended for production)
      final query =
          await FirebaseFirestore.instance
              .collection('challenges')
              .where('title', isEqualTo: challenge.title)
              .where('code', isEqualTo: challenge.code)
              .limit(1)
              .get();
      if (query.docs.isNotEmpty) {
        await query.docs.first.reference.delete();
      }
    }
  }

  /// Updates a challenge by document ID (Edit Challenge action).
  /// Called when a user edits a challenge from the UI.
  Future<void> updateChallenge(String id, Map<String, dynamic> data) async {
    await FirebaseFirestore.instance
        .collection('challenges')
        .doc(id)
        .update(data);
  }

  /// Fetch a single challenge by its document ID.
  /// Used for viewing challenge details in the UI.
  Future<Challenge?> getChallengeById(String id) async {
    final doc =
        await FirebaseFirestore.instance.collection('challenges').doc(id).get();
    if (doc.exists) {
      return Challenge.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<Map<String, dynamic>> getChallengeStats(String userId) async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('challenges')
            .where('userId', isEqualTo: userId)
            .get();

    if (snapshot.docs.isEmpty) {
      return {'totalChallenges': 0, 'totalPoints': 0};
    }

    int totalPoints = 0;
    for (var doc in snapshot.docs) {
      totalPoints += (doc.data()['points'] as int?) ?? 0;
    }

    return {
      'totalChallenges': snapshot.docs.length,
      'totalPoints': totalPoints,
    };
  }
}
