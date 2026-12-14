---
title: Programmation Asynchrone en Dart
labels: [Dart, Async, Flutter]
---

# Programmation Asynchrone en Dart

Dart est un langage mono-thread basé sur une boucle d'événements (*event loop*). Pour éviter de bloquer l'interface utilisateur lors d'opérations lentes (réseau, lecture disque, base de données), on utilise `Future`, `async` et `await`.

## 1. Utiliser `Future`, `async` et `await`

Une fonction marquée `async` retourne toujours un `Future<T>`. Le mot-clé `await` suspend l'exécution locale jusqu'à la résolution du `Future`.

```dart
Future<String> fetchCourseTitle(String courseId) async {
  await Future<void>.delayed(const Duration(milliseconds: 300));
  return 'Architecture Flutter ($courseId)';
}

Future<void> displayCourse() async {
  try {
    final title = await fetchCourseTitle('flutter-101');
    print('Cours chargé : $title');
  } on Exception catch (error) {
    print('Erreur lors du chargement du cours : $error');
  }
}
```

## 2. Exécuter plusieurs tâches en parallèle avec `Future.wait`

Lorsque plusieurs appels asynchrones sont indépendants, lancez-les en parallèle plutôt que séquentiellement afin de réduire le temps total d'attente.

```dart
Future<List<String>> loadDashboardData() async {
  final results = await Future.wait<String>([
    fetchCourseTitle('dart-async'),
    fetchCourseTitle('spring-boot-rest'),
    fetchCourseTitle('sql-joins'),
  ]);
  return results;
}
```

## 3. Bonnes pratiques

- Toujours typer explicitement les `Future<T>` (éviter `Future` brut).
- Gérer systématiquement les erreurs avec `try / catch`.
- Vérifier `context.mounted` avant d'utiliser un `BuildContext` après un `await` dans un widget Flutter.
