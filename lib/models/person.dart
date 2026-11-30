abstract class Person {
  String _name = '';
  int _age = 0;
  int _id = 0;

  Person(String name, int age, int id) {
    this.name = name;
    this.age = age;
    this.id = id;
  }

  String get name => _name;
  int get age => _age;
  int get id => _id;

  set name(String value) {
    if (value.trim().isEmpty) {
      throw ArgumentError('Name is empty');
    }
    _name = value.trim();
  }

  set age(int value) {
    if (value < 0 || value > 130) {
      throw ArgumentError('Age must be between 0 and 130');
    }
    _age = value;
  }

  set id(int value) {
    if (value <= 0) {
      throw ArgumentError('ID must be more than 0');
    }
    _id = value;
  }

  void displayInfo();
  String getRole();
}