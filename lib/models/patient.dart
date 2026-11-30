import 'billable.dart';
import 'person.dart';

class Patient extends Person implements Billable {
  static int totalPatients = 0;
  static const double visitFee = 200.0;

  String diagnosis;
  final List<List<String>> medicalHistory;
  double _paid = 0.0;

  Patient({
    required String name,
    required int age,
    required int id,
    this.diagnosis = 'Not diagnosed yet',
    List<List<String>>? medicalHistory,
  })  : medicalHistory = medicalHistory ?? <List<String>>[],
        super(name, age, id) {
    totalPatients++;
  }

  Patient.newPatient(String name, int age, int id)
      : this(name: name, age: age, id: id);

  void addVisit(String date, String doctorName, String note) {
    medicalHistory.add([date, doctorName, note]);
  }

  double get paid => _paid;
  double get remaining => calculateBill() - _paid;

  @override
  double calculateBill() => medicalHistory.length * visitFee;

  void pay(double amount) {
    if (amount <= 0 || amount > remaining) {
      throw ArgumentError('Wrong amount');
    }
    _paid += amount;
  }

  @override
  String paymentDetails() {
    return 'Patient: $name\n'
        'Visits: ${medicalHistory.length}\n'
        'Total bill: ${calculateBill()}\n'
        'Paid: $_paid\n'
        'Remaining: $remaining';
  }

  @override
  void displayInfo() {
    print('Patient | ID: $id | Name: $name | Age: $age | '
        'Diagnosis: $diagnosis | Visits: ${medicalHistory.length}');
  }

  @override
  String getRole() => 'Patient';
}