import 'models/appointment.dart';
import 'models/doctor.dart';
import 'models/patient.dart';

class HospitalSystem {
  final List<Patient> _patients = [];
  final List<Doctor> _doctors = [];
  final List<Appointment> _appointments = [];
  final Map<int, Map<String, String>> _patientRecords = {};
  final Set<Set<String>> _doctorSpecialties = {};
  int _nextAppointmentId = 1;

  Patient? getPatient(int id) {
    for (final p in _patients) {
      if (p.id == id) return p;
    }
    return null;
  }

  Doctor? getDoctor(int id) {
    for (final d in _doctors) {
      if (d.id == id) return d;
    }
    return null;
  }

  Appointment? getAppointment(int id) {
    for (final a in _appointments) {
      if (a.id == id) return a;
    }
    return null;
  }

  void saveRecord(Patient p) {
    _patientRecords[p.id] = {
      'name': p.name,
      'age': p.age.toString(),
      'diagnosis': p.diagnosis,
      'visits': p.medicalHistory.length.toString(),
    };
  }

  String? findSpecialty(String specialty) {
    for (final group in _doctorSpecialties) {
      for (final s in group) {
        if (s.toLowerCase() == specialty.trim().toLowerCase()) return s;
      }
    }
    return null;
  }

  String addSpecialty(String specialty) {
    final old = findSpecialty(specialty);
    if (old != null) return old;
    _doctorSpecialties.add({specialty.trim()});
    return specialty.trim();
  }

  void addSpecialtyGroup(Set<String> group) {
    if (group.isEmpty) {
      print('Group is empty');
      return;
    }
    for (final s in group) {
      if (findSpecialty(s) != null) {
        print('$s already exists');
        return;
      }
    }
    _doctorSpecialties.add(group);
    print('Group added');
  }

  void showSpecialties() {
    if (_doctorSpecialties.isEmpty) {
      print('No specialties yet');
      return;
    }
    var number = 1;
    for (final group in _doctorSpecialties) {
      print('Group $number: ${group.join(', ')}');
      number++;
    }
  }

  void addPatient(String name, int age, int id, String diagnosis) {
    if (getPatient(id) != null) {
      print('This patient ID is already used');
      return;
    }
    try {
      Patient patient;
      if (diagnosis.isEmpty) {
        patient = Patient.newPatient(name, age, id);
      } else {
        patient = Patient(name: name, age: age, id: id, diagnosis: diagnosis);
      }
      _patients.add(patient);
      saveRecord(patient);
      print('Patient added');
    } on ArgumentError catch (e) {
      print('Error: ${e.message}');
    }
  }

  void showPatients() {
    if (_patients.isEmpty) {
      print('No patients');
      return;
    }
    for (final p in _patients) {
      p.displayInfo();
    }
  }

  void searchPatients(String word) {
    final w = word.toLowerCase();
    var found = false;
    for (final p in _patients) {
      if (p.name.toLowerCase().contains(w) ||
          p.id.toString() == w ||
          p.diagnosis.toLowerCase().contains(w)) {
        p.displayInfo();
        found = true;
      }
    }
    if (!found) print('Nothing found');
  }

  void updatePatient(int id, String? name, int? age, String? diagnosis) {
    final p = getPatient(id);
    if (p == null) {
      print('Patient not found');
      return;
    }
    try {
      if (name != null) p.name = name;
      if (age != null) p.age = age;
      if (diagnosis != null) p.diagnosis = diagnosis;
      saveRecord(p);
      print('Patient updated');
    } on ArgumentError catch (e) {
      print('Error: ${e.message}');
    }
  }

  void deletePatient(int id) {
    final p = getPatient(id);
    if (p == null) {
      print('Patient not found');
      return;
    }
    _patients.remove(p);
    _patientRecords.remove(id);
    _appointments.removeWhere((a) => a.patient.id == id);
    Patient.totalPatients--;
    print('Patient deleted');
  }

  void addDoctor(String name, int age, int id, String specialty) {
    if (getDoctor(id) != null) {
      print('This doctor ID is already used');
      return;
    }
    try {
      final doctor = Doctor(name, age, id, specialty);
      doctor.specialty = addSpecialty(specialty);
      _doctors.add(doctor);
      print('Doctor added');
    } on ArgumentError catch (e) {
      print('Error: ${e.message}');
    }
  }

  void showDoctors() {
    if (_doctors.isEmpty) {
      print('No doctors');
      return;
    }
    for (final d in _doctors) {
      d.displayInfo();
    }
  }

  void searchDoctors(String word) {
    final w = word.toLowerCase();
    var found = false;
    for (final d in _doctors) {
      if (d.name.toLowerCase().contains(w) ||
          d.id.toString() == w ||
          d.specialty.toLowerCase().contains(w)) {
        d.displayInfo();
        found = true;
      }
    }
    if (!found) print('Nothing found');
  }

  void deleteDoctor(int id) {
    final d = getDoctor(id);
    if (d == null) {
      print('Doctor not found');
      return;
    }
    _doctors.remove(d);
    _appointments.removeWhere((a) => a.doctor.id == id);
    Doctor.totalDoctors--;
    print('Doctor deleted');
  }

  void setDuty(int id, bool onDuty) {
    final d = getDoctor(id);
    if (d == null) {
      print('Doctor not found');
      return;
    }
    d.onDuty = onDuty;
    print('Done');
  }

  String? hasConflict(Doctor doctor, Patient patient, DateTime date, int skipId) {
    for (final a in _appointments) {
      if (a.id == skipId || a.status != 'scheduled') continue;
      if (a.date.difference(date).inMinutes.abs() < 30) {
        if (a.doctor.id == doctor.id) {
          return 'Doctor is busy at ${a.dateText}';
        }
        if (a.patient.id == patient.id) {
          return 'Patient already has an appointment at ${a.dateText}';
        }
      }
    }
    return null;
  }

  void bookAppointment(int doctorId, int patientId, DateTime date) {
    final doctor = getDoctor(doctorId);
    final patient = getPatient(patientId);
    if (doctor == null || patient == null) {
      print('Doctor or patient not found');
      return;
    }
    if (!doctor.onDuty) {
      print('Doctor is off duty');
      return;
    }
    if (!date.isAfter(DateTime.now())) {
      print('Date must be in the future');
      return;
    }
    final problem = hasConflict(doctor, patient, date, 0);
    if (problem != null) {
      print(problem);
      return;
    }
    final appointment = Appointment(_nextAppointmentId, doctor, patient, date);
    _nextAppointmentId++;
    _appointments.add(appointment);
    print('Appointment booked, ID: ${appointment.id}');
  }

  void changeStatus(int id, String newStatus) {
    final a = getAppointment(id);
    if (a == null) {
      print('Appointment not found');
      return;
    }
    if (a.status != 'scheduled') {
      print('This appointment is already ${a.status}');
      return;
    }
    a.status = newStatus;
    print('Appointment is now $newStatus');
  }

  void moveAppointment(int id, DateTime newDate) {
    final a = getAppointment(id);
    if (a == null) {
      print('Appointment not found');
      return;
    }
    if (a.status != 'scheduled') {
      print('This appointment is already ${a.status}');
      return;
    }
    if (!newDate.isAfter(DateTime.now())) {
      print('Date must be in the future');
      return;
    }
    final problem = hasConflict(a.doctor, a.patient, newDate, a.id);
    if (problem != null) {
      print(problem);
      return;
    }
    a.date = newDate;
    print('Appointment moved to ${a.dateText}');
  }

  void showAppointments() {
    if (_appointments.isEmpty) {
      print('No appointments');
      return;
    }
    for (final a in _appointments) {
      a.displayInfo();
    }
  }

  void searchAppointments(String word) {
    final w = word.toLowerCase();
    var found = false;
    for (final a in _appointments) {
      if (a.id.toString() == w ||
          a.patient.name.toLowerCase().contains(w) ||
          a.doctor.name.toLowerCase().contains(w) ||
          a.status.contains(w) ||
          a.dateText.contains(w)) {
        a.displayInfo();
        found = true;
      }
    }
    if (!found) print('Nothing found');
  }

  void checkDoctors(DateTime date) {
    if (_doctors.isEmpty) {
      print('No doctors');
      return;
    }
    for (final d in _doctors) {
      var state = 'Available';
      if (!d.onDuty) {
        state = 'Off duty';
      } else {
        for (final a in _appointments) {
          if (a.doctor.id == d.id &&
              a.status == 'scheduled' &&
              a.date.difference(date).inMinutes.abs() < 30) {
            state = 'Busy';
          }
        }
      }
      print('Dr. ${d.name} (${d.specialty}): $state');
    }
  }

  void addNote(int patientId, int doctorId, String note) {
    final patient = getPatient(patientId);
    final doctor = getDoctor(doctorId);
    if (patient == null || doctor == null) {
      print('Patient or doctor not found');
      return;
    }
    final today = DateTime.now().toString().substring(0, 16);
    patient.addVisit(today, 'Dr. ${doctor.name}', note);
    saveRecord(patient);
    print('Note saved');
  }

  void showHistory(int patientId) {
    final patient = getPatient(patientId);
    if (patient == null) {
      print('Patient not found');
      return;
    }
    if (patient.medicalHistory.isEmpty) {
      print('No visits yet');
    }
    for (final visit in patient.medicalHistory) {
      print('${visit[0]} | ${visit[1]} | ${visit[2]}');
    }
  }

  bool showBill(int patientId) {
    final patient = getPatient(patientId);
    if (patient == null) {
      print('Patient not found');
      return false;
    }
    print(patient.paymentDetails());
    return true;
  }

  void payBill(int patientId, double amount) {
    final patient = getPatient(patientId);
    if (patient == null) {
      print('Patient not found');
      return;
    }
    try {
      patient.pay(amount);
      print('Payment done');
      print(patient.paymentDetails());
    } on ArgumentError catch (e) {
      print('Error: ${e.message}');
    }
  }

  void report() {
    print('Patients: ${Patient.totalPatients}');
    print('Doctors: ${Doctor.totalDoctors}');

    var scheduled = 0;
    var completed = 0;
    var cancelled = 0;
    for (final a in _appointments) {
      if (a.status == 'scheduled') scheduled++;
      if (a.status == 'completed') completed++;
      if (a.status == 'cancelled') cancelled++;
    }
    print('Scheduled: $scheduled, completed: $completed, cancelled: $cancelled');

    double billed = 0;
    double paid = 0;
    for (final p in _patients) {
      billed += p.calculateBill();
      paid += p.paid;
    }
    print('Total billed: $billed');
    print('Total paid: $paid');

    print('Patient records:');
    _patientRecords.forEach((id, record) {
      print('$id -> $record');
    });
  }

  void printAll(String title, dynamic original, dynamic shallow, dynamic deep) {
    print('\n$title');
    print('Original: $original');
    print('Shallow : $shallow');
    print('Deep    : $deep');
  }

  void demoList() {
    print('\nList<List<String>> medicalHistory');
    final List<List<String>> original = [
      ['2026-01-10', 'Dr. Sara', 'Fever'],
      ['2026-02-05', 'Dr. Omar', 'Checkup'],
    ];
    final List<List<String>> shallow = List.from(original);
    final List<List<String>> deep = [];
    for (final visit in original) {
      deep.add(List<String>.from(visit));
    }
    printAll('Before changes', original, shallow, deep);

    shallow[0].add('SHALLOW-CHANGE');
    printAll('After changing the shallow copy', original, shallow, deep);

    deep[1].add('DEEP-CHANGE');
    printAll('After changing the deep copy', original, shallow, deep);

    print('\nWhy: the shallow copy uses the same inner lists as the original, '
        'so a change shows in both. The deep copy has its own inner lists.');
  }

  void demoMap() {
    print('\nMap<int, Map<String, String>> patientRecords');
    final Map<int, Map<String, String>> original = {
      1: {'name': 'Ali', 'diagnosis': 'Flu'},
      2: {'name': 'Mona', 'diagnosis': 'Asthma'},
    };
    final Map<int, Map<String, String>> shallow = Map.from(original);
    final Map<int, Map<String, String>> deep = {};
    original.forEach((id, record) {
      deep[id] = Map<String, String>.from(record);
    });
    printAll('Before changes', original, shallow, deep);

    shallow[1]!['diagnosis'] = 'SHALLOW-CHANGE';
    printAll('After changing the shallow copy', original, shallow, deep);

    deep[2]!['diagnosis'] = 'DEEP-CHANGE';
    printAll('After changing the deep copy', original, shallow, deep);

    print('\nWhy: the shallow copy uses the same inner maps as the original, '
        'so a change shows in both. The deep copy has its own inner maps.');
  }

  void demoSet() {
    print('\nSet<Set<String>> doctorSpecialties');
    final Set<Set<String>> original = {
      {'Cardiology', 'Heart Surgery'},
      {'Neurology'},
    };
    final Set<Set<String>> shallow = Set.from(original);
    final Set<Set<String>> deep = {};
    for (final group in original) {
      deep.add(Set<String>.from(group));
    }
    printAll('Before changes', original, shallow, deep);

    shallow.first.add('SHALLOW-CHANGE');
    printAll('After changing the shallow copy', original, shallow, deep);

    deep.last.add('DEEP-CHANGE');
    printAll('After changing the deep copy', original, shallow, deep);

    print('\nWhy: the shallow copy uses the same inner sets as the original, '
        'so a change shows in both. The deep copy has its own inner sets.');
  }
}