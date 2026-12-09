import 'package:equatable/equatable.dart';

/// A one-shot message a cubit wants the UI to show (toast / snackbar).
///
/// Every instance has a unique [id], so emitting the *same text twice* still
/// produces a state change and a `BlocListener` fires both times.
class UiMessage extends Equatable {
  UiMessage._(this.text, {required this.isError}) : id = _nextId++;

  factory UiMessage.info(String text) => UiMessage._(text, isError: false);

  factory UiMessage.error(String text) => UiMessage._(text, isError: true);

  static int _nextId = 0;

  final int id;
  final String text;
  final bool isError;

  @override
  List<Object?> get props => [id];
}
