# 映集 development notes

The current application is an offline Flutter stamp album. See README.md and SETUP.md. Keep changes on short category-prefixed branches, use Conventional Commits, and submit by pull request.

- Preserve the tracked Android and iOS hosts, local OCR channel, bundled models and release network restrictions. Do not run flutter create over the project.
- Use flutter pub add for dependencies. Keep pubspec.lock tracked for reproducible builds.
- Generate the ignored web/ folder with node scripts/prepare-web.mjs. Never package an environment file. No credentials are needed.
- Keep legacy supabase/ and design_handoff_anime_watchlist_v2/ as history. Do not deploy migrations or functions for this app.
- Run dart format lib test, flutter analyze and flutter test. For browser work, run both web preparation steps and the release build in SETUP.md. For Android OCR changes, test the minified APK in airplane mode.
