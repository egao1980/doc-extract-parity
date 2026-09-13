# doc-extract-parity

Shared **fixture corpus** and section-shape assertions for [`doc-extract-protocol`](https://github.com/egao1980/doc-extract-protocol) backends (C3c).

The same logical document — **Quarterly Review** (title + Summary + Metrics table) — is authored as `html` / `pdf` / `docx` / `rtf` / `odt` under `fixtures/`. Parity is **title count + table presence**, not byte equality.

Missing backends are **skipped**. This repo hard-depends only on `doc-extract-protocol` (OCI). Sibling extractors (`doc-extract-backend-docling`, `-unstructured`, `-pdf`, `-libreoffice`) are soft-loaded when present.

```lisp
(asdf:load-system "doc-extract-parity")
(doc-extract-parity:print-matrix)
```

## Expected shape

| Field | Value |
|-------|--------|
| Title count | 3 (`Quarterly Review`, `Summary`, `Metrics`) |
| Table | present (`Revenue` / `Headcount`, or a `table-block`) |

Default CI always extracts the HTML fixture (and a checked-in `docx-xml` sibling) via `default-doc-extract-backend`. Optional backends that load but lack `http-fn` / natives are recorded as `:error` and do not fail the suite.

## Run

```bash
ros -e '(asdf:test-system "doc-extract-parity")' -q
```

Live compose is **optional**:

```bash
docker compose up -d
DOC_EXTRACT_DOCLING_URL=http://127.0.0.1:5001 \
DOC_EXTRACT_UNSTRUCTURED_URL=http://127.0.0.1:8000 \
  ros -e '(asdf:test-system "doc-extract-parity")' -q
```

| Variable | Meaning |
|----------|---------|
| `PARITY` / `DOC_EXTRACT_PARITY` | `0`/`false`/`off` skips live probes |
| `DOC_EXTRACT_DOCLING_URL` | docling-serve base (default compose `:5001`) |
| `DOC_EXTRACT_UNSTRUCTURED_URL` | unstructured-api base (default compose `:8000`) |

## Compose pins

| Service | Image |
|---------|--------|
| docling-serve | `ghcr.io/docling-project/docling-serve:v1.5.1` — `POST /v1/convert/source` |
| unstructured-api | `downloads.unstructured.io/unstructured-io/unstructured-api:0.0.80` — `POST /general/v0/general` |

## License

MIT — see [LICENSE](LICENSE).
