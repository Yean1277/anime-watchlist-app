# 映集 2.0

The root opens one Store. Mobile uses an app-support JSON file, flushed to a temporary sibling before rename. Browsers use SharedPreferencesAsync backed by local browser storage. A successful write publishes a new immutable Album. Write failures leave the previous collection in memory. Read errors present retry without overwriting the file.

- `lib/album.dart` owns stable sequence numbers, validation, add/edit/remove, backup merge and legacy import.
- `lib/titles.dart` is an offline list of display titles, illustration indices and aliases. Keep the first field in 0–31 and aliases unambiguous. `lib/catalog.dart` resolves exact identities and suggests approximate matches for photo input only.
- `lib/screens/` contains the book, batch collector and single-stamp editor. Each page holds six stamps. The miniature view and search span every page.
- `lib/widgets/stamp.dart` renders the perforations, date seal and two 4×4 illustration atlases. Assets are bundled, including the text fonts.
- Android and iOS provide the `yoi/poster` channel. The image picker provides a scaled local image. Each platform returns strings, never an image in the collection. Android runs both bundled OCR models sequentially, and iOS uses Vision.
- The web build uses a versioned offline worker. Browser installations are independent of native apps. The worker caches release files, never backups or search terms.

The legacy Supabase migrations, function and old design handoff remain historical references only. No current build invokes them.
