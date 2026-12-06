import 'dart:io';

import 'package:hasty/cli.dart';

Future<void> main(List<String> args) async {
  final code = await runHastyCli(args);
  if (code != 0) exit(code);
}
