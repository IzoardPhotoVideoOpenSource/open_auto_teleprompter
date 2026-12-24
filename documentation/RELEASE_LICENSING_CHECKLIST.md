# Release licensing checklist

Use this **proportionate, change-based** procedure for each public source or
binary release of Open Auto Teleprompter. It covers licence permissions, required
notices, and our GPL redistribution obligations; it is **not** the application
build, dependency-upgrade, functional-test or security checklist.

## Policy

Rely on the licence information **published by the distributor** of a
dependency, framework, native library, font or model. This applies equally to
all packages, including sherpa-onnx and ONNX Runtime. Review upstream
`LICENSE`, `NOTICE`, package metadata or model cards as appropriate;
preserve any stated obligations. The application's GPL-3.0-or-later licence
does not override third-party licences.

An upstream declaration is reasonable evidence, not an absolute guarantee.
Investigate further **only if there is a concrete concern**, such as missing or
contradictory licence information, a restrictive/nonstandard condition, a
known notice omission, an upstream licensing dispute or our own modification
or repackaging of third-party material. Do not routinely audit upstream
native build chains, identify versions by reverse-engineering binaries, or
demand byte-for-byte comparisons with upstream notice archives.

A package may carry additional notices for dependencies. Use notices
**provided by its distributor** rather than assuming its top-level licence
covers everything. If an ambiguity could affect redistribution rights, resolve
it before distribution; ask upstream or seek qualified advice if necessary.

## Checklist for every release

1. **Identify the candidate.** Record full release version including build number, candidate commit/tag,
   reviewer, date and distribution type (source, Android APK/AAB, iOS IPA).
   Note the previous released tag; for the first release, use the accepted
   baseline.
2. **Review what changed.** Compare the candidate with the previous release:
   `pubspec.lock`, platform dependency manifests/lockfiles, native libraries
   added independently, bundled assets, runtime-downloaded speech/VAD models,
   and notice files. Note added, changed and removed components. **Carry
   forward previously reviewed unchanged dependencies** without re-auditing
   them.
3. **Check affected licences.** For each new/changed third-party component or
   asset, rely on its published licence and supplied attribution/NOTICE text.
   Confirm the terms permit our GPL-3.0-or-later source/binary distribution
   and identify any obligations (e.g. credits, notices, source availability,
   modification statements). Downloaded models must also have suitable
   licences, even when not included in the installer. Revisit unchanged
   items only when a known licensing issue or material notice change arises.
4. **Check required notices.** Confirm the release includes the usual Flutter
   licence viewer plus `THIRD_PARTY_NOTICES.md` and any separately bundled
   upstream notice files required for native libraries or model assets.
   Update attribution for affected components and remove demonstrably stale
   references. The existing comprehensive ONNX Runtime notice inventory may
   be retained with its documented provenance; an exact binary-to-notice
   mapping is **not** a routine requirement.
5. **Check actual distribution obligations.** Confirm our GPL licence and
   copyright notices remain present. For binary distribution, provide the
   corresponding source and the information/permissions required by the GPL
   distribution method; verify that the release signing and distribution
   arrangements do not conflict with those obligations. Source-only and
   binary releases may require different actions.
6. **Record confirmation.** Confirm the notice viewer is still accessible in
   the intended distribution. Reuse evidence from the same unchanged build
   and notice implementation rather than unnecessarily reinstalling and
   repeating offline tests solely for licensing. Record checks, source links
   for new/changed licences, exceptions and maintainer approval against the
   exact candidate commit/tag. Any known incompatible licence or missing
   mandatory notice must be resolved before release.

### Quick comparison commands (optional evidence)

Use from the repository root; replace the placeholders with actual refs:

```sh
git diff <previous-release-tag>...<candidate-ref> -- \
  pubspec.yaml pubspec.lock android ios \
  THIRD_PARTY_NOTICES.md third_party assets
```

The diff identifies *changes*, not the complete list of distributed
dependencies. When a dependency change cannot be explained from the lockfile,
inspect the relevant platform graph (e.g. Android
`./gradlew :app:dependencies --configuration releaseRuntimeClasspath`,
from `android/`); this is **conditional**, not a mandatory report every time.
Use the usual build/functional validation workflow to confirm the release
artefacts and Flutter notice viewer work. Keep large logs under ignored
`BuildLogs/`, not in Git.

### Concise release sign-off record

```text
Release version + build number / candidate commit or tag / date / reviewer:
Distribution: source, Android binary, iOS binary (specify):
Comparison baseline:
New or changed dependencies, assets, model resources:
Published licence sources checked and any obligations:
Notice changes / confirmation of in-app access:
GPL source/binary-distribution arrangements:
Concrete exceptions or unresolved incompatibilities:
Maintainer decision: APPROVED / NOT APPROVED
```

## Related documents

- [Third-party licences and acknowledgements](../THIRD_PARTY_NOTICES.md) —
  notices provided to users.
- [Historical Release 1 licensing audit](LICENSING_AUDIT.md) — detailed
  initial investigation, including legacy issue 37's revised policy; **not** a
  routine procedure to repeat.
- [AGENTS.md](../AGENTS.md) — branch/test/merge workflow. Build, device and
  platform tests remain governed by the relevant release issues, not this
  licensing checklist.
