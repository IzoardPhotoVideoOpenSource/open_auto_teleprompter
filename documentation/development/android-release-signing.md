# Android release signing and key custody

Android uses the application ID and signing identity to recognise official updates of Open Auto Teleprompter. This document describes the project's permanent signing identity, how to protect and recover the signing key, and how to build and retain official APKs for distribution through GitHub Releases.

## Permanent public signing identity

The signing key was established on 1 December 2026. The associated public certificate identifies the signer of every official Android release.

| Property | Value |
| --- | --- |
| Product | Open Auto Teleprompter |
| Android application ID | `com.izoardphoto.openautoteleprompter` |
| Keystore format | PKCS12 |
| Keystore filename | `openautoteleprompter-release.p12` |
| Key alias | `openautoteleprompter-release` |
| Entry type | PrivateKeyEntry |
| Public key | 4096-bit RSA |
| Certificate | Self-signed X.509 v3; chain length 1 |
| Certificate signature algorithm | SHA256withRSA |
| Valid from | 2026-12-01 14:45:52 UTC |
| Valid until | 2076-12-01 14:45:52 UTC |
| Certificate serial number | `1228a7c4b0896ffe` |

Certificate subject and issuer:

```text
CN=Open Auto Teleprompter, OU=Open Source Development, O=Izoard Photo Video Open Source, L=Unknown, ST=Unknown, C=GB
```

Public certificate SHA-256 fingerprint:

```text
99:FF:CC:18:78:86:7C:04:09:2B:BE:DF:33:0E:7B:D6:8E:24:88:18:D1:14:B3:5C:02:D9:D7:51:FD:93:97:DC
```

The certificate fingerprint identifies the signing identity. It stays the same across APKs signed with this certificate, whereas the APK checksum identifies the bytes of a particular file. Both can be published to help users verify official downloads.

## Protecting and recovering the signing key

The private key is essential to the continuity of official Android updates. Store the PKCS12 keystore outside the working tree, with access restricted to authorised maintainers. Use a strong randomly generated password held in a secure password manager. The keystore and its private key use the same password.

Keep protected backups of the keystore, including an independently stored offline copy. Keep the password independently recoverable, so recovery does not rely on a particular workstation, keychain or personal account. An authorised successor must be able to recover both securely if maintenance is transferred.

Keep private keys, passwords, credential files, private recovery records and machine-specific paths out of the repository, release assets and shared logs. The repository ignores common keystore extensions and signing credential files as an additional precaution.

### Testing recovery

Restore the backed-up keystore to a restricted temporary directory outside the repository. Retrieve the backed-up password independently, then inspect the restored key:

```sh
keytool -list -v -storetype PKCS12 -keystore "$OPEN_AUTOTELEPROMPTER_KEYSTORE"
```

For this inspection, set the path to the restored copy and enter the recovered password when prompted. Check that the alias, private key entry type and certificate SHA-256 fingerprint match the signing identity above. Remove the temporary copy afterwards and record the result in the relevant issue. Repeat after changes to backup arrangements.

A backup recovery inspection passed on 1 December 2026. The detailed [recovery test record](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/15#issuecomment-7315461673) records the scope of that exercise.

If the key or password is lost, existing installations may no longer be updatable. If compromise is suspected, stop publication and assess recovery or migration with the maintainer before changing the signing identity.

## Building a signed APK

The Gradle build accepts signing credentials through environment variables, allowing each maintainer to use their own secure local credential mechanism. The [Android Gradle configuration](../../android/app/build.gradle.kts) defines the release signing configuration.

| Environment variable | Purpose |
| --- | --- |
| `OPEN_AUTOTELEPROMPTER_KEYSTORE` | Absolute path to the PKCS12 keystore |
| `OPEN_AUTOTELEPROMPTER_KEYSTORE_PASSWORD` | Password for the keystore and private key |
| `OPEN_AUTOTELEPROMPTER_KEY_ALIAS` | Signing key alias; official value is `openautoteleprompter-release` |

Supply these values only to the build process, using secure local tooling such as a password manager. Keep passwords out of shell history, startup files, tracked Gradle properties and CI configuration. Clear temporary credentials after building. Keep caches and intermediate build files private, avoid Gradle configuration caching, build scans and secret-bearing diagnostics, and review logs before sharing.

The release-only validation task checks for missing inputs, an absolute readable keystore path and a private key and certificate accessible with the supplied password and alias. A release build fails if any of these checks fail. Debug builds use their normal debug signing configuration.

From the repository root:

```sh
flutter build apk --debug
```

To build a release, supply the three environment variables and run:

```sh
flutter build apk --release
```

Contributors may use their own compatible PKCS12 keystore and alias for locally signed builds. Official APKs use the permanent signing key described above.

When changing the signing configuration, test a debug build without release credentials, then verify that release builds reject missing credentials, a nonexistent keystore, an incorrect password and an incorrect alias. Finish with a successful signed build and verify the resulting APK. The [original signing validation](https://github.com/IzoardPhotoVideoOpenSource/open_auto_teleprompter/issues/15#issuecomment-7315965586) provides an example.

## Versioning and updates

The committed Flutter version in `pubspec.yaml` takes the form `major.minor.patch+build`. Flutter uses the public version as Android's version name and the build number as its version code. Android updates use the same application ID and signing identity with a higher version code.

Allocate a new, globally increasing build number for each formal production candidate. Routine development builds inherit the committed version. See [project-wide release versioning](../../AGENTS.md#project-wide-release-versioning) for allocation rules, including concurrent release branches.

The public APK filename and Git tag use the public version. Keep the full version including the build number in the candidate's provenance record.

A development build signed with another key is a separate signing identity even if it uses the same application ID. To replace it with an official build, an uninstall may be necessary. Save any needed app-private data beforehand; uninstalling removes the application's settings and downloaded models.

## Verifying an APK

A successful build produces `build/app/outputs/flutter-apk/app-release.apk`. Check that the build succeeded before inspecting the file, since a failed build can leave an earlier APK in that location.

Use the installed Android SDK Build Tools to inspect the APK:

```sh
apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk
aapt dump badging build/app/outputs/flutter-apk/app-release.apk
shasum -a 256 build/app/outputs/flutter-apk/app-release.apk
```

Use the full paths to apksigner and aapt if the build tools directory is not on your PATH. The checksum command above is for macOS.

Compare the certificate SHA-256 digest with the permanent public fingerprint. Check the application ID, version name and code, minimum and target SDK and native architectures. Record the exact source commit, build toolchain, signature, metadata and APK checksum in the release record before archiving.

## Retaining production candidates

The candidate archive preserves the exact APKs used for release testing. It is stored under `DevelopmentResources/ReleaseCandidates/<full-version>/` at the repository root. Git ignores this directory; back it up separately and keep signing credentials outside it.

For example:

```text
DevelopmentResources/
  ReleaseCandidates/
    1.0.0+2/
      OpenAutoTeleprompter-1.0.0+2.apk
      SHA256SUMS
      SOURCE_COMMIT.txt
      FLUTTER_VERSION.txt
```

Record the clean source commit and toolchain when building. Once the APK has been verified, archive it before starting another build:

1. Check that the archive location is ignored by Git using `git check-ignore`. Create a new directory for the full version. If it already exists, inspect it before proceeding; each candidate's archive is immutable.
2. Copy the verified APK into the new directory using its full version in the filename. Compare its SHA-256 checksum with the checksum recorded during verification.
3. Store the verified checksum and relative APK filename in `SHA256SUMS`, the original build's full Git commit in `SOURCE_COMMIT.txt`, and the build's Flutter version information in `FLUTTER_VERSION.txt`. Use the source commit from the build itself, even if the branch has since advanced.
4. Check the archived file from the candidate directory with `shasum -a 256 -c SHA256SUMS` on macOS. Inspect any partial archive if a step fails.

Use the archived APK for device testing. When retaining multiple platform artifacts for a coordinated version, preserve their individual checksums and provenance.

## Qualifying and publishing an APK

Qualify a fresh installation and an in-place update from a lower version code signed with the same key. Check settings, permission and speech model retention, first-run setup, recognition, overlay behaviour and licence access. The [release qualification document](android-release-qualification.md) illustrates how these results are recorded.

Review key backup continuity and complete the [release licensing procedure](../RELEASE_LICENSING_CHECKLIST.md) and privacy review. The release tracking issue holds the acceptance and publication checklist for the particular release.

Once the maintainer approves publication, recheck the archived APK's checksum, signature and source revision. Copy the accepted APK to the public filename, omitting the build suffix, and prepare the SHA-256 checksum using that filename. Verify that the copy's digest matches the accepted artifact. Publish the exact accepted bytes with the corresponding tagged source and provenance through GitHub Releases.
