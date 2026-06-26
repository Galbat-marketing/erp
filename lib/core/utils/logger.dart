import 'package:logger/logger.dart';

/// Logger central de la app. En `release` solo muestra warnings/errores.
final Logger appLogger = Logger(
  printer: PrettyPrinter(
    methodCount: 1,
    errorMethodCount: 5,
    lineLength: 100,
    colors: true,
    printEmojis: true,
  ),
);
