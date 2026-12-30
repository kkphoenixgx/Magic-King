import 'package:flutter/services.dart';

/// Contrato explícito do controlador de orientações permitidas durante e após a
/// batalha na `FieldScreen`.
abstract interface class IFieldOrientationController {
  /// Libera as orientações suportadas em batalha (`portraitUp`,
  /// `landscapeLeft` e `landscapeRight`).
  Future<void> allowBattleOrientations();

  /// Restaura o travamento estrito em landscape (`landscapeLeft` e
  /// `landscapeRight`) ao retornar ao lobby/Home.
  Future<void> lockLandscapeOnly();
}

/// Implementação padrão ligada ao [SystemChrome] do Flutter.
class SystemFieldOrientationController implements IFieldOrientationController {
  const SystemFieldOrientationController();

  @override
  Future<void> allowBattleOrientations() {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  Future<void> lockLandscapeOnly() {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }
}

/// Implementação nula determinística para testes unitários e de widget.
class NoopFieldOrientationController implements IFieldOrientationController {
  const NoopFieldOrientationController();

  @override
  Future<void> allowBattleOrientations() => Future<void>.value();

  @override
  Future<void> lockLandscapeOnly() => Future<void>.value();
}
