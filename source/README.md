# Source text

`BOE-A-1978-31229.xml` is the consolidated text of the Constitución Española
from the BOE open data API, retrieved 2026-12-10.

```sh
curl -H 'Accept: application/xml' \
  https://www.boe.es/datosabiertos/api/legislacion-consolidada/id/BOE-A-1978-31229/texto
```

sha256 `f4cf08f1255614b88bcb848ad72faf41e3a10c0b7cbd4dcb98a8198cb2e9048a`

The file holds the preamble, 169 articles, 4 additional, 9 transitional, 1
derogating and 1 final provision, organized into 184 `precepto` blocks under
24 headings.

Each `<bloque>` holds one `<version>` per wording in force over time. Four
reformed articles carry two versions.

| Article | Reform | In force from |
|---|---|---|
| 13 | BOE-A-1992-20403 | 1992-08-28 |
| 135 | BOE-A-2011-15210 | 2011-09-27 |
| 49 | BOE-A-2024-3099 | 2024-02-17 |
| 69 | BOE-A-2026-10881 | 2026-05-20 |

Article 13 of the Ley de Propiedad Intelectual excludes official legal texts
from copyright.
