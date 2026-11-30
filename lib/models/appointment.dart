import 'doctor.dart';
import 'patient.dart';

class Appointment {
  final int id;
  final Doctor doctor;
  final Patient patient;
  DateTime date;
  String status;

  Appointment(this.id, this.doctor, this.patient, this.date,
      {this.status = 'scheduled'});

  String get dateText => date.toString().substring(0, 16);

  void displayInfo() {
    print('Appointment $id | Dr. ${doctor.name} (${doctor.specialty}) '
        'with ${patient.name} | $dateText | $status');
  }
}