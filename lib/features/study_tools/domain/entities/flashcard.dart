import 'package:equatable/equatable.dart';

/// A study flashcard with a front prompt and back answer (F3.3).
class Flashcard extends Equatable {
  const Flashcard({required this.front, required this.back});

  final String front;
  final String back;

  @override
  List<Object?> get props => [front, back];
}
