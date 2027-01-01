---
name: refresh-lucide
description: Refresh the forui_lucide icon font and generated FLucideIcons from a Lucide release
argument-hint: "[lucide version]"
---

Refresh `forui_lucide` to Lucide `$0`. If `$0` is empty, use the latest release. Leave all changes uncommitted.

## Step 1: Resolve the version

```
gh release view -R lucide-icons/lucide --json tagName -q .tagName    # only if $0 is empty
gh release view <version> -R lucide-icons/lucide --json tagName      # confirm the release exists
grep "const _url" forui_lucide/tool/generate.dart                    # current version
```

Stop if the release does not exist, or `<version>` equals the version in `_url`.

## Step 2: Fetch the font

```
tmp=$(mktemp -d)
gh release download <version> -R lucide-icons/lucide -p 'lucide-font-*.zip' -D $tmp
unzip -l $tmp/lucide-font-<version>.zip
```

Stop if the zip lacks `lucide-font/unicode.html` or `lucide-font/lucide.ttf`. Report the missing file and the previous
release as an alternative. Do not fall back to another version without being told to.

```
cd forui_lucide
grep -o 'lucide.dev/icons/[a-z0-9-]*' lib/src/assets.g.dart | sort -u > $tmp/before
rm -rf .dart_tool/lucide-font && unzip -q $tmp/lucide-font-<version>.zip -d .dart_tool/
```

## Step 3: Generate

Replace the version in `_url` in `tool/generate.dart` with `<version>`, then:

```
dart run tool/generate.dart
grep -o 'lucide.dev/icons/[a-z0-9-]*' lib/src/assets.g.dart | sort -u > $tmp/after
comm -13 $tmp/before $tmp/after    # added
comm -23 $tmp/before $tmp/after    # removed
```

If the generator exits with changed codepoints, report the list and stop. Do not edit `verify(...)` or
`assets.g.dart` to get past it.

From the added icons, list those that may need `matchTextDirection` (names containing `left`, `right`, `first`, `last`,
`undo`, `redo`, `indent`, `reply`, `forward`, `log-in`, `log-out`). Do not add them to `directional` in
`tool/generate.dart`.

## Step 4: Regenerate and inspect the golden

Set the expected count in `test/lucide_golden_test.dart` to the number of `static const` icons in `assets.g.dart`, then
run in the foreground:

```
cp test/golden/macos/atlas.png $tmp/old-atlas.png
grep -c 'static const' lib/src/assets.g.dart
flutter test test/lucide_golden_test.dart --update-goldens --concurrency=1
```

Read `$tmp/old-atlas.png` and `test/golden/macos/atlas.png` and compare them by eye. Do not write a script to diff
them: Lucide tweaks glyphs between releases, so pixel differences are expected. Icons are in the order of
`assets.g.dart`, 50 per row, so added icons shift later cells.

Look for drastic differences that point to a codepoint or font build error. Stop and report if the new atlas has:
- a blank cell or a missing glyph box where the old atlas has an icon.
- an icon that is a different icon entirely from the one in the old atlas.
- a clipped or garbled glyph.
- a run of icons out of sequence, e.g. the letters or `file-*` icons no longer adjacent.

## Step 5: Regenerate the CLI registry

```
cd ../forui_cli && dart run tool/main.dart
git diff --stat
```

The expected change is `FLucideIconMapping` in `lib/src/commands/snippet/snippet.dart`. Keep it. Report any other
change instead of reverting it.

## Step 6: Analyze

```
cd forui_lucide && flutter analyze
cd forui && flutter analyze
cd forui/example && flutter analyze
cd docs_snippets && flutter analyze
cd forui_cli && dart analyze
```

Report uses of removed icons. Do not replace them.

## Step 7: Changelog

In `forui_lucide/CHANGELOG.md`, add to the `(Next)` section. If there is none, create `## <next minor> (Next)` at the
top, where `<next minor>` is the next minor version after `version` in `forui_lucide/pubspec.yaml`.

```markdown
## 0.29.0 (Next)
* Update icons to Lucide <version>.

* **Breaking** Remove `FLucideIcons.<fieldName>`.
```

One `**Breaking**` line per removed icon, using the field name from the old `assets.g.dart`. If the section already has
an `Update icons to Lucide` line, replace its version.

## Step 8: Report

- Old and new Lucide version.
- Counts of added and removed icons, and the removed names.
- Directional candidates to review.
- What the atlas comparison showed.
- Analysis results and any unexpected CLI changes.
