# Android release signing and key custody

**Policy established:** 2026-12-01  
**Tracker:** [Issue #15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15)  
**Status:** Permanent production key verified; keystore and credential backup
recovery inspection passed on 2026-12-01. Gradle signing implementation
validated and accepted; production installation/update qualification passed
on the two reference devices. See [qualification evidence](android-release-qualification.md).
Final publication-artifact checks remain under #13.

This policy applies to official Android APKs distributed directly through
GitHub Releases. It is not a Google Play signing procedure and does not
establish iOS signing or distribution arrangements. See the
[release plan](../RELEASE_PLAN.md) for the publication approval gates.

## Permanent public signing identity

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

The fingerprint identifies the public signing certificate, not an APK or a
keystore file checksum. It can be published and used to verify the signer of
official APKs. The private key and password must never be published.

The maintainer verified the final key using `keytool -list -v`, successfully
opening the PKCS12 keystore with the credential retrieved from the local
password store. File access was restricted to the maintainer's account.
The [verification checkpoint in Issue #15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7314844245)
records the evidence. This confirms the key's presence and certificate
identity, not that Gradle has signed an APK with it.

## Custody, backup and continuity

- Keep the official private key and keystore outside the working tree, under
  restricted filesystem access. Use a strong, randomly generated password
  held in a secure password manager. The PKCS12 store and key use the same
  credential.
- Never commit or upload the keystore, password, credential files, recovery
  records or machine-specific paths to GitHub, including private branches,
  issues and release assets. Never print credentials in commands, logs or
  shared diagnostic output. Ignore signing credential files and keystore
  extensions defensively in Git; ignore rules do not protect already tracked
  files.
- Maintain regular protected backups of the final keystore, including an
  independently stored offline copy. Protect backup access as carefully as
  the original. The maintainer confirms backup inclusion on 2026-12-01.
  Backup inclusion is not proof that the offline copy has been refreshed or
  that recovery works.
- Keep a secure, independently recoverable record of the password, separate
  from the keystore backups. Recovery must not depend on a single workstation,
  OS-specific keychain or personal account. Confirm an authorised successor
  can obtain both assets securely if maintenance is transferred; never share
  them through ordinary repository access.
- Test recovery by restoring a protected copy to a private temporary location
  outside the repository, opening it with the recovered credential, checking
  the alias, entry type and SHA-256 certificate fingerprint, then removing the
  temporary copy. Record the date and result without recording credentials or
  private paths. Repeat after changes to backup arrangements.
- Preserve this key for official updates. Loss of the key or its password
  threatens continuity of direct-distribution updates; suspected compromise
  requires an immediate publication hold and maintainer-led incident and
  migration assessment. Do not regenerate or rotate the key casually.

### Recovery evidence (2026-12-01)

The maintainer retrieved the backed-up password and restored the backed-up
PKCS12 file to a restricted temporary location outside the repository.
Inspection using the recovered credential succeeded. The alias, private key
entry type, certificate serial number, SHA-1 and SHA-256 fingerprints,
algorithm, key length and validity dates matched the original certificate.
See the [recovery checkpoint in Issue #15](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7315461673).
Temporary copy cleanup was requested. This establishes backup retrieval and
keystore inspection; a different workstation/account and the specific
offline backup tier have not been separately tested. Subsequent APK
qualification demonstrated signing with the established production identity.

## Portable build interface

The signing mechanism must work on macOS, Linux and Windows without a
dependency on a particular password manager. Use Gradle configuration with
explicit externally supplied signing inputs. The interface is:

| Environment variable | Purpose |
| --- | --- |
| `OPEN_AUTOTELEPROMPTER_KEYSTORE` | Absolute path to the local PKCS12 keystore |
| `OPEN_AUTOTELEPROMPTER_KEYSTORE_PASSWORD` | Password for the PKCS12 store and private key |
| `OPEN_AUTOTELEPROMPTER_KEY_ALIAS` | Alias of the signing key; official value is `openautoteleprompter-release` |

Supply the secret only for the required build invocation
using an appropriate local secure credential mechanism. Do not persist it in
shell startup files, command history, tracked Gradle properties or CI
configuration. Avoid printing environment variables and clear temporary
credentials after the build. A local macOS Keychain entry is an optional
custody mechanism, not a build prerequisite.

Release packaging must fail if the signing inputs are missing, incorrect or
unusable. Do not silently fall back to debug signing or unsigned output.
Debug builds must continue to work without release credentials. Contributors
can build and sign with their own compatible keystore and alias, but must not
describe such binaries as official releases. Official release verification
must independently check the permanent public fingerprint above.

The [app Gradle configuration](../../android/app/build.gradle.kts) assigns
a dedicated PKCS12 signing configuration to the release build type and
removes temporary debug signing. A release-only validation task checks for
missing inputs, an absolute readable keystore path and an accessible private
key/certificate before release packaging. Android build tools perform the
actual signing. Local validation of the task wiring and APK output passed
on 2026-12-01.

From the project root, ordinary debug builds require no signing inputs:

```sh
flutter build apk --debug
```

For a signed build, supply the three environment variables in the build
process environment using local secure tooling, then run:

```sh
flutter build apk --release
```

Do not enable Gradle configuration caching, build scans or verbose
secret-bearing diagnostics for signing builds. Keep Gradle caches and
intermediate build files private; clear temporary environment credentials
when finished. Review build diagnostics before sharing.

Validate with all signing inputs unset: debug must succeed and a release
build must fail specifically because signing inputs are missing. Then test
a nonexistent keystore, incorrect password and incorrect alias, followed by
a valid production-signed build. A failed build can leave an older APK in
the output directory; never distribute a stale artifact. Verify the actual
new APK with `apksigner` and the established fingerprint before accepting it.

### Signing validation evidence (2026-12-01)

The four negative release builds (missing credentials, nonexistent path,
incorrect password and incorrect alias) failed at the intended validation
task with exit code 1. A valid build using `0.1.0+1` produced a release APK;
independent apksigner inspection verified a single 4096-bit RSA signer
using APK Signature Scheme v2 and the expected certificate SHA-256
fingerprint. The maintainer confirmed analyzer, unit tests and debug build
without release credentials passed. See [signing validation](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7315965586)
and [regression acceptance](https://github.com/IzoardPhotoVideoOpenSource/auto_teleprompter/issues/15#issuecomment-7316011979).
These results qualify the signing mechanism, not the final public APK.

## Version and update policy

Preserve the official Android application ID and signing identity. Each
successive distributed update must have a higher Android version code.
Flutter's version name and build number supply Android's version name and
version code respectively. Record the exact values in qualification and
publication evidence.

Follow the project-wide versioning policy in [AGENTS.md](../../AGENTS.md).
Set the intended public release version at the start of the release cycle.
Allocate a new monotonically increasing build number only for distinct
formal production candidates, not routine development builds. Never reset
the build number for a new public version or platform. The initial signing
test used `0.1.0+1`; the first formal Release 1.0.0 qualification candidate
used `1.0.0+2`, followed by `1.0.0+3` for the update qualification.
Both candidates passed their planned qualification and remain unpublished.
See [qualification evidence](android-release-qualification.md). A later
formal candidate must receive a new build number.

Retain each candidate artifact using the archive procedure below, record its
full version, exact source commit and SHA-256 file checksum, and verify its
signature and packaged metadata. Promote the exact accepted APK
to the public release without rebuilding or changing the embedded version
or build number. Public tag and asset names omit the build suffix.
The renamed application's existing debug-signed installation must be removed
before installing the first production-signed build if its certificate
differs. Uninstalling removes app-private data and settings; retain any
needed user data before doing so. The earlier application with the old
application ID is a separate installation.

## Retaining production candidates

Keep verified production candidates under
`DevelopmentResources/ReleaseCandidates/<full-version>/` at the repository
root. The existing root `.gitignore` entry `/DevelopmentResources/` covers
the entire archive; no additional ignore rule is needed. This archive is
separate from transient Flutter `build/` output and ignored `BuildLogs/`
diagnostic files. Git does not back up ignored files: retain and back up
the archive privately, particularly the accepted publication artifact.
Never include signing secrets or keystores in the archive.

For Android, use the full version including the build number in the
internal filename. For example:

```text
DevelopmentResources/
  ReleaseCandidates/
    1.0.0+2/
      OpenAutoTeleprompter-1.0.0+2.apk
      SHA256SUMS
      SOURCE_COMMIT.txt
      FLUTTER_VERSION.txt
```

Record the exact clean source commit and Flutter/toolchain information at
build time. After successful packaging, inspect the APK signature and
metadata and calculate its SHA-256 file checksum. Record this evidence in
the release tracker together with the platform, build log reference, signer
fingerprint and qualification status. Archive before any further build.
Do not substitute the current branch HEAD for the build's source revision
if documentation or other commits have been added since the build.

Archive procedure (from the repository root; adapt shell commands to the
maintainer's platform):

1. Confirm that the candidate archive path is Git-ignored using
   `git check-ignore`. Create a new version directory; stop if it already
   exists. Never overwrite a retained candidate.
2. Copy the exact verified APK from
   `build/app/outputs/flutter-apk/app-release.apk` using the internal
   versioned filename. Compute its SHA-256 checksum and compare it against
   the previously recorded checksum of the verified build, not just a new
   checksum generated from the copy.
3. Store the verified checksum and relative APK filename in `SHA256SUMS`,
   the original full Git commit in `SOURCE_COMMIT.txt` and Flutter version
   information captured for the build in `FLUTTER_VERSION.txt`. Check the
   archived checksum (for example, `shasum -a 256 -c SHA256SUMS` from
   the candidate directory on macOS). If archiving fails, inspect the partial
   directory before retrying; do not overwrite existing evidence.
4. Use the retained APK for device qualification. Before publication,
   recheck the archived checksum, signature and corresponding source
   revision. Copy the exact accepted bytes to the public filename without
   the build suffix; generate a checksum manifest with the public filename
   and verify that the digest is unchanged. Do not rebuild or re-sign.

For future coordinated releases, retain distinct platform-specific artifacts
and their checksums in the candidate directory without overwriting existing
files; extend the procedure as those platforms are qualified. No platform
support or publication is authorised by this archive convention.

## Release acceptance and publication

Before authorising publication:

- Confirm recoverability of the final key and credential. Backup recovery
  inspection passed on 2026-12-01; retain the independent-recovery policy
  and review backup continuity before publication.
- Verify debug builds work without production credentials; check that release
  builds fail without valid signing inputs and succeed with the official key.
- Inspect the actual signed APK using Android SDK Build Tools
  `apksigner verify --verbose --print-certs`. Compare the signer certificate
  SHA-256 digest with the public fingerprint above (case and colon
  formatting do not change the digest). Reject an unexpected signer or
  failed signature verification.
- Inspect the packaged application ID, version name, version code and
  effective SDK requirements. Record the exact source commit and toolchain
  used to build it.
- Qualify a fresh production-signed installation and same-key, increasing
  version-code update on the agreed Android devices, preserving settings,
  model data and permission grants as applicable. Exercise the release
  acceptance scenarios, including first-run setup, model acquisition,
  speech-following, overlay and licence access.
- Complete the [release licensing checklist](../RELEASE_LICENSING_CHECKLIST.md)
  and privacy/logging review for the exact release candidate.
- With explicit maintainer approval, publish the versioned APK
  (planned name `OpenAutoTeleprompter-1.0.0.apk`), SHA-256 artifact checksum
  and corresponding tagged source through GitHub Releases. Record the
  signer fingerprint, source revision and build provenance. The APK checksum
  is separate from the signer fingerprint. Do not imply byte-for-byte
  reproducibility unless independently demonstrated.

Recheck the final exact publication artifact under Issue #13 after all
release blockers are completed. Key creation, a qualification APK or a
successful device test does not itself authorise tagging or publication.
