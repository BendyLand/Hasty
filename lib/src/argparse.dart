import 'dart:math';

// ignore_for_file: type_literal_in_constant_pattern

/// Lightweight, typed command-line flag and argument parser.
///
/// Supports `--flag`, `-f`, bare flag names, `=`/`:`/space value separators,
/// `--no-<flag>` boolean negation, `-abc` short-flag clustering, required
/// options, repeatable multi-value options, and optional positional arguments.
final class Parser {
  /// Whether unrecognized non-flag tokens are collected into [positional]
  /// instead of throwing an [ArgParseException].
  final bool allowPositional;

  final Map<String, Object?> _parsed = {};
  final Map<String, Type?> _types = {};
  final Map<String, String> _registered = {};
  final Map<String, Object?> _defaults = {};
  final Set<String> _required = {};
  final Set<String> _multiple = {};
  final Map<String, String> _aliasToCanonical = {};
  final Map<String, List<String>> _aliases = {};
  final List<String> _positional = [];
  final List<String> _rest = [];
  bool _extrasAllowed = false;

  /// Creates a [Parser]. Set [allowPositional] to `true` to accept bare
  /// positional arguments alongside registered flags.
  Parser({this.allowPositional = false});

  /// Registers [name] as a valid flag along with its help [description].
  ///
  /// - If [type] is specified, the flag expects an argument of that type.
  /// - If [defaultsTo] is specified, it is used when the flag is not passed.
  /// - If [required] is `true`, [parse] throws when the flag is omitted.
  /// - If [multiple] is `true`, repeated occurrences accumulate into a `List`.
  /// - Optional [aliases] (e.g. `['-o', 'output']`) map alternative spellings
  ///   to [name].
  void register(
    String name,
    String description, {
    Type? type,
    Object? defaultsTo,
    List<String> aliases = const [],
    bool required = false,
    bool multiple = false,
  }) {
    _registered[name] = description;
    _types[name] = type;
    if (defaultsTo != null) {
      _defaults[name] = defaultsTo;
    }
    if (required) {
      _required.add(name);
    }
    if (multiple) {
      _multiple.add(name);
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

  /// Finds the earliest `=` or `:` separator index only when the prefix before
  /// it resolves to a registered flag or when [item] begins with `-`.
  ///
  /// This prevents Windows drive-letter positional paths (e.g. `C:\Users\...`)
  /// from being misclassified as `C:` unknown flags.
  int _findFlagValueSeparator(String item) {
    final eqIdx = item.indexOf('=');
    final colonIdx = item.indexOf(':');
    final firstIdx = (eqIdx != -1 && colonIdx != -1)
        ? min(eqIdx, colonIdx)
        : (eqIdx != -1 ? eqIdx : colonIdx);
    if (firstIdx == -1) return -1;

    final prefix = item.substring(0, firstIdx);
    if (item.startsWith('-') || _resolveKey(prefix) != null) {
      return firstIdx;
    }

    // If `:` was merely part of a positional value (like `C:\path`), check
    // whether an `=` prefix would still match a registered bare alias.
    if (eqIdx != -1 &&
        eqIdx != firstIdx &&
        _resolveKey(item.substring(0, eqIdx)) != null) {
      return eqIdx;
    }
    return -1;
  }

  String? _resolveNegatedBoolKey(String raw) {
    if (!raw.startsWith('--no-') || raw.length <= 5) return null;
    final positiveName = '--${raw.substring(5)}';
    final canonical =
        _resolveKey(positiveName) ?? _resolveKey(raw.substring(5));
    if (canonical == null) return null;
    final expectedType = _types[canonical];
    if (expectedType == null || expectedType == bool) return canonical;
    return null;
  }

  List<String>? _resolveShortCluster(String raw) {
    if (!raw.startsWith('-') || raw.startsWith('--') || raw.length <= 2) {
      return null;
    }
    final resolved = <String>[];
    for (var idx = 1; idx < raw.length; idx++) {
      final shortFlag = '-${raw[idx]}';
      final canonical = _resolveKey(shortFlag);
      if (canonical == null) return null;
      final expectedType = _types[canonical];
      if (expectedType != null && expectedType != bool) return null;
      resolved.add(canonical);
    }
    return resolved;
  }

  bool _looksLikeFlagToken(String token, Type expectedType) {
    if (_resolveKey(token) != null || _resolveNegatedBoolKey(token) != null) {
      return true;
    }
    if (!token.startsWith('-') || token == '-') return false;
    final isNumericType =
        expectedType == int || expectedType == double || expectedType == num;
    if (isNumericType && num.tryParse(token) != null) {
      return false;
    }
    return true;
  }

  void _storeValue(String canonical, Object? value) {
    if (_multiple.contains(canonical)) {
      final existing = (_parsed[canonical] as List<Object?>?) ?? <Object?>[];
      existing.add(value);
      _parsed[canonical] = existing;
    } else {
      _parsed[canonical] = value;
    }
  }

  /// Parses [args] according to the flags configured via [register].
  ///
  /// Throws an [ArgParseException] on unknown flags, malformed types, or
  /// missing required values.
  void parse(List<String> args) {
    _parsed.clear();
    _positional.clear();
    _rest.clear();
    _extrasAllowed = false;

    for (var i = 0; i < args.length; i++) {
      if (args[i] == '--') {
        _extrasAllowed = true;
        continue;
      }
      if (_extrasAllowed) {
        _rest.add(args[i]);
        continue;
      }

      var item = args[i];
      String? rawVal;
      final splitIdx = _findFlagValueSeparator(item);
      if (splitIdx != -1) {
        rawVal = item.substring(splitIdx + 1);
        item = item.substring(0, splitIdx);
      }

      final canonical = _resolveKey(item);
      if (canonical == null) {
        if (rawVal == null) {
          final negated = _resolveNegatedBoolKey(item);
          if (negated != null) {
            _parsed[negated] = false;
            continue;
          }
          final cluster = _resolveShortCluster(item);
          if (cluster != null) {
            for (final flagKey in cluster) {
              _parsed[flagKey] = true;
            }
            continue;
          }
          if (allowPositional && !item.startsWith('-')) {
            _positional.add(args[i]);
            continue;
          }
        }
        throw ArgParseException("Unknown flag '$item'.");
      }

      final expectedType = _types[canonical];
      Object? val = rawVal;

      if (rawVal != null && expectedType != null) {
        val = convertType(rawVal, expectedType);
        if (val == null) {
          throw ArgParseException(
            "Provided argument for flag '$item' doesn't match expected type `$expectedType`.",
          );
        }
      }

      if (rawVal == null && expectedType != null) {
        if (i >= args.length - 1 ||
            _looksLikeFlagToken(args[i + 1], expectedType)) {
          throw ArgParseException(
            "Unsupplied argument of type `$expectedType` for flag '$item'.",
          );
        }
        final next = args[i + 1];
        val = convertType(next, expectedType);
        if (val == null) {
          throw ArgParseException(
            "Provided argument for flag '$item' doesn't match expected type `$expectedType`.",
          );
        }
        _storeValue(canonical, val);
        i++;
      } else {
        _storeValue(
          canonical,
          (expectedType == null && val == null) ? true : val,
        );
      }
    }

    for (final req in _required) {
      if (!_parsed.containsKey(req) && !_defaults.containsKey(req)) {
        throw ArgParseException("Missing required flag '$req'.");
      }
    }
  }

  /// Attempts to convert [val] into the specified Dart type [t], returning
  /// `null` when [val] cannot be parsed as [t].
  Object? convertType(String val, Type? t) {
    return switch (t) {
      String => val,
      bool => bool.tryParse(val),
      num => num.tryParse(val),
      int => int.tryParse(val),
      double => double.tryParse(val),
      null => null,
      _ => throw ArgumentError('Unsupported option type: $t'),
    };
  }

  /// Returns a map of registered flags and their descriptions.
  Map<String, String> getRegistered() => Map.unmodifiable(_registered);

  /// Returns a map of registered flags and their associated argument types.
  Map<String, Type?> getTypes() => Map.unmodifiable(_types);

  /// Returns a map of the parsed flags and their arguments (including defaults).
  Map<String, dynamic> getParsed() => {..._defaults, ..._parsed};

  /// Typed lookup for a registered flag or alias, falling back to `defaultsTo` if unset.
  T? option<T>(String name) {
    final canonical = _resolveKey(name) ?? name;
    if (_parsed.containsKey(canonical)) return _parsed[canonical] as T?;
    if (_defaults.containsKey(canonical)) return _defaults[canonical] as T?;
    return null;
  }

  /// Typed lookup for a repeatable `multiple: true` option, returning an empty
  /// list when unset.
  List<T> options<T>(String name) {
    final canonical = _resolveKey(name) ?? name;
    final raw = _parsed[canonical] ?? _defaults[canonical];
    if (raw is List) return raw.cast<T>();
    if (raw is T) return <T>[raw];
    return const [];
  }

  /// Convenience lookup for boolean flags (returns `false` when unset).
  bool flag(String name) => option<bool>(name) ?? false;

  /// Positional arguments collected when [allowPositional] is `true`.
  List<String> get positional => List.unmodifiable(_positional);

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
      final req = _required.contains(entry.key);
      final meta = <String>[
        if (arg != null) 'argument type: `$arg`',
        if (def != null) 'default: `$def`',
        if (req) 'required',
      ];
      final metaStr = meta.isEmpty ? '' : ' (${meta.join(', ')})';
      lines.add('\t$label - ${entry.value}$metaStr');
    }
    return lines.join('\n');
  }

  /// Prints [formatHelp] to standard output.
  void printFlags() {
    print(formatHelp());
  }
}

/// Exception thrown by [Parser.parse] when command-line arguments are invalid.
class ArgParseException implements Exception {
  /// Human-readable description of the parse error.
  final String message;

  /// Creates an [ArgParseException] with [message].
  ArgParseException(this.message);

  @override
  String toString() => 'ArgParseException: $message';
}
