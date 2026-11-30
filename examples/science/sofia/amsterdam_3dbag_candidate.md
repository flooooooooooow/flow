# Amsterdam Science Park building data candidate

Status: pinned candidate input for independent reconstruction. These files do
not identify the exact geometry used by the Sofia case study.

## Crop definition

Issue #1652 gives a horizontal grid of approximately 950 by 720 cells at 2 m
spacing. This candidate uses a 1,900 by 1,440 m crop centered on the City of
Amsterdam's published Rijksdriehoek coordinate for Amsterdam Science Park:
`(125858.091, 485232.977)`.

The WFS query uses this rounded crop in EPSG:28992:

```text
bbox=124908.091,484512.977,126808.091,485952.977
```

This point defines a reproducible local crop. It does not establish the center
or orientation of the original Sofia simulation.

## Source and license

- Dataset: 3DBAG release `v2025.09.03`, released 9 September 2025.
- Building detail: LoD1.3 for collision geometry. The downloaded CityJSON tiles
  also contain LoD1.2 and LoD2.2 geometry.
- Source CRS: EPSG:7415, Amersfoort / RD New with NAP heights.
- License: CC BY 4.0. Attribute the source as `3DBAG by tudelft3d and 3DGI`
  and describe modifications.
- Release source-data vintage: the release notes identify source datasets
  available on 7 September 2021. This does not prove the vintage or selection
  used by the Sofia case study.

The WFS tile index query used `BAG3D:tiles`, an EPSG:28992 bounding box, and
`outputFormat=application/json`. The six intersecting CityJSON files are
versioned URLs. Each listed SHA-256 was returned by the tile index and matched
the downloaded `.city.json.gz` bytes on 29 November 2026.

| Tile ID | Building parts in tile index | File | SHA-256 |
|---|---:|---|---|
| `8/448/712` | 1,903 | [CityJSON gzip](https://3dbag.fsn1.your-objectstorage.com/v20250903/tiles/8/448/712/8-448-712.city.json.gz) | `47f58ed7b188b44d958c59dd253cad87f85572ba98d6aa1af8e65361dc8646a5` |
| `9/444/708` | 1,021 | [CityJSON gzip](https://3dbag.fsn1.your-objectstorage.com/v20250903/tiles/9/444/708/9-444-708.city.json.gz) | `a088dc8c66e6cda61744e01b2cba12fed8ee673e3736c85ca4c5ada019601f2d` |
| `9/444/712` | 583 | [CityJSON gzip](https://3dbag.fsn1.your-objectstorage.com/v20250903/tiles/9/444/712/9-444-712.city.json.gz) | `9c6f91b9b201dbc1e626a7915014c22c4ddc22040b860d794fc06ba20eaa8c92` |
| `9/444/716` | 714 | [CityJSON gzip](https://3dbag.fsn1.your-objectstorage.com/v20250903/tiles/9/444/716/9-444-716.city.json.gz) | `f7a85485c453123ea1541f06470ff60532849fa60130b03c0583f63bfd7816de` |
| `9/448/708` | 1,200 | [CityJSON gzip](https://3dbag.fsn1.your-objectstorage.com/v20250903/tiles/9/448/708/9-448-708.city.json.gz) | `6d2f25ae9a47645540a201a6de1b66c7e72bb9fcbbc41b091674463140be1be6` |
| `9/452/708` | 2,346 | [CityJSON gzip](https://3dbag.fsn1.your-objectstorage.com/v20250903/tiles/9/452/708/9-452-708.city.json.gz) | `d1f86bcd8e1f950e7261a91361c59056532bc121b33169db4cef7473150edfae` |

Each file contains Building and BuildingPart objects with LoD1.3 geometry.
The tile-index counts are per source tile. Deduplicate building identifiers
before rasterization. No rasterization or coordinate transformation has been
performed yet, so there is no derived-grid checksum to record.

## Source links

- [3DBAG downloads and tile index](https://3dbag.nl/en/download)
- [3DBAG 2025.09.03 release notes](https://docs.3dbag.nl/en/overview/release_notes/)
- [3DBAG API and spatial query contract](https://api.3dbag.nl/api.html)
- [3DBAG terms of use](https://docs.3dbag.nl/en/copyright/)
- [City of Amsterdam Science Park location](https://www.amsterdam.nl/projecten/amsterdam-science-park)

## Work still required

- Compare this candidate crop and building selection with the Sofia reference.
- Confirm the source model's physical bounds, wind direction, inlet profile,
  outlet condition and run duration.
- Deduplicate objects, select LoD1.3 collision solids, and document clipping and
  2 m mask errors before adding a derived mask or solver result.
- Keep any LoD2.2 rendering geometry out of solver inputs.
