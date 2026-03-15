import 'dart:io';
import 'dart:convert';

class Student {
  String name;
  Map<String, int> grades;

  Student(this.name, this.grades);
}

class GradeAnalyzer {
  List<Student> students;

  GradeAnalyzer(this.students);

  void analyze() {
    Set<String> subjects = {};
    for (var s in students) {
      subjects.addAll(s.grades.keys);
    }

    print('\nТАБЛИЦА: КАТЕГОРИИ СТУДЕНТОВ');
    print('+' + '-' * 22 + '+' + '-' * 15 + '+' + '-' * 35 + '+');
    print('| Категория            | Средний балл  | Имена студентов                   |');
    print('+' + '-' * 22 + '+' + '-' * 15 + '+' + '-' * 35 + '+');

    List<String> excellent = [];
    List<String> good = [];
    List<String> others = [];

    for (var s in students) {
      double sum = 0;
      s.grades.values.forEach((v) => sum += v);
      double avg = s.grades.isEmpty ? 0 : sum / s.grades.length;
      String info = '${s.name} (${avg.toStringAsFixed(1)})';
      
      if (avg >= 4.5) {
        excellent.add(info);
      } else if (avg >= 3.5) {
        good.add(info);
      } else {
        others.add(info);
      }
    }
    print('| Отличники (>=4.5)    | 4.5 - 5.0     | ${excellent.join(", ").padRight(33)} |');
    print('| Хорошисты (3.5-4.5)  | 3.5 - 4.4     | ${good.join(", ").padRight(33)} |');
    print('| Остальные            | < 3.5         | ${others.join(", ").padRight(33)} |');
    print('+' + '-' * 22 + '+' + '-' * 15 + '+' + '-' * 35 + '+');

    print('\nТАБЛИЦА: СТАТИСТИКА ОЦЕНОК В ЖУРНАЛЕ');
    print('+' * 25);
    print('| Оценка | Количество     |');
    print('+' * 25);
    Map<int, int> gradeCounts = {2: 0, 3: 0, 4: 0, 5: 0};
    for (var s in students) {
      for (var g in s.grades.values) {
        if (gradeCounts.containsKey(g)) gradeCounts[g] = gradeCounts[g]! + 1;
      }
    }
    gradeCounts.forEach((grade, count) {
      print('| ${grade.toString().padRight(6)} | ${count.toString().padRight(14)} |');
    });
    print('+' * 25);

    print('\nТАБЛИЦА: ОТЛИЧНИКИ ПО ПРЕДМЕТАМ');
    print('+' + '-' * 20 + '+' + '-' * 40 + '+');
    print('| Предмет            | Студенты с оценкой 5                   |');
    print('+' + '-' * 20 + '+' + '-' * 40 + '+');
    for (var sub in subjects) {
      List<String> names = [];
      for (var s in students) {
        if (s.grades[sub] == 5) names.add(s.name);
      }
      print('| ${sub.padRight(18)} | ${names.isEmpty ? "-" : names.join(", ").padRight(38)} |');
    }
    print('+' + '-' * 20 + '+' + '-' * 40 + '+');

    print('\nТАБЛИЦА: ПРЕДМЕТЫ БЕЗ ЕДИНОЙ ДВОЙКИ');
    print('+' + '-' * 63 + '+');
    List<String> cleanSubjects = [];
    for (var sub in subjects) {
      bool hasTwo = false;
      for (var s in students) {
        if (s.grades[sub] == 2) { hasTwo = true; break; }
      }
      if (!hasTwo) cleanSubjects.add(sub);
    }
    print('| Список: ${cleanSubjects.join(", ").padRight(53)} |');
    print('+' + '-' * 63 + '+');

    print('\nТАБЛИЦА: ПРЕДМЕТ С НАИБОЛЬШИМ КОЛИЧЕСТВОМ ДВОЕК');
    print('+' + '-' * 20 + '+' + '-' * 15 + '+');
    String worstSub = 'Нет';
    int maxTwos = 0;
    for (var sub in subjects) {
      int count = 0;
      for (var s in students) {
        if (s.grades[sub] == 2) count++;
      }
      if (count > maxTwos) {
        maxTwos = count;
        worstSub = sub;
      }
    }
    print('| ${worstSub.padRight(18)} | Двоек: $maxTwos'.padRight(34) + ' |');
    print('+' + '-' * 20 + '+' + '-' * 15 + '+');

    print('\nТАБЛИЦА: СТУДЕНТЫ С НАИБОЛЬШИМ КОЛИЧЕСТВОМ ПЯТЕРОК');
    print('+' + '-' * 20 + '+' + '-' * 15 + '+');
    int topFives = 0;
    for (var s in students) {
      int c = 0;
      s.grades.values.forEach((v) { if (v == 5) c++; });
      if (c > topFives) topFives = c;
    }
    if (topFives > 0) {
      for (var s in students) {
        int c = 0;
        s.grades.values.forEach((v) { if (v == 5) c++; });
        if (c == topFives) {
          print('| ${s.name.padRight(18)} | Пятерок: $topFives'.padRight(34) + ' |');
        }
      }
    } else {
      print('| Нет                | 0              |');
    }
    print('+' + '-' * 20 + '+' + '-' * 15 + '+');

    print('\nТАБЛИЦА: ПРЕДМЕТЫ С ОЦЕНКОЙ НИЖЕ 4');
    print('+' + '-' * 15 + '+' + '-' * 8 + '+' + '-' * 40 + '+');
    print('| Студент       | Кол-во | Список предметов                       |');
    print('+' + '-' * 15 + '+' + '-' * 8 + '+' + '-' * 40 + '+');
    for (var s in students) {
      List<String> low = [];
      s.grades.forEach((sub, grade) {
        if (grade < 4) low.add('$sub ($grade)');
      });
      if (low.isNotEmpty) {
        print('| ${s.name.padRight(13)} | ${low.length.toString().padRight(6)} | ${low.join(", ").padRight(38)} |');
      }
    }
    print('+' + '-' * 15 + '+' + '-' * 8 + '+' + '-' * 40 + '+');

    print('\nТАБЛИЦА: ВСЕ ПАРЫ (СТУДЕНТ - ПРЕДМЕТ) НА "5"');
    print('+' + '-' * 20 + '+' + '-' * 20 + '+');
    print('| Студент            | Предмет            |');
    print('+' + '-' * 20 + '+' + '-' * 20 + '+');
    for (var s in students) {
      s.grades.forEach((sub, grade) {
        if (grade == 5) {
          print('| ${s.name.padRight(18)} | ${sub.padRight(18)} |');
        }
      });
    }
    print('+' + '-' * 20 + '+' + '-' * 20 + '+');
  }
}

void main() {
  List<Student> students = [];
  print('ВЫБЕРИТЕ РЕЖИМ: 1 - Демо, 2 - Ввод');
  String choice = stdin.readLineSync(encoding: utf8) ?? '1';

  if (choice == '2') {
    stdout.write('Количество предметов: ');
    int subCount = int.parse(stdin.readLineSync(encoding: utf8) ?? '0');
    List<String> subs = [];
    for (int i = 0; i < subCount; i++) {
      stdout.write('Предмет ${i + 1}: ');
      subs.add(stdin.readLineSync(encoding: utf8) ?? '');
    }
    stdout.write('Количество студентов: ');
    int stuCount = int.parse(stdin.readLineSync(encoding: utf8) ?? '0');
    for (int i = 0; i < stuCount; i++) {
      stdout.write('Имя студента ${i + 1}: ');
      String name = stdin.readLineSync(encoding: utf8) ?? '';
      Map<String, int> g = {};
      for (var sub in subs) {
        stdout.write('Оценка по $sub: ');
        g[sub] = int.parse(stdin.readLineSync(encoding: utf8) ?? '0');
      }
      students.add(Student(name, g));
    }
  } else {
    students = [
      Student('Иван', {'Математика': 5, 'Физика': 4, 'История': 5}),
      Student('Анна', {'Математика': 5, 'Физика': 5, 'История': 5}),
      Student('Петр', {'Математика': 3, 'Физика': 2, 'История': 3}),
      Student('Мария', {'Математика': 4, 'Физика': 3, 'История': 4}),
      Student('Олег', {'Математика': 2, 'Физика': 2, 'История': 2}),
    ];
  }

  if (students.isNotEmpty) {
    GradeAnalyzer(students).analyze();
  }
}