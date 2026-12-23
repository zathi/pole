# Third-party work in this repository

## Lucide

The player's glyphs and the charging one in `shell/kit/Glyphs.qml` are redrawn from [Lucide](https://lucide.dev).

```
ISC License

Copyright (c) 2026 Lucide Icons and Contributors

Permission to use, copy, modify, and/or distribute this software for any
purpose with or without fee is hereby granted, provided that the above
copyright notice and this permission notice appear in all copies.

THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL WARRANTIES
WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED WARRANTIES OF
MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE AUTHOR BE LIABLE FOR
ANY SPECIAL, DIRECT, INDIRECT, OR CONSEQUENTIAL DAMAGES OR ANY DAMAGES
WHATSOEVER RESULTING FROM LOSS OF USE, DATA OR PROFITS, WHETHER IN AN
ACTION OF CONTRACT, NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF
OR IN CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
```

## GeoNames

`shell/services/cities.tsv`, the cities the weather can be of, is made by `tools/gen-cities/cities.mjs` from [GeoNames](https://www.geonames.org)' `cities15000`, `admin1CodesASCII` and `countryInfo` (2026-12-23), under the [Creative Commons Attribution 4.0 License](https://creativecommons.org/licenses/by/4.0/). Changed: parts of cities are left out, the other names are only those in Latin letters of cities of 300,000 people or more, the regions and countries are written out, and the coordinates are rounded to two decimals. GeoNames gives the data as it is, without warranty.

## Open-Meteo

The weather, only when it is turned on, comes from [Open-Meteo](https://open-meteo.com), whose data is under the [Creative Commons Attribution 4.0 License](https://creativecommons.org/licenses/by/4.0/). Its free service is for non-commercial use.

