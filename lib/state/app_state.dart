import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api.dart';
import '../models/models.dart';
import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';

enum MomTab { home, tracker, visits, journal, settings }

class AppState extends ChangeNotifier {
  AppState({MomApi? api}) : _api = api ?? MomApi();

  static const _tokenKey = 'enkhekh_mom_token_v1';
  static const _legacySessionKey = 'enkhekh_mom_session_v1';
  static const _legacyPatientKey = 'enkhekh_mom_patient_v1';

  final MomApi _api;

  bool ready = false;
  bool loggedIn = false;

  /// Why the saved login could not be checked at start: 0 without a connection,
  /// the server's status or -1 otherwise, null when nothing went wrong.
  int? loadErrorStatus;
  bool retrying = false;

  Patient patient = Patient.empty();
  MomTab tab = MomTab.home;
  int previewWeek = 1;
  String trackView = 'baby';
  String visitSection = 'upcoming';
  String tipsCategory = 'now';
  DateTime calMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String calDate = todayIso();

  EnkhekhColors get colors => EnkhekhColors.of(patient.babyTheme);
  Gestation get gest => patient.gestation();
  String get _pid => patient.apiId;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacySessionKey);
    await prefs.remove(_legacyPatientKey);
    _api.token = prefs.getString(_tokenKey);
    loggedIn = false;
    patient = Patient.empty();
    await _tryRestore();
    ready = true;
    notifyListeners();
  }

  /// Only an answer that the login is not valid clears it. Without a connection
  /// the token stays, and the app can try again.
  Future<void> _tryRestore() async {
    if (_api.token == null || _api.token!.isEmpty) return;
    try {
      await _restoreSession();
      loadErrorStatus = null;
    } on ApiException catch (e) {
      if (e.status == 401 || e.status == 403) {
        await _clearSession();
      } else {
        loadErrorStatus = e.status;
      }
    } catch (_) {
      loadErrorStatus = -1;
    }
  }

  Future<void> retry() async {
    if (retrying) return;
    retrying = true;
    notifyListeners();
    await _tryRestore();
    retrying = false;
    notifyListeners();
  }

  Future<void> _restoreSession() async {
    final me = await _api.get('/api/auth/me');
    final user = Map<String, dynamic>.from(me['user'] as Map? ?? {});
    if (asText(user['role']) != 'mom') {
      throw ApiException(401, 'Эхийн эрх олдсонгүй.');
    }
    await _loadPatient(asText(user['patientId']));
    loggedIn = true;
    tab = MomTab.home;
    await _persistToken();
  }

  Future<void> _persistToken() async {
    final prefs = await SharedPreferences.getInstance();
    if (_api.token == null || _api.token!.isEmpty) {
      await prefs.remove(_tokenKey);
    } else {
      await prefs.setString(_tokenKey, _api.token!);
    }
  }

  Future<void> _clearSession() async {
    loggedIn = false;
    loadErrorStatus = null;
    tab = MomTab.home;
    patient = Patient.empty();
    _api.token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_legacySessionKey);
    await prefs.remove(_legacyPatientKey);
  }

  void _notify() => notifyListeners();

  Future<void> _loadPatient(String id) async {
    final key = id.isNotEmpty ? id : _pid;
    if (key.isEmpty) throw ApiException(400, 'Эхийн бүртгэл олдсонгүй.');
    final data = await _api.get('/api/patients/$key');
    patient = Patient.fromJson(Map<String, dynamic>.from(data['patient'] as Map));
    previewWeek = patient.gestation().week.clamp(1, 41);
  }

  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      _notify();
      return null;
    } on ApiException catch (e) {
      if (e.status == 401) {
        await _clearSession();
        _notify();
      }
      return e.message;
    }
  }

  Future<String?> refreshPatient() => _run(() => _loadPatient(_pid));

  Future<String?> login(String phone, String password) async {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    if (!RegExp(r'^\d{8}$').hasMatch(cleaned)) {
      return 'Утасны дугаар 8 оронтой байна.';
    }
    try {
      final data = await _api.post('/api/auth/mom/login', {'phone': cleaned, 'password': password});
      _api.token = asText(data['token']);
      if (_api.token == null || _api.token!.isEmpty) {
        return 'Нэвтрэх эрх авч чадсангүй.';
      }
      final user = Map<String, dynamic>.from(data['user'] as Map? ?? {});
      await _loadPatient(asText(user['patientId']));
      loggedIn = true;
      tab = MomTab.home;
      await _persistToken();
      _notify();
      return null;
    } on ApiException catch (e) {
      _api.token = null;
      loggedIn = false;
      patient = Patient.empty();
      return e.message;
    }
  }

  Future<void> logout() async {
    await _clearSession();
    _notify();
  }

  void setTab(MomTab value) {
    tab = value;
    if (value == MomTab.tracker) previewWeek = gest.week.clamp(1, 41);
    notifyListeners();
  }

  void setPreviewWeek(int week) {
    previewWeek = week.clamp(1, 41);
    notifyListeners();
  }

  void setTrackView(String view) {
    trackView = view;
    notifyListeners();
  }

  void setVisitSection(String section) {
    visitSection = section;
    notifyListeners();
  }

  void setTipsCategory(String cat) {
    tipsCategory = cat;
    notifyListeners();
  }

  void setCalMonth(DateTime month) {
    calMonth = DateTime(month.year, month.month);
    notifyListeners();
  }

  void setCalDate(String date) {
    calDate = date;
    notifyListeners();
  }

  Future<String?> setGender(String gender) => _run(() async {
        await _api.patch('/api/patients/$_pid', {'gender': gender});
        await _loadPatient(_pid);
      });

  Future<String?> addMeasurement(Measurement m) => _run(() async {
        await _api.post('/api/patients/$_pid/measurements', m.toJson());
        await _loadPatient(_pid);
      });

  Future<String?> addSymptom(Symptom s) => _run(() async {
        await _api.post('/api/patients/$_pid/symptoms', s.toJson());
        await _loadPatient(_pid);
      });

  Future<String?> addKick(KickLog k) => _run(() async {
        await _api.post('/api/patients/$_pid/kicks', {
          'date': k.date,
          'time': k.time,
          'count': int.tryParse(k.count) ?? 0,
          'note': k.note,
        });
        await _loadPatient(_pid);
      });

  Future<String?> toggleTask(String id) => _run(() async {
        final t = patient.tasks.firstWhere((x) => x.id == id);
        await _api.patch('/api/patients/$_pid/tasks/$id', {'done': !t.done});
        await _loadPatient(_pid);
      });

  Future<String?> ackVisit(String id) => _run(() async {
        await _api.patch('/api/patients/$_pid/visits/$id', {'ack': true});
        await _loadPatient(_pid);
      });

  Future<String?> addQuestion(String category, String text) => _run(() async {
        await _api.post('/api/patients/$_pid/questions', {'category': category, 'text': text});
        await _loadPatient(_pid);
      });

  Future<String?> markQuestionSeen(String id) => _run(() async {
        await _api.post('/api/patients/$_pid/questions/$id/seen');
        await _loadPatient(_pid);
      });

  Future<String?> toggleProtocolTask(int step, String taskId) => _run(() async {
        final key = '$step:$taskId';
        final next = Map<String, String>.from(patient.protocolTasks);
        if (next[key] == 'reported') {
          next.remove(key);
        } else {
          next[key] = 'reported';
        }
        await _api.patch('/api/patients/$_pid', {'protocolTasks': next});
        await _loadPatient(_pid);
      });
}
