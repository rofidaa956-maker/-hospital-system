import 'person.dart';

class Doctor extends Person {
  static int totalDoctors = 0;

  String _specialty = '';
  bool onDuty = true;

  Doctor(String name, int age, int id, String specialty)
      : super(name, age, id) {
    this.specialty = specialty; 
    totalDoctors++;
  }

  String get specialty => _specialty;

  set specialty(String value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('Specialty cannot be empty.');
    }
    _specialty = value.trim();
  }

  @override
  void displayInfo() {
    print('[${getRole()}] ID: $id | Name: $name | Age: $age | '
        'Specialty: $specialty | ${onDuty ? 'On duty' : 'Off duty'}');
  }

  @override
  String getRole() => 'Doctor';
}