---
trigger: always_on
description: Keep Gradle versions, git release tags, GitHub Releases, and documentation version references in sync when bumping a release version.
---

# Release Version Sync Rule (ambient-watch-app only)

Whenever updating the release version (e.g., bumping `versionName` / `versionCode`), always update **all** of the following together so code, git tags, GitHub Releases, and docs stay in sync:

1. **Gradle build files:** Bump `versionName` and increment both `versionCode` defaults (`10000+` in `mobile/build.gradle.kts`, `20000+` in `wear/build.gradle.kts`).
2. **Documentation & GitHub Pages:** Update every hardcoded release version / APK filename reference in `docs/index.html`, `INSTALL_GUIDE.md`, and `README.md` (plus `play-store-assets/store-listing.md` if applicable) to match the new `vX.Y.Z` release.
3. **Git tag & GitHub Release:** Commit and push the version bump to `main`, create and push the matching annotated/lightweight `vX.Y.Z` git tag (`git tag vX.Y.Z && git push origin vX.Y.Z`) so `.github/workflows/release.yml` builds and publishes the GitHub Release (APKs, `.aab` bundles, and `.sha256` checksums), and confirm the GitHub Release reflects the new version.
