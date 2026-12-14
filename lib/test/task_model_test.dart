import 'package:campus_task/models/task.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Task Model', () {
    test('toggle inverse la valeur de done sans modifier le titre ni l id', () {
      const Task initial = Task(id: '1', title: 'Réviser Flutter');
      final Task toggled = initial.toggle();

      expect(toggled.id, '1');
      expect(toggled.title, 'Réviser Flutter');
      expect(toggled.done, isTrue);
      expect(toggled.toggle().done, isFalse);
    });

    test('fromJson et toJson sérialisent et désérialisent correctement', () {
      final Task fromApi = Task.fromJson(<String, dynamic>{
        'id': 42,
        'title': 'Tester API',
        'completed': true,
      });

      expect(fromApi.id, '42');
      expect(fromApi.title, 'Tester API');
      expect(fromApi.done, isTrue);

      expect(fromApi.toJson(), <String, dynamic>{
        'id': '42',
        'title': 'Tester API',
        'done': true,
      });
    });
  });
}