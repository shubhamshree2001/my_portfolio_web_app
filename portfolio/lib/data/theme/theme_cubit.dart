import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Light or dark mode. Follows the device until the visitor picks one.
class ThemeCubit extends Cubit<ThemeMode> {
  /// Called with the visitor's choice so it can be remembered.
  final void Function(bool dark)? onPicked;

  /// [savedDark] is the choice from an earlier visit, if there was one.
  ThemeCubit({bool? savedDark, this.onPicked})
      : super(switch (savedDark) {
          null => ThemeMode.system,
          true => ThemeMode.dark,
          false => ThemeMode.light,
        });

  void pick({required bool dark}) {
    emit(dark ? ThemeMode.dark : ThemeMode.light);
    onPicked?.call(dark);
  }
}
