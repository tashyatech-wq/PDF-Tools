# PDF Tools — Play Store ASO research (Dec 16, 2026)

Method: live Google Play (India, English, `gl=IN`) searched in a browser on
2026-12-16: result lists for 7 queries, the search-box autocomplete for 8
queries, and the full listing text of 6 competitors. No paid keyword tool
(AppTweak/Sensor Tower) was used, so there are **no search-volume numbers** —
autocomplete order is Google's own popularity signal, not a count.

## Finding 0 — our app is not publicly listed yet
`play.google.com/store/apps/details?id=in.tashyalabs.pdf_toolkit` returns 404
(closed testing only). None of the copy below can affect search ranking until
the app is in production. Installs, ratings and retention matter more than
wording once it is.

## Autocomplete (what people type)
| Typed | Suggestions, in order |
|---|---|
| pdf | pdf maker, pdf scanner, pdf compressor app, pdf chef |
| merge pdf | merge pdf files, merge pdf free, merge pdf files free app |
| split pdf | split pdf pages, split pdf documents, split pdf pages free, split pdf file |
| compress pdf | compress pdf size in kb, compress pdf file, compress pdf file size, compress pdf free |
| unlock pdf | unlock pdf password, unlock pdf password remover, unlock pdf password free, unlock pdf without password |
| scan to pdf | scan to pdf converter, scan to pdf free android, scan to pdf free, scan to pdf scanner |
| pdf password | pdf password remover app, pdf password protector, pdf password remover, pdf password remove |
| offline pdf | offline pdf reader, offline pdf maker, offline pdf compressor, offline pdf viewer |

Patterns: "free" and "file(s)" attach to every tool; "password remover" is the
dominant unlock phrase; "size in kb" is a strong India-specific compress
phrase (our compressor has levels, not a KB target — do not claim "in KB").

## Competitor titles (30 chars) seen across "merge/split/compress/scanner/unlock/tools"
Pattern: tool verbs in the title plus a synonym. Examples: "PDF Merge & Split,
Combine PDF", "Split PDF & Extract PDF Pages", "Merge PDF: Combine PDF Files",
"PDF Utils: Merge, Split & Edit", "Compress PDF – PDF Tools", "Unlock PDF -
Remove Password", "Offline PDF Toolkit: Merge PDF", "PDF Toolkit: Edit, Merge,
Scan", "ViaPDF: Split PDF & Compress". Our title "PDF Tools: Merge, Split &
Scan" (30/30) fits this pattern and exactly matches the "pdf tools" query.

## Competitor descriptions read in full
- PDF Utils: Merge, Split & Edit (1M+, 4.6): leads with "All-in-One … free
  offline PDF tool", headings per feature, ends with a keyworded one-line.
  Short desc: "Merge, split, compress, sign & annotate PDFs. Offline. No subscription needed."
- PDF Merge & Split, Combine PDF (Red Dynasty, 4.9): "Merge PDF, Split PDF,
  Extract Pages & Reorder PDFs Easily", emoji feature list, privacy-first
  ("does NOT upload … all processing local").
- Merge Multiple PDF Files (TarrySoft, 1M+): synonym-rich (merger, combiner,
  joiner, file merger) + how-to steps.
- Compress PDF File (SmartApps38, 10M+): repeats "compress PDF / reduce PDF
  file size" naturally; short desc "Compress PDF files - Reduce file size while
  optimizing for maximal PDF quality".
- iLovePDF (10M+): description not exposed in page text; title only.
Common elements: first-line keyword sentence, per-feature headings, "offline /
no upload", "no subscription", audience line (students/professionals).

## Where we can win
- Unlock/password-remover results are weak (ratings 2.8–4.3, many tiny apps)
  → realistic to rank for "unlock pdf password".
- Merge/compress/scanner heads are owned by 10M+ apps → rank via long-tail
  ("offline", "free", "no sign-up", "extract pages") not head terms.

## Changes made to the copy (see PLAY_STORE_LISTING.md)
1. Short description → "Compress PDF size, unlock PDF password, scan to PDF.
   Free offline PDF tools." (76 chars) — adds compress/unlock/password/free/offline
   that the title lacks.
2. Full description → keyword sentence first; headings use the exact
   autocomplete phrases (merge pdf / combine pdf files, split pdf / extract pdf
   pages, compress pdf / reduce pdf file size, unlock pdf / remove pdf password,
   scan to pdf / document scanner); FAQ block answers "free / offline / uploaded?".
3. Title unchanged. Alternative if wanted: "PDF Merge, Split & Compress" (27)
   — drops "Scan" and the exact "PDF Tools" match; not recommended.

## Not done / next
- Localised listing (Hindi `hi-IN`) could capture Hindi-language searches.
- Store listing experiments (Play Console) can A/B the short and full description.
- Re-run this research after launch to check ranking for the target phrases.
