/// Sanitiza mensajes de log para evitar fugas de secretos (ADR-008).
///
/// Enmascara direcciones MAC, claves hexadecimales largas (`ble_key`,
/// `login_token`), cabeceras `Bearer` y pares clave=valor sensibles.
String sanitizeLogMessage(String input) {
  var result = input;

  // 1. Direcciones MAC (AA:BB:CC:DD:EE:FF o AA-BB-CC-DD-EE-FF)
  result = result.replaceAllMapped(
    RegExp(
      r'\b([0-9A-Fa-f]{2})([:-])([0-9A-Fa-f]{2})\2[0-9A-Fa-f]{2}\2[0-9A-Fa-f]{2}\2[0-9A-Fa-f]{2}\2([0-9A-Fa-f]{2})\b',
    ),
    (m) => '${m[1]}${m[2]}${m[3]}${m[2]}**${m[2]}**${m[2]}**${m[2]}${m[4]}',
  );

  // 2. URIs de emparejamiento LAN Sync (contienen clave PSK en Base64URL)
  result = result.replaceAllMapped(
    RegExp(r'(scales400sync://pair\?data=)[^\s,;"]+', caseSensitive: false),
    (m) => '${m[1]}[REDACTED]',
  );

  // 3. Tokens Bearer
  result = result.replaceAllMapped(
    RegExp(r'(Bearer\s+)[A-Za-z0-9._~+/-]+=*', caseSensitive: false),
    (m) => '${m[1]}[REDACTED]',
  );

  // 4. Pares clave=valor sensibles (ble_key, login_token, secret, token, pat)
  result = result.replaceAllMapped(
    RegExp(
      r'((?:ble_key|login_token|lan_token|sync_secret|secret|token|password|pat|bindkey)\s*[:=]\s*)([^\s,;"]+)',
      caseSensitive: false,
    ),
    (m) => '${m[1]}[REDACTED]',
  );

  // 5. Secretos Base64 de 256 bits (claves PSK LAN de 43-44 chars con padding =)
  result = result.replaceAll(
    RegExp(
      r'(?<![A-Za-z0-9+/=_-])[A-Za-z0-9+/_-]{42,44}={1,2}(?![A-Za-z0-9+/=_-])',
    ),
    '[REDACTED_BASE64_KEY]',
  );

  // 6. Cadenas hexadecimales largas (>= 16 chars) que no sean UUID con guiones
  result = result.replaceAllMapped(RegExp(r'\b[0-9A-Fa-f]{16,64}\b'), (m) {
    final raw = m[0]!;
    return '${raw.substring(0, 4)}***${raw.substring(raw.length - 4)}';
  });

  return result;
}
