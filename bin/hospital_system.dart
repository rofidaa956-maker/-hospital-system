import 'dart:io';

import '../lib/hospital.dart';

final HospitalSystem hospital = HospitalSystem();

String ask(String message) {
  stdout.write(message);
  return (stdin.readLineSync() ?? '').trim();
}

String readText(String message) {
  while (true) {
    final text = ask(message);
    if (text.isNotEmpty) return text;
    print('Please write something');
  }
}

int readInt(String message, {int min = 0, int max = 1000000}) {
  while (true) {
    final number = int.tryParse(ask(message));
    if (number == null) {
      print('Please write a number');
    } else if (number < min || number > max) {
      print('Number must be between $min and $max');
    } else {
      return number;
    }
  }
}

String? readOptionalText(String message) {
  final text = ask(message);
  return text.isEmpty ? null : text;
}

int? readOptionalInt(String message) {
  while (true) {
    final text = ask(message);
    if (text.isEmpty) return null;
    final number = int.tryParse(text);
    if (number != null) return number;
    print('Please write a number or leave it empty');
  }
}

double readAmount(String message) {
  while (true) {
    final number = double.tryParse(ask(message));
    if (number != null) return number;
    print('Please write a number');
  }
}

bool readYesNo(String message) {
  while (true) {
    final text = ask(message).toLowerCase();
    if (text == 'y') return true;
    if (text == 'n') return false;
    print('Write y or n');
  }
}

DateTime readDate() {
  while (true) {
    final year = readInt('Year: ', min: 2026, max: 2100);
    final month = readInt('Month (1-12): ', min: 1, max: 12);
    final day = readInt('Day (1-31): ', min: 1, max: 31);
    final hour = readInt('Hour (0-23): ', min: 0, max: 23);
    final minute = readInt('Minute (0-59): ', min: 0, max: 59);
    final date = DateTime(year, month, day, hour, minute);
    if (date.month == month) return date;
    print('This day does not exist, try again');
  }
}

void printMenu() {
  print('''

Hospital System
 1) Register patient
 2) Register doctor
 3) Show patients
 4) Show doctors
 5) Search
 6) Update patient
 7) Delete patient or doctor
 8) Doctor on/off duty
 9) Book appointment
10) Cancel appointment
11) Move appointment
12) Complete appointment
13) Show appointments
14) Check doctors availability
15) Add visit note
16) Show medical history
17) Bill and payment
18) Specialty groups
19) Report
20) Shallow and deep copy demos
 0) Exit''');
}

void main() {
  var running = true;

  while (running) {
    printMenu();
    final choice = readInt('Choose: ', min: 0, max: 20);

    switch (choice) {
      case 1:
        final id = readInt('Patient ID: ', min: 1);
        final name = readText('Name: ');
        final age = readInt('Age: ', min: 0, max: 130);
        final diagnosis = ask('Diagnosis (empty if none): ');
        hospital.addPatient(name, age, id, diagnosis);
        break;
      case 2:
        final id = readInt('Doctor ID: ', min: 1);
        final name = readText('Name: ');
        final age = readInt('Age: ', min: 0, max: 130);
        final specialty = readText('Specialty: ');
        hospital.addDoctor(name, age, id, specialty);
        break;
      case 3:
        hospital.showPatients();
        break;
      case 4:
        hospital.showDoctors();
        break;
      case 5:
        final type = readInt('1) Patients 2) Doctors 3) Appointments: ',
            min: 1, max: 3);
        final word = readText('Search word: ');
        if (type == 1) {
          hospital.searchPatients(word);
        } else if (type == 2) {
          hospital.searchDoctors(word);
        } else {
          hospital.searchAppointments(word);
        }
        break;
      case 6:
        final id = readInt('Patient ID: ', min: 1);
        print('Leave empty to keep the old value');
        final name = readOptionalText('New name: ');
        final age = readOptionalInt('New age: ');
        final diagnosis = readOptionalText('New diagnosis: ');
        hospital.updatePatient(id, name, age, diagnosis);
        break;
      case 7:
        final type = readInt('1) Patient 2) Doctor: ', min: 1, max: 2);
        final id = readInt('ID: ', min: 1);
        if (readYesNo('Are you sure? (y/n): ')) {
          if (type == 1) {
            hospital.deletePatient(id);
          } else {
            hospital.deleteDoctor(id);
          }
        }
        break;
      case 8:
        final id = readInt('Doctor ID: ', min: 1);
        final onDuty = readYesNo('On duty? (y/n): ');
        hospital.setDuty(id, onDuty);
        break;
      case 9:
        final doctorId = readInt('Doctor ID: ', min: 1);
        final patientId = readInt('Patient ID: ', min: 1);
        final date = readDate();
        hospital.bookAppointment(doctorId, patientId, date);
        break;
      case 10:
        final id = readInt('Appointment ID: ', min: 1);
        hospital.changeStatus(id, 'cancelled');
        break;
      case 11:
        final id = readInt('Appointment ID: ', min: 1);
        final date = readDate();
        hospital.moveAppointment(id, date);
        break;
      case 12:
        final id = readInt('Appointment ID: ', min: 1);
        hospital.changeStatus(id, 'completed');
        break;
      case 13:
        hospital.showAppointments();
        break;
      case 14:
        hospital.checkDoctors(readDate());
        break;
      case 15:
        final patientId = readInt('Patient ID: ', min: 1);
        final doctorId = readInt('Doctor ID: ', min: 1);
        final note = readText('Note: ');
        hospital.addNote(patientId, doctorId, note);
        break;
      case 16:
        hospital.showHistory(readInt('Patient ID: ', min: 1));
        break;
      case 17:
        final id = readInt('Patient ID: ', min: 1);
        if (hospital.showBill(id) && readYesNo('Pay now? (y/n): ')) {
          hospital.payBill(id, readAmount('Amount: '));
        }
        break;
      case 18:
        hospital.showSpecialties();
        if (readYesNo('Add a new group? (y/n): ')) {
          final text = readText('Specialties separated by commas: ');
          final group = <String>{};
          for (final part in text.split(',')) {
            if (part.trim().isNotEmpty) group.add(part.trim());
          }
          hospital.addSpecialtyGroup(group);
        }
        break;
      case 19:
        hospital.report();
        break;
      case 20:
        hospital.demoList();
        hospital.demoMap();
        hospital.demoSet();
        break;
      case 0:
        running = false;
        print('Bye');
        break;
    }
  }
}