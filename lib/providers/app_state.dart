import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/app_models.dart';
import '../services/learning_repository.dart';
import '../services/cloudinary_service.dart';

class AppState extends ChangeNotifier {
  static const double passAccuracy = 0.9;
  AppState(this._repository) {
    _leaderboard = _repository.leaderboard();
    _badgeCatalog = _repository.badgesFor(const AppUser(
      uid: 'demo',
      name: 'Demo',
      studentClass: StudentClass.see,
      subjects: [],
      xp: 0,
      streak: 0,
      level: 1,
      weakTopics: [],
      badges: [],
      provider: 'demo',
    ));
    _badges = _badgeCatalog;
    _challenges = _repository.challenges();
    _listenToAuth();
  }

  final LearningRepository _repository;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Random _random = Random();
  StreamSubscription<User?>? _authSub;

  AppUser? _user;
  List<SubjectProgress> _subjects = [];
  List<BadgeItem> _badges = [];
  List<BadgeItem> _badgeCatalog = [];
  List<LeaderboardEntry> _leaderboard = [];
  List<ChallengeCard> _challenges = [];
  final List<double> _recentSessionAccuracy = [];
  StudentClass _onboardingClass = StudentClass.see;
  String? _activeSubjectId;
  String? _activeLevelId;
  bool _hasSeenIntro = false;
  bool _hasChosenEntry = false;
  bool _wantsSignup = true;
  bool _isTeacher = false;

  bool get isAuthenticated => _user != null;
  bool get isReady => _leaderboard.isNotEmpty;
  bool get hasSeenIntro => _hasSeenIntro;
  bool get hasChosenEntry => _hasChosenEntry;
  bool get wantsSignup => _wantsSignup;
  bool get isTeacher => _isTeacher;
  AppUser? get user => _user;
  List<SubjectProgress> get subjects => List.unmodifiable(_subjects);
  List<BadgeItem> get badges => List.unmodifiable(_badges);
  List<BadgeItem> get badgeCatalog => List.unmodifiable(_badgeCatalog);
  List<LeaderboardEntry> get leaderboard => List.unmodifiable(_leaderboard);
  List<ChallengeCard> get challenges => List.unmodifiable(_challenges);
  List<double> get recentSessionAccuracy => List.unmodifiable(_recentSessionAccuracy);
  String? get activeSubjectId => _activeSubjectId;
  String? get activeLevelId => _activeLevelId;
  LearningRepository getRepository() => _repository;

  SubjectProgress? subjectById(String id) {
    for (final subject in _subjects) {
      if (subject.id == id) return subject;
    }
    return null;
  }

  List<QuizLevel> levelsFor(String subjectId) => _repository.levelsFor(subjectId);

  List<QuizLevel> currentLevels(String subjectId) {
    return _cachedLevels[subjectId] ?? levelsFor(subjectId);
  }

  void setOnboardingClassFromLabel(String label) {
    _onboardingClass = _classFromLabel(label);
  }

  Future<List<QuestionItem>> questionsFor({required String subjectId, required String levelId, required String topicId}) {
    return _repository.questionsFor(
      subjectId: subjectId,
      levelId: levelId,
      topicId: _normalizeTopicId(topicId),
    );
  }

  static String _normalizeTopicId(String raw) {
    final lower = raw.trim().toLowerCase();
    final slug = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return slug.replaceAll(RegExp(r'^-+|-+$'), '');
  }

  void signInDemo({
    required String name,
    required StudentClass studentClass,
    required List<String> selectedSubjects,
    String provider = 'Email',
  }) {
    final demoSubjects = _repository.subjectsFor(studentClass).where((subject) {
      return selectedSubjects.contains(subject.id);
    }).toList();

    _subjects = demoSubjects;
    _user = AppUser(
      uid: 'demo-${studentClass.shortLabel.toLowerCase()}-$name',
      name: name,
      studentClass: studentClass,
      subjects: selectedSubjects,
      xp: 840,
      streak: 6,
      level: 3,
      weakTopics: demoSubjects.take(2).expand((subject) => subject.focusTopics.take(1)).toList(),
      badges: const ['Math Master', '7-Day Streak'],
      provider: provider,
    );
    _badgeCatalog = _repository.badgesFor(_user!);
    _badges = _badgeCatalog;
    _refreshBadges();
    _activeSubjectId = demoSubjects.isNotEmpty ? demoSubjects.first.id : null;
    _activeLevelId = _activeSubjectId == null ? null : currentLevels(_activeSubjectId!).firstWhere((level) => level.unlocked).id;
    notifyListeners();
  }

  void signInGoogle() {
    signInDemo(
      name: 'Aarav',
      studentClass: StudentClass.class12,
      selectedSubjects: const ['math', 'physics', 'chemistry', 'english'],
      provider: 'Google',
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> signInWithEmail({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    await _assertPhoneNotInUse(phone);
    final credential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    await credential.user?.updateDisplayName(name);
    await _ensureUserProfile(credential.user, fallbackName: name, phone: phone);
    await _auth.signOut();
    _wantsSignup = false;
    notifyListeners();
  }

  Future<void> _assertPhoneNotInUse(String? phone) async {
    if (phone == null) return;
    final normalized = phone.trim();
    if (normalized.isEmpty) return;
    final existing = await _db.collection('users').where('phone', isEqualTo: normalized).limit(1).get();
    if (existing.docs.isNotEmpty) {
      throw Exception('That phone is already registered.');
    }
  }

  Future<ConfirmationResult> sendPhoneCode(String phoneNumber) async {
    if (!kIsWeb) {
      throw Exception('Phone auth is currently configured for web only.');
    }
    final verifier = RecaptchaVerifier(
      auth: FirebaseAuthPlatform.instance,
    );
    return _auth.signInWithPhoneNumber(phoneNumber, verifier);
  }

  Future<void> confirmPhoneCode({
    required ConfirmationResult confirmationResult,
    required String smsCode,
    String? name,
    String? phone,
  }) async {
    final credential = await confirmationResult.confirm(smsCode);
    await _ensureUserProfile(credential.user, fallbackName: name, phone: phone);
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  void markIntroSeen() {
    if (_hasSeenIntro) return;
    _hasSeenIntro = true;
    notifyListeners();
  }

  void chooseEntry({required bool newUser, required bool isTeacher}) {
    _hasChosenEntry = true;
    _wantsSignup = newUser;
    _isTeacher = isTeacher;
    _hasSeenIntro = !newUser || isTeacher;
    notifyListeners();
  }

  void selectSubject(String subjectId) {
    _activeSubjectId = subjectId;
    final subjectLevels = currentLevels(subjectId);
    final firstUnlocked = subjectLevels.firstWhere((level) => level.unlocked, orElse: () => subjectLevels.first);
    _activeLevelId = firstUnlocked.id;
    notifyListeners();
  }

  Future<void> resetProgressForTesting() async {
    final user = _user;
    if (user == null) return;

    // Reset subject progress: no completed levels, zero accuracy.
    _subjects = _subjects
        .map(
          (item) => SubjectProgress(
            id: item.id,
            title: item.title,
            subtitle: item.subtitle,
            color: item.color,
            icon: item.icon,
            accuracy: 0,
            completedLevels: 0,
            totalLevels: item.totalLevels,
            focusTopics: item.focusTopics,
          ),
        )
        .toList();

    // Rebuild cached levels so only the first node per subject is unlocked.
    _cachedLevels.clear();
    for (final subject in _subjects) {
      final baseLevels = _repository.levelsFor(subject.id);
      if (baseLevels.isEmpty) continue;
      final normalized = <QuizLevel>[];
      for (var i = 0; i < baseLevels.length; i++) {
        final level = baseLevels[i];
        normalized.add(
          level.copyWith(
            unlocked: i == 0,
            completed: false,
          ),
        );
      }
      _cachedLevels[subject.id] = normalized;
    }

    _recentSessionAccuracy.clear();

    // Reset core user progression.
    _user = user.copyWith(
      xp: 0,
      streak: 0,
      level: 1,
      weakTopics: const [],
      badges: const [],
    );

    _badges = _badgeCatalog;
    _refreshBadges();

    _activeSubjectId = _subjects.isNotEmpty ? _subjects.first.id : null;
    _activeLevelId = _activeSubjectId == null
        ? null
        : currentLevels(_activeSubjectId!).firstWhere((level) => level.unlocked, orElse: () => currentLevels(_activeSubjectId!).first).id;

    // Persist the reset so a reload still reflects a fresh state.
    try {
      await _db.collection('users').doc(user.uid).set(
        {
          'xp': 0,
          'streak': 0,
          'level': 1,
          'weakTopics': <String>[],
          'badges': <String>[],
        },
        SetOptions(merge: true),
      );
    } catch (_) {}

    notifyListeners();
  }

  Stream<List<ClanInfo>> clansForUser() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();
    final baseQuery = _db.collection('clans').where('memberIds', arrayContains: uid);
    return baseQuery.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ClanInfo(
          id: doc.id,
          name: (data['name'] as String?) ?? 'Clan',
          code: (data['code'] as String?) ?? '',
          classLabel: (data['classLabel'] as String?) ?? StudentClass.class12.label,
          createdBy: (data['createdBy'] as String?) ?? '',
          teacherIds: (data['teacherIds'] as List?)?.map((item) => item.toString()).toList() ?? <String>[],
          memberIds: (data['memberIds'] as List?)?.map((item) => item.toString()).toList() ?? <String>[],
        );
      }).toList();
    });
  }

  Future<String> createClan({
    required String name,
    required String classLabel,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    if (!_isTeacher) throw Exception('Only teachers can create clans.');
    final code = _generateClanCode();
    final clanRef = _db.collection('clans').doc();
    final payload = {
      'name': name,
      'code': code,
      'classLabel': classLabel,
      'createdBy': user.uid,
      'teacherIds': [user.uid],
      'memberIds': [user.uid],
      'createdAt': FieldValue.serverTimestamp(),
    };
    await clanRef.set(payload);
    await clanRef.collection('members').doc(user.uid).set({
      'name': user.displayName ?? 'Teacher',
      'role': 'teacher',
      'xp': 0,
      'trophies': 0,
      'joinedAt': FieldValue.serverTimestamp(),
    });
    return clanRef.id;
  }

  Future<void> joinClanWithCode(String code) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    final trimmed = code.trim();
    if (trimmed.isEmpty) throw Exception('Enter a valid code.');
    final result = await _db.collection('clans').where('code', isEqualTo: trimmed).limit(1).get();
    if (result.docs.isEmpty) throw Exception('No clan found for that code.');
    final doc = result.docs.first;
    await doc.reference.update({
      'memberIds': FieldValue.arrayUnion([user.uid]),
    });
    await doc.reference.collection('members').doc(user.uid).set({
      'name': user.displayName ?? 'Student',
      'role': 'student',
      'xp': 0,
      'trophies': 0,
      'joinedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<ClanResource>> resourcesForClan(String clanId) {
    return _db
        .collection('clans')
        .doc(clanId)
        .collection('resources')
        .snapshots()
        .map((snapshot) {
      final resources = snapshot.docs.map((doc) {
        final data = doc.data();
        return ClanResource(
          id: doc.id,
          clanId: clanId,
          title: (data['title'] as String?) ?? 'Question bank',
          subjectId: (data['subjectId'] as String?) ?? 'general',
          subjectLabel: (data['subjectLabel'] as String?) ?? 'General',
          imageUrl: (data['imageUrl'] as String?) ?? '',
          fileName: (data['fileName'] as String?) ?? 'Question bank',
          resourceType: (data['resourceType'] as String?) ?? 'image',
          storagePath: (data['storagePath'] as String?) ?? '',
          createdAtMs: (data['createdAtMs'] as num?)?.toInt() ?? (data['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0,
          uploadedBy: (data['uploadedBy'] as String?) ?? '',
          createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
        );
      }).toList();

      resources.sort((a, b) {
        final aTime = a.createdAtMs;
        final bTime = b.createdAtMs;
        return bTime.compareTo(aTime);
      });

      return resources;
    });
  }

  Future<void> addClanResource({
    required String clanId,
    required String title,
    required String subjectId,
    required String subjectLabel,
    required String fileUrl,
    required String fileName,
    required String resourceType,
    required String storagePath,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    if (!_isTeacher) throw Exception('Only teachers can upload question banks.');
    
    print('[FIRESTORE] Adding clan resource to Firestore');
    print('[FIRESTORE] Clan ID: $clanId');
    print('[FIRESTORE] Title: $title');
    print('[FIRESTORE] Subject: $subjectLabel ($subjectId)');
    
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final data = {
      'title': title,
      'subjectId': subjectId,
      'subjectLabel': subjectLabel,
      'imageUrl': fileUrl,
      'fileName': fileName,
      'resourceType': resourceType,
      'storagePath': storagePath,
      'createdAtMs': timestamp,
      'uploadedBy': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    };
    
    print('[FIRESTORE] Document data: $data');
    
    try {
      final docRef = await _db.collection('clans').doc(clanId).collection('resources').add(data);
      print('[FIRESTORE] Document added with ID: ${docRef.id}');
    } catch (e) {
      print('[FIRESTORE] Failed to add document: $e');
      rethrow;
    }
  }

  Future<void> uploadClanResourceFile({
    required String clanId,
    required String title,
    required String subjectId,
    required String subjectLabel,
    required Uint8List bytes,
    required String fileName,
    required String extension,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    if (!_isTeacher) throw Exception('Only teachers can upload question banks.');

    print('[UPLOAD_STATE] Starting upload process for file: $fileName');
    print('[UPLOAD_STATE] File bytes size: ${bytes.length}');
    print('[UPLOAD_STATE] User UID: ${user.uid}');
    print('[UPLOAD_STATE] Clan ID: $clanId');

    final normalizedExtension = extension.toLowerCase().trim();
    final resourceType = normalizedExtension == 'pdf' ? 'pdf' : 'image';

    if (resourceType == 'pdf') {
      throw Exception('PDF uploads not yet supported with Cloudinary. Please upload images for now.');
    }

    final safeSubject = _slugify(subjectId.isEmpty ? subjectLabel : subjectId);
    final folder = 'clans/$clanId/resources/$safeSubject';

    print('[UPLOAD_STATE] Folder: $folder');
    print('[UPLOAD_STATE] Resource type: $resourceType');
    print('[UPLOAD_STATE] Uploading to Cloudinary...');

    try {
      print('[UPLOAD_STATE] Starting Cloudinary upload...');

      final downloadUrl = await CloudinaryService.uploadImage(
        bytes: bytes,
        fileName: fileName,
        folder: folder,
      );

      print('[UPLOAD_STATE] Cloudinary upload successful');

      await addClanResource(
        clanId: clanId,
        title: title,
        subjectId: subjectId.isEmpty ? 'general' : subjectId,
        subjectLabel: subjectLabel.isEmpty ? 'General' : subjectLabel,
        fileUrl: downloadUrl,
        fileName: fileName,
        resourceType: resourceType,
        storagePath: folder,
      );

      print('[UPLOAD_STATE] Firestore write completed successfully');
    } catch (e) {
      print('[UPLOAD_STATE] Upload failed: $e');
      print('[UPLOAD_STATE] Error type: ${e.runtimeType}');
      rethrow;
    }

    notifyListeners();
    print('[UPLOAD_STATE] Upload process completed');
  }

  String _slugify(String value) {
    final lower = value.trim().toLowerCase();
    final slug = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return slug.replaceAll(RegExp(r'^-+|-+$'), '');
  }

  Future<void> leaveClan(String clanId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    final clanRef = _db.collection('clans').doc(clanId);

    await clanRef.update({
      'memberIds': FieldValue.arrayRemove([user.uid]),
      'teacherIds': FieldValue.arrayRemove([user.uid]),
    });

    await clanRef.collection('members').doc(user.uid).delete();
  }

  Future<void> discardClan(String clanId) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    final clanRef = _db.collection('clans').doc(clanId);

    // Optional: ensure only a teacher/owner can discard.
    final snapshot = await clanRef.get();
    final data = snapshot.data();
    if (data == null) return;
    final teacherIds = (data['teacherIds'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    if (!teacherIds.contains(user.uid)) {
      throw Exception('Only teachers can discard a clan.');
    }

    // Delete member docs.
    final membersSnap = await clanRef.collection('members').get();
    for (final doc in membersSnap.docs) {
      await doc.reference.delete();
    }

    // Delete challenges and their attempts.
    final challengesSnap = await clanRef.collection('challenges').get();
    for (final challenge in challengesSnap.docs) {
      final attemptsSnap = await challenge.reference.collection('attempts').get();
      for (final attempt in attemptsSnap.docs) {
        await attempt.reference.delete();
      }
      await challenge.reference.delete();
    }

    // Finally delete the clan document itself.
    await clanRef.delete();
  }

  Stream<List<ClanChallenge>> challengesForClan(String clanId) {
    return _db
        .collection('clans')
        .doc(clanId)
        .collection('challenges')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ClanChallenge(
          id: doc.id,
          clanId: clanId,
          title: (data['title'] as String?) ?? 'Challenge',
          subjectId: (data['subjectId'] as String?) ?? '',
          topicId: (data['topicId'] as String?) ?? '',
          levelId: (data['levelId'] as String?) ?? '',
          questionCount: (data['questionCount'] as num?)?.toInt() ?? 5,
          createdBy: (data['createdBy'] as String?) ?? '',
          status: (data['status'] as String?) ?? 'open',
          requiredPlayers: (data['requiredPlayers'] as num?)?.toInt() ?? 2,
          timeLimitMinutes: (data['timeLimitMinutes'] as num?)?.toInt(),
          participantIds: (data['participantIds'] as List?)?.map((item) => item.toString()).toList() ?? <String>[],
          selectedQuestionIds: (data['selectedQuestionIds'] as List?)?.map((item) => item.toString()).toList(),
          createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
        );
      }).toList();
    });
  }

  Stream<ClanChallenge?> challengeForClan({
    required String clanId,
    required String challengeId,
  }) {
    return _db.collection('clans').doc(clanId).collection('challenges').doc(challengeId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      return ClanChallenge(
        id: snapshot.id,
        clanId: clanId,
        title: (data['title'] as String?) ?? 'Challenge',
        subjectId: (data['subjectId'] as String?) ?? '',
        topicId: (data['topicId'] as String?) ?? '',
        levelId: (data['levelId'] as String?) ?? '',
        questionCount: (data['questionCount'] as num?)?.toInt() ?? 5,
        createdBy: (data['createdBy'] as String?) ?? '',
        status: (data['status'] as String?) ?? 'open',
        requiredPlayers: (data['requiredPlayers'] as num?)?.toInt() ?? 2,
        timeLimitMinutes: (data['timeLimitMinutes'] as num?)?.toInt(),
        participantIds: (data['participantIds'] as List?)?.map((item) => item.toString()).toList() ?? <String>[],
        selectedQuestionIds: (data['selectedQuestionIds'] as List?)?.map((item) => item.toString()).toList(),
        createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      );
    });
  }

  Stream<List<LeaderboardEntry>> leaderboardForClan(String clanId) {
    return _db
        .collection('clans')
        .doc(clanId)
        .collection('members')
        .snapshots()
        .asyncMap((membersSnapshot) async {
          if (membersSnapshot.docs.isEmpty) {
            return [];
          }

          // Get clan data to check teacher IDs
          final clanSnapshot = await _db
              .collection('clans')
              .doc(clanId)
              .get();

          if (!clanSnapshot.exists) {
            return [];
          }

          final clanData = clanSnapshot.data();
          final teacherIds = (clanData?['teacherIds'] as List?)?.cast<String>() ?? [];

          print('[LEADERBOARD_STREAM] Got member snapshot with ${membersSnapshot.docs.length} members');

          final entries = <LeaderboardEntry>[];

          for (final doc in membersSnapshot.docs) {
            final uid = doc.id;
            
            // Skip teachers
            if (teacherIds.contains(uid)) continue;

            final data = doc.data();
            final name = (data['name'] as String?) ?? 'Student';
            final xp = (data['xp'] as num?)?.toInt() ?? 0;
            final trophies = (data['trophies'] as num?)?.toInt() ?? 0;

            print('[LEADERBOARD_STREAM] Member: name=$name, uid=$uid, trophies=$trophies, xp=$xp');

            entries.add(
              LeaderboardEntry(
                name: name,
                school: '',
                xp: xp,
                trophies: trophies,
                rankLabel: '',
                color: const Color(0xFF4F46E5),
              ),
            );
          }

          // Sort by trophies descending
          entries.sort((a, b) => b.trophies.compareTo(a.trophies));
          
          print('[LEADERBOARD_STREAM] After sorting by trophies:');
          for (int i = 0; i < entries.length; i++) {
            print('[LEADERBOARD_STREAM]   $i: ${entries[i].name} = ${entries[i].trophies} trophies');
          }
          
          return entries.asMap().entries.map((entry) {
            final index = entry.key;
            final player = entry.value;
            return LeaderboardEntry(
              name: player.name,
              school: player.school,
              xp: player.xp,
              trophies: player.trophies,
              rankLabel: '#${index + 1}',
              color: player.color,
            );
          }).toList();
        });
  }

  Stream<Map<String, int>> currentUserLeaderboardStatsForClan(String clanId) {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value({'rank': 0, 'trophies': 0});
    }

    return _db
        .collection('clans')
        .doc(clanId)
        .collection('members')
        .snapshots()
        .asyncMap((membersSnapshot) async {
          if (membersSnapshot.docs.isEmpty) {
            return {'rank': 0, 'trophies': 0};
          }

          final clanSnapshot = await _db.collection('clans').doc(clanId).get();
          final clanData = clanSnapshot.data();
          final teacherIds = (clanData?['teacherIds'] as List?)?.cast<String>() ?? <String>[];

          final rankedMembers = <Map<String, dynamic>>[];
          int currentUserTrophies = 0;

          for (final doc in membersSnapshot.docs) {
            final uid = doc.id;
            if (teacherIds.contains(uid)) continue;

            final data = doc.data();
            final trophies = (data['trophies'] as num?)?.toInt() ?? 0;

            rankedMembers.add({'uid': uid, 'trophies': trophies});

            if (uid == user.uid) {
              currentUserTrophies = trophies;
            }
          }

          rankedMembers.sort((a, b) => (b['trophies'] as int).compareTo(a['trophies'] as int));

          final index = rankedMembers.indexWhere((member) => member['uid'] == user.uid);

          return {
            'rank': index >= 0 ? index + 1 : 0,
            'trophies': currentUserTrophies,
          };
        });
  }

  // Class Insights Methods
  Stream<List<Map<String, dynamic>>> classWeakTopicsByClan(String clanId) {
    return _db
        .collection('clans')
        .doc(clanId)
        .collection('members')
        .snapshots()
        .asyncMap((membersSnapshot) async {
          final memberIds = membersSnapshot.docs.map((doc) => doc.id).toList();
          if (memberIds.isEmpty) return [];

          // Analyze quiz results by topic
          final topicStats = <String, Map<String, dynamic>>{};

          for (final memberId in memberIds) {
            try {
              final quizResults = await _db
                  .collection('users')
                  .doc(memberId)
                  .collection('quiz_results')
                  .get();

              for (final result in quizResults.docs) {
                final data = result.data();
                final topic = data['topic'] as String? ?? 'Unknown';
                final accuracy = (data['accuracy'] as num?)?.toDouble() ?? 0.0;
                
                if (!topicStats.containsKey(topic)) {
                  topicStats[topic] = {
                    'accuracySum': 0.0,
                    'attemptCount': 0,
                    'studentsAffected': <String>{},
                  };
                }
                
                topicStats[topic]!['accuracySum'] += accuracy;
                topicStats[topic]!['attemptCount'] += 1;
                (topicStats[topic]!['studentsAffected'] as Set<String>).add(memberId);
              }
            } catch (e) {
              print('[ANALYTICS] Error fetching quiz results for $memberId: $e');
            }
          }

          // Calculate weakness score: topics with low average accuracy
          final weakTopics = <Map<String, dynamic>>[];
          
          for (final entry in topicStats.entries) {
            final topic = entry.key;
            final stats = entry.value;
            final accuracySum = stats['accuracySum'] as double;
            final attemptCount = stats['attemptCount'] as int;
            final affectedStudents = (stats['studentsAffected'] as Set<String>).length;
            
            if (attemptCount > 0) {
              final avgAccuracy = accuracySum / attemptCount;
              final weakness = 1.0 - avgAccuracy; // Higher weakness = lower accuracy
              
              // Include topics where average accuracy is below 70%
              if (avgAccuracy < 0.7 && affectedStudents >= (memberIds.length * 0.3)) {
                weakTopics.add({
                  'topic': topic,
                  'weakness': weakness,
                  'affectedCount': affectedStudents,
                  'totalCount': memberIds.length,
                  'avgAccuracy': avgAccuracy,
                  'attemptCount': attemptCount,
                });
              }
            }
          }

          // Sort by weakness descending
          weakTopics.sort((a, b) => (b['weakness'] as double).compareTo(a['weakness'] as double));
          return weakTopics;
        });
  }

  Stream<Map<String, double>> classAverageAccuracyBySubject(String clanId) {
    return _db
        .collection('clans')
        .doc(clanId)
        .collection('members')
        .snapshots()
        .asyncMap((membersSnapshot) async {
          final memberIds = membersSnapshot.docs.map((doc) => doc.id).toList();
          if (memberIds.isEmpty) return {};

          final subjectStats = <String, Map<String, dynamic>>{};

          for (final memberId in memberIds) {
            try {
              final quizResults = await _db
                  .collection('users')
                  .doc(memberId)
                  .collection('quiz_results')
                  .get();

              for (final result in quizResults.docs) {
                final data = result.data();
                final subject = data['subjectName'] as String? ?? 'Unknown';
                final accuracy = (data['accuracy'] as num?)?.toDouble() ?? 0.0;
                
                if (!subjectStats.containsKey(subject)) {
                  subjectStats[subject] = {
                    'totalAccuracy': 0.0,
                    'resultCount': 0,
                  };
                }
                
                subjectStats[subject]!['totalAccuracy'] += accuracy;
                subjectStats[subject]!['resultCount'] += 1;
              }
            } catch (e) {
              print('[ANALYTICS] Error fetching quiz results for $memberId: $e');
            }
          }

          final result = <String, double>{};
          for (final entry in subjectStats.entries) {
            result[entry.key] = entry.value['resultCount'] > 0
                ? entry.value['totalAccuracy'] / entry.value['resultCount']
                : 0.0;
          }

          return result;
        });
  }

  Stream<List<Map<String, dynamic>>> recommendedPastPapersByWeakTopics(String clanId) {
    return classWeakTopicsByClan(clanId).asyncMap((weakTopics) async {
      if (weakTopics.isEmpty) return [];

      // Get past papers from repository that match weak topics
      final papers = <Map<String, dynamic>>[];
      
      for (final weakTopic in weakTopics.take(3)) {
        final topic = weakTopic['topic'] as String;
        // Simulate past paper data - in real app, fetch from Firestore
        papers.add({
          'subject': _subjectForTopic(topic),
          'topic': topic,
          'year': 2024 - (papers.length),
          'difficulty': 'Medium',
        });
      }

      return papers;
    });
  }

  String _subjectForTopic(String topic) {
    final topicLower = topic.toLowerCase();
    if (topicLower.contains('motion') || topicLower.contains('force') || topicLower.contains('energy')) {
      return 'Physics';
    } else if (topicLower.contains('atom') || topicLower.contains('bond') || topicLower.contains('reaction')) {
      return 'Chemistry';
    } else if (topicLower.contains('algebra') || topicLower.contains('geometry') || topicLower.contains('calculus')) {
      return 'Math';
    }
    return 'Science';
  }

  Future<void> createChallenge({
    required String clanId,
    required String title,
    required String subjectId,
    required String topicId,
    required String levelId,
    required int questionCount,
    int? timeLimitMinutes,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    if (!_isTeacher) throw Exception('Only teachers can create challenges.');

    print('[CHALLENGE] Creating challenge: title=$title, subject=$subjectId, topic=$topicId, level=$levelId, count=$questionCount');

    try {
      // Fetch all questions that match the criteria
      print('[CHALLENGE] Fetching questions from learning repository...');
      final allQuestions = await _repository.questionsFor(
        subjectId: subjectId,
        levelId: levelId,
        topicId: topicId,
      );

      print('[CHALLENGE] Found ${allQuestions.length} matching questions (need $questionCount)');

      if (allQuestions.isEmpty) {
        throw Exception('No questions available for this subject/topic/level. Unable to create challenge.');
      }

      // If fewer questions available than requested, use what's available
      final actualQuestionCount = allQuestions.length < questionCount ? allQuestions.length : questionCount;
      
      // Randomly shuffle and take the requested number
      allQuestions.shuffle(_random);
      final selectedQuestions = allQuestions.take(actualQuestionCount).toList();
      final selectedQuestionIds = selectedQuestions.map((q) => q.id).toList();

      print('[CHALLENGE] Selected ${selectedQuestionIds.length} random questions: $selectedQuestionIds');

      // Create the challenge document with selected question IDs
      // Note: Open challenge allows any player to join and play immediately
      await _db.collection('clans').doc(clanId).collection('challenges').add({
        'title': title,
        'subjectId': subjectId,
        'topicId': topicId,
        'levelId': levelId,
        'questionCount': questionCount,
        'createdBy': user.uid,
        'status': 'open',
        'requiredPlayers': 1,
        'timeLimitMinutes': timeLimitMinutes,
        'participantIds': <String>[],
        'selectedQuestionIds': selectedQuestionIds,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('[CHALLENGE] Challenge created successfully');
      notifyListeners();
    } catch (e) {
      print('[CHALLENGE] Error creating challenge: $e');
      rethrow;
    }
  }

  Future<void> joinChallenge({
    required String clanId,
    required String challengeId,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    if (_isTeacher) throw Exception('Teachers cannot join student battles.');

    final challengeRef = _db.collection('clans').doc(clanId).collection('challenges').doc(challengeId);
    final challengeSnap = await challengeRef.get();
    final data = challengeSnap.data();
    if (data == null) throw Exception('Challenge not found.');

    final participantIds = (data['participantIds'] as List?)?.map((item) => item.toString()).toList() ?? <String>[];
    if (participantIds.contains(user.uid)) return;

    final updatedParticipants = [...participantIds, user.uid];

    await challengeRef.set({
      'participantIds': FieldValue.arrayUnion([user.uid]),
      'participantCount': updatedParticipants.length,
      'status': 'active',
      if (data['startedAt'] == null) 'startedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<ChallengeAttempt>> attemptsForChallenge({
    required String clanId,
    required String challengeId,
  }) {
    return _db
        .collection('clans')
        .doc(clanId)
        .collection('challenges')
        .doc(challengeId)
        .collection('attempts')
        .orderBy('score', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return ChallengeAttempt(
          userId: doc.id,
          name: (data['name'] as String?) ?? 'Student',
          score: (data['score'] as num?)?.toInt() ?? 0,
          total: (data['total'] as num?)?.toInt() ?? 0,
          completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
        );
      }).toList();
    });
  }

  Future<void> submitChallengeAttempt({
    required String clanId,
    required String challengeId,
    required int score,
    required int total,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('Sign in required.');
    
    await _db
        .collection('clans')
        .doc(clanId)
        .collection('challenges')
        .doc(challengeId)
        .collection('attempts')
        .doc(user.uid)
        .set({
      'name': user.displayName ?? 'Student',
      'score': score,
      'total': total,
      'completedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    
    // Recalculate total trophies from all challenges in this clan
    await _recalculateUserTrophies(clanId, user.uid);
  }

  Future<void> _recalculateUserTrophies(String clanId, String userId) async {
    try {
      // Get all challenges in this clan
      final challengesSnapshot = await _db
          .collection('clans')
          .doc(clanId)
          .collection('challenges')
          .get();

      int totalTrophies = 0;

      // For each challenge, check if user won or drew
      for (final challengeDoc in challengesSnapshot.docs) {
        final challengeId = challengeDoc.id;
        
        // Get all attempts for this challenge
        final attemptsSnapshot = await _db
            .collection('clans')
            .doc(clanId)
            .collection('challenges')
            .doc(challengeId)
            .collection('attempts')
            .orderBy('score', descending: true)
            .get();

        if (attemptsSnapshot.docs.isEmpty) continue;

        // Find user's attempt and position
        int userPosition = -1;
        int? userScore;
        
        for (int i = 0; i < attemptsSnapshot.docs.length; i++) {
          final attemptDoc = attemptsSnapshot.docs[i];
          if (attemptDoc.id == userId) {
            userPosition = i;
            userScore = (attemptDoc.data()['score'] as num?)?.toInt() ?? 0;
            break;
          }
        }

        if (userPosition == -1) continue; // User didn't attempt this challenge

        // Check if user won or drew
        if (userPosition == 0) {
          // User is in first place
          totalTrophies += 1;
        } else {
          // Check if it's a draw (same score as first place)
          final firstPlaceScore = (attemptsSnapshot.docs[0].data()['score'] as num?)?.toInt() ?? 0;
          if (userScore == firstPlaceScore) {
            totalTrophies += 1;
          }
        }
      }

      // Update member doc with total trophy count
      await _db
          .collection('clans')
          .doc(clanId)
          .collection('members')
          .doc(userId)
          .set({'trophies': totalTrophies}, SetOptions(merge: true));
    } catch (e) {
      print('[TROPHY_RECALC] Error: $e');
    }
  }

  String _generateClanCode() {
    const chars = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  void selectLevel(String levelId) {
    _activeLevelId = levelId;
    notifyListeners();
  }

  QuizResult completeQuiz({
    required String subjectId,
    required String levelId,
    required int correctAnswers,
    required int totalQuestions,
  }) {
    if (_user == null) {
      return const QuizResult(correctAnswers: 0, totalQuestions: 0, xpEarned: 0, weakTopic: '', strongTopic: '');
    }

    final accuracy = totalQuestions == 0 ? 0.0 : correctAnswers / totalQuestions;
    final isStrong = accuracy >= passAccuracy;
    final subjectLevels = currentLevels(subjectId);
    final levelIndex = subjectLevels.indexWhere((level) => level.id == levelId);
    final level = levelIndex >= 0 ? subjectLevels[levelIndex] : null;
    final xpReward = level?.xpReward ?? 80;
    final xpGain = (xpReward * accuracy).round();
    final subject = subjectById(subjectId);

    // Update level completion/unlock state first so we can derive fresh subject progress.
    final updatedLevels = subjectLevels.map((current) {
      if (current.id == levelId) {
        // Mark this level as completed when the learner meets the pass threshold.
        return current.copyWith(completed: isStrong || current.completed);
      }
      // When a level is passed, unlock the very next level in the path.
      if (isStrong && levelIndex >= 0 && subjectLevels.indexOf(current) == levelIndex + 1) {
        return current.copyWith(unlocked: true);
      }
      return current;
    }).toList();
    _cachedLevels[subjectId] = updatedLevels;

    // Derive subject-level completion from the updated level list so that
    // the percentage bar reflects the actual number of completed nodes.
    final completedCount = updatedLevels.where((lvl) => lvl.completed).length;
    final totalLevelCount = updatedLevels.length;

    final updatedSubjects = _subjects.map((item) {
      if (item.id != subjectId) return item;
      final previousCompleted = item.completedLevels;
      final previousAccuracy = item.accuracy;
      final newAccuracy = ((previousAccuracy * previousCompleted) + accuracy) /
          ((previousCompleted + 1).clamp(1, totalLevelCount));

      return SubjectProgress(
        id: item.id,
        title: item.title,
        subtitle: item.subtitle,
        color: item.color,
        icon: item.icon,
        accuracy: newAccuracy.clamp(0.0, 1.0),
        completedLevels: completedCount.clamp(0, totalLevelCount),
        totalLevels: totalLevelCount,
        focusTopics: item.focusTopics,
      );
    }).toList();

  _subjects = updatedSubjects;
    // Track recent session accuracy for the weekly momentum chart.
    _recentSessionAccuracy.add(accuracy.clamp(0.0, 1.0));
    if (_recentSessionAccuracy.length > 7) {
      _recentSessionAccuracy.removeAt(0);
    }

    _user = _user!.copyWith(
      xp: _user!.xp + xpGain,
      level: _user!.level + (xpGain ~/ 150),
      weakTopics: isStrong ? _user!.weakTopics.where((topic) => topic != subject?.focusTopics.first).toList() : _user!.weakTopics,
      badges: _user!.badges,
    );

    // Log XP update
    print('[XP_UPDATE] Quiz completed! XP gained: $xpGain, Total XP now: ${_user!.xp}');

    // Persist detailed quiz results to Firestore
    _saveQuizResultToFirestore(
      subjectId: subjectId,
      levelId: levelId,
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
      accuracy: accuracy,
    );

    // Persist core progress stats in the background so that
    // the progress dashboard and future sessions reflect XP/streak.
    unawaited(_persistUserProgress());

    _refreshBadges();

    notifyListeners();
    print('[STATE_NOTIFY] Notified listeners after XP update');
    return QuizResult(
      correctAnswers: correctAnswers,
      totalQuestions: totalQuestions,
      xpEarned: xpGain,
      weakTopic: subject?.focusTopics.isNotEmpty == true ? subject!.focusTopics.first : '',
      strongTopic: level?.topic ?? '',
    );
  }

  void _refreshBadges() {
    if (_user == null) return;
    final earnedTitles = _computeEarnedBadgeTitles();
    _user = _user!.copyWith(badges: earnedTitles);

    final catalog = _repository.badgesFor(_user!);
    final catalogByTitle = {for (final badge in catalog) badge.title: badge};
    final dynamicBadges = <BadgeItem>[];

    for (final title in earnedTitles) {
      final known = catalogByTitle[title];
      if (known != null) {
        dynamicBadges.add(known);
        continue;
      }
      if (title.endsWith('Champion')) {
        final subjectName = title.replaceAll(' Champion', '');
        final subject = _subjects.firstWhere(
          (item) => item.title == subjectName,
          orElse: () => _subjects.isNotEmpty ? _subjects.first : _subjectsByTitleFallback(),
        );
        dynamicBadges.add(
          BadgeItem(
            title: title,
            description: 'Champion achievement in ${subjectName.toLowerCase()}.',
            icon: Icons.emoji_events_rounded,
            color: const Color(0xFFF59E0B),
          ),
        );
      }
    }

    _badges = dynamicBadges;
  }

  Future<void> _saveQuizResultToFirestore({
    required String subjectId,
    required String levelId,
    required int correctAnswers,
    required int totalQuestions,
    required double accuracy,
  }) async {
    if (_user == null) return;
    
    try {
      final subject = subjectById(subjectId);
      final level = currentLevels(subjectId).firstWhere((l) => l.id == levelId, orElse: () => currentLevels(subjectId).first);
      
      await _db
          .collection('users')
          .doc(_user!.uid)
          .collection('quiz_results')
          .add({
        'subjectId': subjectId,
        'subjectName': subject?.title ?? 'Unknown',
        'levelId': levelId,
        'levelTitle': level.title,
        'topic': level.topic,
        'correctAnswers': correctAnswers,
        'totalQuestions': totalQuestions,
        'accuracy': accuracy,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('[QUIZ_RESULT_ERROR] Failed to save quiz result: $e');
    }
  }

  void _listenToAuth() {
    _authSub?.cancel();
    _authSub = _auth.authStateChanges().listen((firebaseUser) {
      if (firebaseUser == null) {
        _user = null;
        _subjects = [];
        _activeSubjectId = null;
        _activeLevelId = null;
        _isTeacher = false;
        _recentSessionAccuracy.clear();
        notifyListeners();
        return;
      }
      _loadUserFromFirestore(firebaseUser);
    });
  }

  Future<void> _loadUserFromFirestore(User firebaseUser) async {
    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    if (!doc.exists) {
      await _ensureUserProfile(firebaseUser);
      return;
    }
    final data = doc.data() ?? {};
    _applyUserData(firebaseUser.uid, data);
  }

  Future<void> _ensureUserProfile(User? firebaseUser, {String? fallbackName, String? phone}) async {
    if (firebaseUser == null) return;
    final name = (firebaseUser.displayName?.trim().isNotEmpty ?? false)
        ? firebaseUser.displayName!
        : (fallbackName ?? firebaseUser.email?.split('@').first ?? 'Learner');
    final phoneValue = phone ?? firebaseUser.phoneNumber;
    final studentClass = _onboardingClass;
    final subjects = _repository.subjectsFor(studentClass).map((item) => item.id).toList();
    final profile = {
      'name': name,
      'studentClass': studentClass.label,
      'subjects': subjects,
      'xp': 0,
      'streak': 0,
      'level': 1,
      'weakTopics': <String>[],
      'badges': <String>[],
      'role': _isTeacher ? 'teacher' : 'student',
      'provider': firebaseUser.providerData.isNotEmpty ? firebaseUser.providerData.first.providerId : 'password',
      'phone': phoneValue,
      'createdAt': FieldValue.serverTimestamp(),
    };
    await _db.collection('users').doc(firebaseUser.uid).set(profile, SetOptions(merge: true));
    _applyUserData(firebaseUser.uid, profile);
  }

  void _applyUserData(String uid, Map<String, dynamic> data) {
    final classLabel = (data['studentClass'] as String?) ?? StudentClass.class12.label;
    final studentClass = _classFromLabel(classLabel);
    final subjects = (data['subjects'] as List?)?.map((item) => item.toString()).toList() ?? <String>[];
    final xp = (data['xp'] as num?)?.toInt() ?? 0;
    final streak = (data['streak'] as num?)?.toInt() ?? 0;
    final level = (data['level'] as num?)?.toInt() ?? 1;
    final weakTopics = (data['weakTopics'] as List?)?.map((item) => item.toString()).toList() ?? <String>[];
    final badges = (data['badges'] as List?)?.map((item) => item.toString()).toList() ?? <String>[];
    final name = (data['name'] as String?) ?? 'Learner';
    final provider = (data['provider'] as String?) ?? 'password';
    final role = (data['role'] as String?) ?? 'student';

    _isTeacher = role == 'teacher';

    if (data['role'] == null) {
      unawaited(
        _db.collection('users').doc(uid).set(
          {'role': role},
          SetOptions(merge: true),
        ),
      );
    }

    _subjects = _repository.subjectsFor(studentClass).where((subject) => subjects.contains(subject.id)).toList();
    _user = AppUser(
      uid: uid,
      name: name,
      studentClass: studentClass,
      subjects: subjects,
      xp: xp,
      streak: streak,
      level: level,
      weakTopics: weakTopics,
      badges: badges,
      provider: provider,
    );
    _badgeCatalog = _repository.badgesFor(_user!);
    _badges = _badgeCatalog;
    _refreshBadges();
    _activeSubjectId = _subjects.isNotEmpty ? _subjects.first.id : null;
    _activeLevelId = _activeSubjectId == null ? null : currentLevels(_activeSubjectId!).firstWhere((level) => level.unlocked).id;
    notifyListeners();
  }

  StudentClass _classFromLabel(String label) {
    for (final value in StudentClass.values) {
      if (value.label == label) return value;
    }

    final normalized = label.toLowerCase().trim();
    if (normalized.contains('8')) return StudentClass.see;
    if (normalized.contains('10') || normalized == 'see') return StudentClass.see;
    if (normalized.contains('11')) return StudentClass.class11;
    if (normalized.contains('12')) return StudentClass.class12;

    return StudentClass.class12;
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  List<String> _computeEarnedBadgeTitles() {
    final earned = <String>{};
    final user = _user;
    if (user == null) return [];

    final totalCompletedLevels = _subjects.fold<int>(0, (sum, item) => sum + item.completedLevels);
    final avgAccuracy = _subjects.isEmpty
        ? 0.0
        : _subjects.map((s) => s.accuracy).reduce((a, b) => a + b) / _subjects.length;

    // Core progression milestones.
    if (totalCompletedLevels >= 1) earned.add('First Win');
    if (totalCompletedLevels >= 8) earned.add('Path Finisher');
    if (totalCompletedLevels >= 15) earned.add('Consistency Builder');
    if (user.streak >= 7) earned.add('7-Day Streak');
    if (user.streak >= 14) earned.add('14-Day Streak');
    if (user.xp >= 1000) earned.add('XP Starter');
    if (avgAccuracy >= 0.85) earned.add('Accuracy Pro');

    for (final subject in _subjects) {
      // Subject-specific mastery badges.
      if (subject.accuracy >= 0.8 && subject.completedLevels >= 3) {
        earned.add('${subject.title} Champion');
      }

      if (subject.completedLevels >= subject.totalLevels && subject.totalLevels > 0) {
        earned.add('Mastery Mindset');
      }
    }

    return earned.toList();
  }

  SubjectProgress _subjectsByTitleFallback() {
    return const SubjectProgress(
      id: 'fallback',
      title: 'Subject',
      subtitle: 'Progress',
      color: Color(0xFF22D3EE),
      icon: Icons.auto_awesome,
      accuracy: 0,
      completedLevels: 0,
      totalLevels: 0,
      focusTopics: [],
    );
  }

  final Map<String, List<QuizLevel>> _cachedLevels = {};

  void updateStreak() {
    if (_user == null) return;
    _user = _user!.copyWith(
      streak: _user!.streak + 1,
    );
    _refreshBadges();
    unawaited(_persistUserProgress());
    notifyListeners();
  }

  Future<void> _persistUserProgress() async {
    final user = _user;
    if (user == null) return;
    try {
      await _db.collection('users').doc(user.uid).set(
            {
              'xp': user.xp,
              'streak': user.streak,
              'level': user.level,
              'badges': user.badges,
            },
            SetOptions(merge: true),
          );
    } catch (_) {
      // Silent failure: local state is still updated even if network write fails.
    }
  }
}
