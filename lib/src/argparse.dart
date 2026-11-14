import 'dart:math';

// ignore_for_file: type_literal_in_constant_pattern

final class Parser {
  final Map<String, dynamic> _parsed = {};
  final Map<String, Type?> _types = {};
  final Map<String, String> _registered = {};
  final Map<String, dynamic> _defaults = {};
  final Map<String, String> _aliasToCanonical = {};
  final Map<String, List<String>> _aliases = {};
  final List<String> _rest = [];
  bool _extrasAllowed = false;

  /// Registers the given [name] as a valid flag along with its [description].
  ///
  /// - If [type] is specified, the flag expects an argument of that type.
  /// - If [defaultsTo] is specified, it is used when the flag is not passed.
  /// - Optional [aliases] (e.g. `['-o', 'output']`) map alternative spellings
  ///   to [name].
  void register(
    String name,
    String description, {
    Type? type,
    dynamic defaultsTo,
    List<String> aliases = const [],
  }) {
    _registered[name] = description;
    _types[name] = type;
    if (defaultsTo != null) {
      _defaults[name] = defaultsTo;
    }
    _aliases[name] = List.of(aliases);
    for (final alias in aliases) {
      _aliasToCanonical[alias] = name;
    }
  }

  String? _resolveKey(String raw) {
    if (_registered.containsKey(raw)) return raw;
    return _aliasToCanonical[raw];
  }

  void parse(List<String> args) {
    _parsed.clear();
    _rest.clear();
    _extrasAllowed = false;

    for (int i = 0; i < args.length; i++) {
      if (args[i] == "--") {
        _extrasAllowed = true;
        continue;
      }
      if (_extrasAllowed) {
        _rest.add(args[i]);
        continue;
      }

      String item = args[i];
      String? rawVal;
      final eqIdx = item.indexOf("=");
      final colonIdx = item.indexOf(":");
      final splitIdx = (eqIdx != -1 && colonIdx != -1)
          ? min(eqIdx, colonIdx)
          : (eqIdx != -1 ? eqIdx : colonIdx);
      if (splitIdx != -1) {
        rawVal = item.substring(splitIdx + 1);
        item = item.substring(0, splitIdx);
      }

      final canonical = _resolveKey(item);
      if (canonical == null) {
        throw ArgParseException("Unknown flag '$item'.");
      }

      final expectedType = _types[canonical];
      dynamic val = rawVal;

      // Check any flag arguments that were split from '=' or ':'.
      if (rawVal != null && expectedType != null) {
        val = convertType(rawVal, expectedType);
        if (val == null) {
          throw ArgParseException(
            "Provided argument for flag '$item' doesn't match expected type `$expectedType`.",
          );
        }
      }

      if (rawVal == null && expectedType != null) {
        if (i >= args.length - 1 || _resolveKey(args[i + 1]) != null) {
          throw ArgParseException(
            "Unsupplied argument of type `$expectedType` for flag '$item'.",
          );
        } else {
          final next = args[i + 1];
          val = convertType(next, expectedType);
          if (val == null) {
            throw ArgParseException(
              "Provided argument for flag '$item' doesn't match expected type `$expectedType`.",
            );
          }
          _parsed[canonical] = val;
        }
        i++; // advance the idx for the consumed arg
      } else {
        _parsed[canonical] = (expectedType == null && val == null) ? true : val;
      }
    }
  }

  /// Attempts to convert the given string into the specified type.
  ///
  /// [val] is the string to convert, and [t] is the type it should be converted to.
  ///
  /// If [val] is not a valid 'shape' for the type [t], this function returns `null`.
  dynamic convertType(String val, Type? t) {
    return switch (t) {
      String => val,
      bool => bool.tryParse(val),
      num => num.tryParse(val),
      int => int.tryParse(val),
      double => double.tryParse(val),
      null => null,
      _ => throw Exception("Unknown type specified"),
    };
  }

  /// Returns a map of registered flags and their descriptions.
  Map<String, String> getRegistered() => _registered;

  /// Returns a map of registered flags and their associated argument types.
  Map<String, Type?> getTypes() => _types;

  /// Returns a map of the parsed flags and their arguments (including any registered defaults).
  Map<String, dynamic> getParsed() => {..._defaults, ..._parsed};

  /// Typed lookup for a registered flag or alias, falling back to `defaultsTo` if unset.
  T? option<T>(String name) {
    final canonical = _resolveKey(name) ?? name;
    if (_parsed.containsKey(canonical)) return _parsed[canonical] as T?;
    if (_defaults.containsKey(canonical)) return _defaults[canonical] as T?;
    return null;
  }

  /// Convenience lookup for boolean flags (returns `false` when unset).
  bool flag(String name) => option<bool>(name) ?? false;

  /// Unparsed arguments appearing after `--`.
  List<String> get rest => List.unmodifiable(_rest);

  /// Returns whether any registered flags were explicitly passed on the command line.
  bool anyFlagsParsed() => _parsed.isNotEmpty;

  /// Formats a human-readable help message describing all registered flags.
  String formatHelp({String header = 'Valid flags:'}) {
    final labels = <String, String>{
      for (final key in _registered.keys)
        key: [key, ...?_aliases[key]].join(', '),
    };
    final longest = labels.values.map((x) => x.length).fold(0, max);
    final lines = <String>[header];
    for (final entry in _registered.entries) {
      final label = labels[entry.key]!.padRight(longest);
      final arg = _types[entry.key];
      final def = _defaults[entry.key];
      final meta = <String>[
        if (arg != null) 'argument type: `$arg`',
        if (def != null) 'default: `$def`',
      ];
      final metaStr = meta.isEmpty ? '' : ' (${meta.join(', ')})';
      lines.add('\t$label - ${entry.value}$metaStr');
    }
    return lines.join('\n');
  }

  void printFlags() {
    print(formatHelp());
  }
}

class ArgParseException implements Exception {
  final String message;
  ArgParseException(this.message);

  @override
  String toString() => "ArgParseException: $message";
}
