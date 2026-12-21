# Third-Party Notices & Attributions

**ScaleS400 Local (`ScaleS400F`)** is licensed under the MIT License (see `LICENSE`).

This project implements the Xiaomi Body Composition Scale S400 (`MJTZC01YM` / `yunmai.scales.ms104`) BLE protocol in pure Dart following open protocol documentation and Apache-2.0 reference implementations. In accordance with Section 4 of the Apache License, Version 2.0, the following attributions are provided:

---

## Apache License 2.0 Components & Protocol References

### 1. `ha-xiaomi-s400`
- **License:** Apache License, Version 2.0
- **Usage / Reference:** MIoT-over-BLE offline data protocol (`siid=9`, `aiid=1`), 33-field stored measurement format (`fw 2.1.1_0006`), *After-Weigh-In* capture strategy, and body composition fallback reference formulas.

### 2. `xiaomi-s400-live`
- **License:** Apache License, Version 2.0
- **Usage / Reference:** Mi Home v2 BLE GATT authentication handshake (`UPNP 0x10`, `AVDTP 0x19`, `VEND1A 0x1a`, `CMTP 0x1b`, `HKDF-SHA256` with `mible-login-info`, `HMAC-SHA256`, `AES-128-CCM` 4-byte tag) and multi-frame CMTP parcel reassembly.

### 3. `xiaomi-ble`
- **License:** Apache License, Version 2.0
- **Usage / Reference:** MiBeacon v4/v5 (`0xFE95`) passive advertisement framing, nonce layout, and `AES-128-CCM` decryption (`AAD = 0x11`).

---

## Clean-Room Compliance (ADR-006)
- No source code was copied from GPL-3.0 repositories (`ScaleLauncher`, `openScale`, `ble-scale-sync`).
- All Flutter/Dart dependencies declared in `pubspec.yaml` retain their respective upstream licenses.
