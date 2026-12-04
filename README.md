# Mount Melibengoy Eruption 1641

## Description
Research into the 1641 eruption of Mount Parker in the Philippines. Particular attention is paid to both local and large-scale climatic consequences. The study also examines the end of the Ming Dynasty and the mega-drought in China.

## Note on Naming
We use the local name Mount Melibengoy; "Parker" was only assigned later by the US Army Map Service, after General Frank Parker who surveyed Mindanao by air in the 1930s, but remains common in the literature on the 1641 eruption.

## Instructions
The data used for the R analysis and climate reconstruction were taken from the MODE-RA ensemble mean and from the Climatology III course. The data used for the ArcGIS map was taken from ESRI and the GIS user community. All sources are listed below.

## Authors
- Jil Meyer (22-116-008)
- Emilie Streilein (23-050-784)


## Directory Structure
```text
ParkerEruption/
├── Fig1_timeseries_JJA.pdf
├── Fig2_JJA_temp_maps_1640-1645.pdf
├── Fig3a_DJF_temp_maps.pdf
├── Fig3b_DJF_slp_maps.pdf
├── Fig4_JJA_prec_maps_1641-1645.pdf
├── Fig5_superposed_epoch.pdf
├── Fig6_forcings.pdf
├── Vulkan1641_Plots.R
├── Map.jpg
└── mount_melibengo.csv
```

## Other Files
## Figures
The analysis produced six figures, each illustrating a different aspect of the climatic response to the 1641 Mount Parker eruption.
For the final poster, Figures 1 and 2 were selected because they provide the clearest overview of the climatic impact of the eruption.

### `Fig1_timeseries_JJA.pdf`
This figure was selected because it illustrates the temporal development of temperature anomalies before and after the eruption. It highlights the pronounced cooling in 1641 and the subsequent recovery over the following years. The comparison between the Northern Hemisphere and Europe provides an overview of the regional differences in the temperature response.
The summer temperature in the Northern Hemisphere jumps in 1641 from slightly positive (1640) to around −0.43 °C compared with the 1606–1635 average. It remained clearly below average until 1643 and recovered by around 1647.
In Europe, the drop was even more pronounced (around −0.7 °C in 1641)

### `Fig2_JJA_temp_maps_1640-1645.pdf`
This figure was selected because it shows the geographical distribution of the cooling following the eruption. It complements Figure 1 by illustrating where the temperature anomalies were strongest and how their spatial extent changed over time. The 1640-1645 frame years were chosen following the research from Chen et al. 2020 which showed that the climatic effects were not limited to the year of the outbreak. The cooling is most pronounced over land, particularly over Siberia, Central Asia, North America and the Mediterranean region (down to around −2 °C). It is less pronounced over the oceans – a typical sign of volcanic cooling.
It persists over the years, but becomes less pronounced.

Together, these two figures communicate both the temporal evolution and the geographical distribution of the climatic response to the eruption.

### `Fig3a_DJF_temp_maps.pdf`
This is consistent with temperature patterns: Northern Eurasia and Northern Europe are significantly too warm, whilst Canada and Central Asia are too cold. This is the well-known ‘winter warming’ following tropical outbursts.
In the second winter (1642/43), the pattern is no longer so clear-cut.
### `Fig3b_DJF_slp_maps.pdf`
The following winter: In the winter of 1641/42, the pressure pattern shows a clear pattern: low pressure over the Arctic and high pressure in the mid-latitudes (North Pacific, North Atlantic, Eurasia). This corresponds to a positive Arctic Oscillation (AO).

### `Fig4_JJA_prec_maps_1641-1645.pdf`
Precipitation anomaly: In 1641, the Sahel region is significantly drier, as are parts of South Asia and Arabia. It is wetter over the tropical Indian Ocean and the western Pacific. This is consistent with a weakened summer monsoon following a tropical outbreak. Mount Parker is located at 6°N.
In the following years, the pattern becomes less clear and more patchy.

### `Fig5_superposed_epoch.pdf`
Comparison with other eruptions: In 1641, the year of the eruption, the Northern Hemisphere cooled by around −0.46 °C; the average for such events is around −0.31 °C. The cooling in 1641 was therefore more pronounced and lasted longer (still around −0.2 °C even after 5 years).
In Europe, the individual events vary widely (from around −1.2 to +0.5 °C). The signal is less robust there

### `Fig6_forcings.pdf`
Volcanic and Solar Forcing: Volcanic aerosols affect the radiation balance by increasing the reflection of solar radiation.
Changes in solar irradiance also affect the energy balance.

## Code
Scripts should be run in the following order:

1. **`Vulkan1641_Plots.R`**

   This script analyses the climatic response to the 1641 Mount Parker volcanic eruption in the Philippines. It uses ModE-RA climate reconstructions to calculate temperature, sea-level pressure and precipitation anomalies. The script generates time series, spatial anomaly maps, superposed epoch analyses and volcanic and solar forcing plots for the period surrounding the eruption.

## R Environment

**R version:** 4.5.1 (2025-06-13 ucrt)

### Required R Packages

| Package | Version |
| :------ | :------ |
| `maps`  | 3.4.3   |
| `ncdf4` | 1.24    |

## Location map (overview)

**File:** `Layout.jpg` (ArcGIS Pro layout)

The map shows the location of Mount Melibengoy  in the Philippines in relation to the extent of the Ming Dynasty. It serves as a spatial reference for the poster: the eruption took place in Southeast Asia, while its societal consequences are discussed for Ming China.

### Data

| Layer | Content | Source |
|---|---|---|
| Mount Melibengoy | Point, 6.113°N, 124.892°E (WGS 84), from `mount_melibengoy.csv` | Global Volcanism Program, Smithsonian Institution: "Melibengoy" (Volcano Number 271011), https://volcano.si.edu/volcano.cfm?vn=271011. Original coordinates 6°06.8'N, 124°53.5'E, rounded to three decimals |
| Ming Dynasty 1582 | Polygon, extent of the Ming Dynasty in 1582 | [SOURCE: Bol, Peter, 1582 Ming, 2021, https://services7.arcgis.com/iEMmryaM5E3wkdnU/arcgis/rest/services/1582_Ming/FeatureServer] |
| Basemap | Esri World Topographic Map | Esri, TomTom, Garmin, FAO, NOAA, USGS, © OpenStreetMap contributors, and the GIS User Community |

### Processing (ArcGIS Pro)

1. `mount_melibengoy.csv` converted to a point layer with *XY Table To Point*
   (X = `longitude`, Y = `latitude`, coordinate system GCS WGS 1984).
2. Ming polygon added as a separate layer (semi-transparent fill).
3. Map projection: [PROJECTION, e.g. Lambert Azimuthal Equal Area, central
   meridian 115°E, latitude of origin 15°N]. Layout with scale bar,
   north arrow and legend; exported as JPG.

### Why the 1582 extent
The Ming extent of 1582 remained largely unchanged until the dynasty fell in 1644.
The map is therefore a suitable approximation of the territory affected at the time of the eruption.

### Limitations

- The map is schematic. Historical borders were not sharply defined, and the
  polygon is a simplified modern reconstruction.
- By 1641 the Ming had lost control of most of the northeast (Manchuria) to the
  Manchu (Later Jin/Qing), so the northeastern part of the polygon does not
  correspond to the territory actually controlled in 1641.

## Selection for the poster
### Figure overview (poster vs. repository)

The figure numbers on the poster differ from the file names of the R output
(`Fig1`–`Fig6` are the script's plot numbers).

| Poster figure | Content | File | Source / credit |
|---|---|---|---|
| Figure 1 | Location map, Mount Melibengoy and Ming Dynasty (1582) | `Layout.jpg` | Own map (ArcGIS Pro). Volcano: GVP, Smithsonian Institution. Ming extent: [Bol, Peter, 1582 Ming, 2021, https://services7.arcgis.com/iEMmryaM5E3wkdnU/arcgis/rest/services/1582_Ming/FeatureServer]. Basemap: Esri, TomTom, Garmin, FAO, NOAA, USGS, © OpenStreetMap contributors, and the GIS User Community |
| Figure 2 | Present-day caldera (Lake Holon) | not in repository | [Bird, Maia (2017), eBON, Babblers, Sunbirds, and Volcano: A Trip Up Lake Holon,(https://ebonph.wordpress.com/2017/07/31/babblers-sunbirds-and-volcano-a-trip-up-lake-holon/)] |
| Figure 3 | Summer temperature anomalies, NH and Europe (1600–1680) | `Fig1_timeseries_JJA.pdf` | Own analysis, ModE-RA ensemble mean |
| Figure 4 | JJA temperature maps 1640–1645 | `Fig2_JJA_temp_maps_1640-1645.pdf` | Own analysis, ModE-RA ensemble mean |



## Scientific References

1. Chen, K., Ning, L., Liu, Z., Liu, J., Yan, M., Sun, W., et al. (2020). One drought and one volcanic eruption influenced the history of China: The Late Ming Dynasty mega-drought. Geophysical Research Letters, 47(16), e2020GL088124. https://doi.org/10.1029/2020GL088124
   
2.  Delfin, F. G., Newhall, C. G., Martinez, M. L., Salonga, N. D., Bayon, F. E. B., Trimble, D., Solidum, R. (1997). Geological, 14C, and historical evidence for a 17th Century Eruption of Parker Volcano, Mindanao, Philippines. Journal of the Geological Society of the Philippines, 52(1), 25–42.
   
3.  Gao, C., Ludlow, F., Matthews, J. A., Stine, A. R., Robock, A., Pan, Y., Breen, R., Nolan, B., & Sigl, M. (2021). Volcanic climate impacts can act as ultimate and proximate causes of Chinese dynastic collapse. Communications Earth & Environment, 2, Article 234. https://doi.org/10.1038/s43247-021-00284-7
   
4.  Global Volcanism Program. (n.d.). Mélébingóy (Volcano Number 271011). Smithsonian Institution. Retrieved 4 December 2026, from https://volcano.si.edu/volcano.cfm?vn=271011

5.  Stoffel, M., Corona, C., Ludlow, F., Sigl, M., Huhtamaa, H., Garnier, E., Helama, S., Guillet, S., Crampsie, A., Kleemann, K., Camenisch, C., McConnell, J., & Gao, C. (2022). Climatic, weather, and socio-economic conditions corresponding to the mid-17th-century eruption cluster. Climate of the Past, 18, 1083–1108. https://doi.org/10.5194/cp-18-1083-2022

6.  Yue, W., Chen, F., Torbenson, M. C. A., Zhao, X., Zeng, Z., Xu, Y., Hu, M., Wang, S., Hou, T., Zhang, H., Chen, Y. (2024). Late Ming Dynasty weak monsoon induced a harmonized megadrought across north-to-south China. Communications Earth & Environment, 5, Article 439. https://doi.org/10.1038/s43247-024-01602-5



## Data Sources
The climate analysis is based on the ModE-RA ensemble mean reconstruction.
The following climate variables were analysed:
Temperature
Sea-level pressure (SLP)
Precipitation

The main analysis focuses on the period 1640–1645, with additional historical context covering the mid-17th century.

Additional materials: Climatology III course materials.

Climate variables: Temperature, sea-level pressure (SLP), and precipitation.

Analysis period: 1640–1645, with additional historical context covering the mid-17th century.

---
*README generated with READMEBuilder on 02 December 2026.*
