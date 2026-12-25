import '../theme/enkhekh_theme.dart';
import '../utils/dates.dart';

String asId(dynamic v) => v == null ? '' : '$v';

String asText(dynamic v) => v == null ? '' : '$v';

String isoDay(dynamic v) {
  if (v == null) return '';
  final s = v.toString();
  return s.length >= 10 ? s.substring(0, 10) : s;
}

String clinicName(dynamic v) {
  if (v is Map) return asText(v['name'] ?? v['organization']);
  return asText(v);
}

class Gestation {
  const Gestation({
    required this.total,
    required this.week,
    required this.day,
    required this.remaining,
    required this.trim,
    required this.pct,
  });

  final int total;
  final int week;
  final int day;
  final int remaining;
  final int trim;
  final int pct;
}

class Visit {
  Visit({
    required this.id,
    required this.date,
    required this.title,
    this.bp = '',
    this.weight = '',
    this.fhr = '',
    this.note = '',
    this.advice = '',
    this.meds = '',
    this.tests = '',
    this.author = '',
    this.ack = false,
    this.provider = '',
    List<String>? medicineIds,
  }) : medicineIds = medicineIds ?? [];

  String id;
  String date;
  String title;
  String bp;
  String weight;
  String fhr;
  String note;
  String advice;
  String meds;
  String tests;
  String author;
  bool ack;
  String provider;
  List<String> medicineIds;

  factory Visit.fromJson(Map<String, dynamic> j) => Visit(
        id: asId(j['id']),
        date: isoDay(j['date']),
        title: asText(j['title']),
        bp: asText(j['bp']),
        weight: asText(j['weight']),
        fhr: asText(j['fhr']),
        note: asText(j['note']),
        advice: asText(j['advice']),
        meds: asText(j['meds']),
        tests: asText(j['tests']),
        author: asText(j['author']),
        ack: j['ack'] as bool? ?? false,
        provider: asText(j['provider']),
        medicineIds: ((j['medicineIds'] as List?) ?? []).map((e) => '$e').toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'title': title,
        'bp': bp,
        'weight': weight,
        'fhr': fhr,
        'note': note,
        'advice': advice,
        'meds': meds,
        'tests': tests,
        'author': author,
        'ack': ack,
        'provider': provider,
        'medicineIds': medicineIds,
      };
}

class Medication {
  Medication({
    required this.id,
    required this.visitId,
    required this.visitTitle,
    required this.name,
    this.strength = '',
    this.dose = '',
    this.frequency = '',
    this.duration = '',
    this.startDate = '',
    this.route = '',
    this.instructions = '',
    this.author = '',
  });

  String id;
  String visitId;
  String visitTitle;
  String name;
  String strength;
  String dose;
  String frequency;
  String duration;
  String startDate;
  String route;
  String instructions;
  String author;

  factory Medication.fromJson(Map<String, dynamic> j) => Medication(
        id: asId(j['id']),
        visitId: asId(j['visitId']),
        visitTitle: asText(j['visitTitle']),
        name: asText(j['name']),
        strength: asText(j['strength']),
        dose: asText(j['dose']),
        frequency: asText(j['frequency']),
        duration: asText(j['duration']),
        startDate: isoDay(j['startDate']),
        route: asText(j['route']),
        instructions: asText(j['instructions']),
        author: asText(j['author']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'visitId': visitId,
        'visitTitle': visitTitle,
        'name': name,
        'strength': strength,
        'dose': dose,
        'frequency': frequency,
        'duration': duration,
        'startDate': startDate,
        'route': route,
        'instructions': instructions,
        'author': author,
      };
}

class Appointment {
  Appointment({
    required this.id,
    required this.date,
    required this.time,
    required this.title,
    this.place = '',
    this.status = 'planned',
  });

  String id;
  String date;
  String time;
  String title;
  String place;
  String status;

  factory Appointment.fromJson(Map<String, dynamic> j) => Appointment(
        id: asId(j['id']),
        date: isoDay(j['date']),
        time: asText(j['time']),
        title: asText(j['title']),
        place: asText(j['place']),
        status: asText(j['status']).isEmpty ? 'planned' : asText(j['status']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'time': time,
        'title': title,
        'place': place,
        'status': status,
      };
}

class Measurement {
  Measurement({required this.date, this.bp = '', this.weight = '', this.note = ''});
  String date;
  String bp;
  String weight;
  String note;

  factory Measurement.fromJson(Map<String, dynamic> j) => Measurement(
        date: isoDay(j['date']),
        bp: asText(j['bp']),
        weight: asText(j['weight']),
        note: asText(j['note']),
      );

  Map<String, dynamic> toJson() => {'date': date, 'bp': bp, 'weight': weight, 'note': note};
}

class Symptom {
  Symptom({required this.date, required this.mood, this.note = ''});
  String date;
  String mood;
  String note;

  factory Symptom.fromJson(Map<String, dynamic> j) => Symptom(
        date: isoDay(j['date']),
        mood: asText(j['mood']),
        note: asText(j['note']),
      );

  Map<String, dynamic> toJson() => {'date': date, 'mood': mood, 'note': note};
}

class KickLog {
  KickLog({required this.date, required this.time, required this.count, this.note = ''});
  String date;
  String time;
  String count;
  String note;

  factory KickLog.fromJson(Map<String, dynamic> j) => KickLog(
        date: isoDay(j['date']),
        time: asText(j['time']),
        count: asText(j['count']),
        note: asText(j['note']),
      );

  Map<String, dynamic> toJson() => {'date': date, 'time': time, 'count': count, 'note': note};
}

class MomTask {
  MomTask({required this.id, required this.label, this.done = false});
  String id;
  String label;
  bool done;

  factory MomTask.fromJson(Map<String, dynamic> j) => MomTask(
        id: asId(j['id']),
        label: asText(j['label']),
        done: j['done'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'done': done};
}

class Referral {
  Referral({
    required this.id,
    required this.createdAt,
    required this.dueDate,
    required this.status,
    this.reason = '',
    this.createdBy = '',
    this.completedAt = '',
    this.motherVisitReportedAt = '',
  });

  String id;
  String createdAt;
  String dueDate;
  String status;
  String reason;
  String createdBy;
  String completedAt;
  String motherVisitReportedAt;

  factory Referral.fromJson(Map<String, dynamic> j) => Referral(
        id: asId(j['id']),
        createdAt: isoDay(j['createdOn'] ?? j['createdAt']),
        dueDate: isoDay(j['dueDate']),
        status: asText(j['status']).isEmpty ? 'pending' : asText(j['status']),
        reason: asText(j['reason']),
        createdBy: asText(j['createdBy']),
        completedAt: isoDay(j['completedAt']),
        motherVisitReportedAt: asText(j['motherVisitReportedAt']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt,
        'dueDate': dueDate,
        'status': status,
        'reason': reason,
        'createdBy': createdBy,
        'completedAt': completedAt,
        'motherVisitReportedAt': motherVisitReportedAt,
      };
}

class Question {
  Question({
    required this.id,
    required this.category,
    required this.text,
    required this.createdAt,
    this.status = 'new',
    this.reply = '',
    this.repliedAt,
    this.repliedBy = '',
    this.seenAt,
  });

  String id;
  String category;
  String text;
  String createdAt;
  String status;
  String reply;
  String? repliedAt;
  String repliedBy;
  String? seenAt;

  factory Question.fromJson(Map<String, dynamic> j) => Question(
        id: asId(j['id']),
        category: asText(j['category']).isEmpty ? 'Бусад' : asText(j['category']),
        text: asText(j['text']),
        createdAt: asText(j['createdAt']),
        status: asText(j['status']).isEmpty ? 'new' : asText(j['status']),
        reply: asText(j['reply']),
        repliedAt: j['repliedAt']?.toString(),
        repliedBy: asText(j['repliedBy']),
        seenAt: j['seenAt']?.toString(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'text': text,
        'createdAt': createdAt,
        'status': status,
        'reply': reply,
        'repliedAt': repliedAt,
        'repliedBy': repliedBy,
        'seenAt': seenAt,
      };
}

class Patient {
  Patient({
    required this.id,
    required this.name,
    required this.lmp,
    this.uuid = '',
    this.gender = 'unknown',
    this.dueOverride = '',
    this.phone = '',
    this.clinic = '',
    this.doctor = '',
    this.clinicId = '08',
    List<Visit>? visits,
    List<Medication>? medications,
    List<Appointment>? appointments,
    List<Measurement>? measurements,
    List<Symptom>? symptoms,
    List<KickLog>? kicks,
    List<MomTask>? tasks,
    List<Question>? questions,
    List<Referral>? referrals,
    Map<String, String>? protocolTasks,
  })  : visits = visits ?? [],
        medications = medications ?? [],
        appointments = appointments ?? [],
        measurements = measurements ?? [],
        symptoms = symptoms ?? [],
        kicks = kicks ?? [],
        tasks = tasks ?? [],
        questions = questions ?? [],
        referrals = referrals ?? [],
        protocolTasks = protocolTasks ?? {};

  String id;
  String uuid;
  String name;
  String lmp;
  String gender;
  String dueOverride;
  String phone;
  String clinic;
  String doctor;
  String clinicId;
  List<Visit> visits;
  List<Medication> medications;
  List<Appointment> appointments;
  List<Measurement> measurements;
  List<Symptom> symptoms;
  List<KickLog> kicks;
  List<MomTask> tasks;
  List<Question> questions;
  List<Referral> referrals;
  Map<String, String> protocolTasks;

  BabyTheme get babyTheme {
    if (gender == 'girl') return BabyTheme.girl;
    if (gender == 'boy') return BabyTheme.boy;
    return BabyTheme.unknown;
  }

  String get genderText =>
      gender == 'girl' ? 'Гүнж' : gender == 'boy' ? 'Ханхүү' : 'Одоогоор тодорхойгүй';

  String dueDate() {
    if (dueOverride.isNotEmpty) return dueOverride;
    return isoDate(shiftDays(parseIso(lmp), 280));
  }

  Gestation gestation([DateTime? now]) {
    final current = dateAtNoon(now ?? DateTime.now());
    int dd;
    if (dueOverride.isNotEmpty) {
      dd = (280 - daysBetween(current, parseIso(dueOverride))).clamp(0, 400);
    } else {
      dd = daysBetween(parseIso(lmp), current).clamp(0, 400);
    }
    return Gestation(
      total: dd,
      week: dd ~/ 7,
      day: dd % 7,
      remaining: (280 - dd).clamp(0, 280),
      trim: dd < 91 ? 1 : dd < 196 ? 2 : 3,
      pct: ((dd / 280) * 100).round().clamp(0, 100),
    );
  }

  Appointment? latestAppointment([DateTime? now]) {
    final today = isoDate(now ?? DateTime.now());
    final planned = appointments
        .where((a) => a.status == 'planned' && a.date.compareTo(today) >= 0)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return planned.isEmpty ? null : planned.first;
  }

  int unreadVisits() => visits.where((v) => !v.ack).length;

  int unreadAnswers() =>
      questions.where((q) => q.status == 'answered' && (q.seenAt == null || q.seenAt!.isEmpty)).length;

  Referral? latestReferral() {
    if (referrals.isEmpty) return null;
    final copy = [...referrals]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return copy.first;
  }

  List<Medication> medsForVisit(Visit v) {
    final byId = medications.where((m) => v.medicineIds.contains(m.id)).toList();
    if (byId.isNotEmpty) return byId;
    if (v.meds.trim().isEmpty) return [];
    return [
      Medication(
        id: 'legacy-${v.id}',
        visitId: v.id,
        visitTitle: v.title,
        name: v.meds,
      ),
    ];
  }

  String get apiId => uuid.isNotEmpty ? uuid : id;

  factory Patient.empty() => Patient(id: '', name: '', lmp: todayIso());

  factory Patient.fromJson(Map<String, dynamic> j) {
    final rawId = asId(j['id']);
    final code = asText(j['code']);
    final looksUuid = rawId.contains('-') && rawId.length > 20;
    return Patient(
      id: code.isNotEmpty ? code : rawId,
      uuid: looksUuid ? rawId : asText(j['uuid']),
      name: asText(j['name']),
      lmp: isoDay(j['lmp']).isEmpty ? todayIso() : isoDay(j['lmp']),
      gender: asText(j['gender']).isEmpty ? 'unknown' : asText(j['gender']),
      dueOverride: isoDay(j['dueOverride']),
      phone: asText(j['appPhone']).isEmpty ? asText(j['phone']) : asText(j['appPhone']),
      clinic: clinicName(j['clinic']),
      doctor: asText(j['doctor']),
      clinicId: asText(j['clinicId']).isEmpty ? '08' : asText(j['clinicId']),
      visits: ((j['visits'] as List?) ?? []).map((e) => Visit.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      medications: ((j['medications'] as List?) ?? []).map((e) => Medication.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      appointments: ((j['appointments'] as List?) ?? []).map((e) => Appointment.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      measurements: ((j['measurements'] as List?) ?? []).map((e) => Measurement.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      symptoms: ((j['symptoms'] as List?) ?? []).map((e) => Symptom.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      kicks: ((j['kicks'] as List?) ?? []).map((e) => KickLog.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      tasks: ((j['tasks'] as List?) ?? []).map((e) => MomTask.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      questions: ((j['questions'] as List?) ?? []).map((e) => Question.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      referrals: ((j['referrals'] as List?) ?? []).map((e) => Referral.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
      protocolTasks: ((j['protocolTasks'] as Map?) ?? {}).map((k, v) => MapEntry('$k', '$v')),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': uuid.isNotEmpty ? uuid : id,
        'uuid': uuid,
        'code': id,
        'name': name,
        'lmp': lmp,
        'gender': gender,
        'dueOverride': dueOverride,
        'phone': phone,
        'clinic': clinic,
        'doctor': doctor,
        'clinicId': clinicId,
        'visits': visits.map((e) => e.toJson()).toList(),
        'medications': medications.map((e) => e.toJson()).toList(),
        'appointments': appointments.map((e) => e.toJson()).toList(),
        'measurements': measurements.map((e) => e.toJson()).toList(),
        'symptoms': symptoms.map((e) => e.toJson()).toList(),
        'kicks': kicks.map((e) => e.toJson()).toList(),
        'tasks': tasks.map((e) => e.toJson()).toList(),
        'questions': questions.map((e) => e.toJson()).toList(),
        'referrals': referrals.map((e) => e.toJson()).toList(),
        'protocolTasks': protocolTasks,
      };
}
