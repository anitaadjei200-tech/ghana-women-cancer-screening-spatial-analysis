# Spatial Patterns of Cervical and Breast Cancer Screening among Women in Ghana

A geospatial analysis of the 2022 Ghana Demographic and Health Survey (GDHS), using R for survey-weighted estimation and ArcGIS (ArcMap) for spatial autocorrelation and hotspot analysis.

## 1. Background

Cervical and breast cancer are important cancers among women in Ghana, and prevention and early detection depend on women being able to reach screening and clinical breast examination. This project describes how common these two services are among women aged 25 to 49 years, how coverage differs between groups of women, and whether coverage is geographically clustered across Ghana.

An important distinction: the project maps **screening and examination coverage**, not cancer incidence or diagnosed cases.

## 2. Research questions

1. What proportion of women aged 25 to 49 years report ever having had a cervical cancer test or a clinical breast examination by a health care provider, and how does this differ by age, education, household wealth and place of residence?
2. Is screening coverage spatially clustered across the survey clusters?
3. Where are the statistically significant hot spots and cold spots of screening coverage?

## 3. Data

- **Survey:** 2022 Ghana Demographic and Health Survey (GDHS), implemented by the Ghana Statistical Service with the DHS Program (ICF).
- **Survey file:** Women's Individual Recode (Stata format). Outcome variables: `v484b` (ever tested for cervical cancer by a health care provider) and `v484a` (breasts examined for cancer by a health care provider). Other variables: age (`v012`, `v013`), education (`v106`), wealth index (`v190`), residence (`v025`), sampling weight (`v005`), primary sampling unit (`v021`) and strata (`v022`).
- **Cluster coordinates:** DHS GPS dataset for 618 survey clusters. The coordinates are randomly displaced by DHS for confidentiality (up to 2 km in urban and 5 km in rural areas, with 1% of rural clusters up to 10 km). For this survey, the displacement is restricted so that each cluster stays within its district.
- **Boundaries:** Ghana Statistical Service regional and district boundary shapefiles (file dated 8 March 2021).
- **Access and data protection:** DHS data are free but require registration and approval at [dhsprogram.com](https://dhsprogram.com), and the data were used only for the registered research project. Under the DHS terms of use, the survey microdata and cluster coordinates cannot be redistributed, so **neither is included in this repository**. Only code, aggregate tables and maps are shared.

## 4. Methods

### 4.1 Outcomes and sample (R)

Both screening questions were asked of all women aged 15 to 49. The analysis was restricted to **women aged 25 to 49 years (n = 9,510)**. For both outcomes, "yes" was coded 1 and "no" was coded 0. For cervical screening, 21 women who answered "don't know" were treated as missing, leaving 9,489 women. For clinical breast examination, all 9,510 women gave a yes or no answer.

### 4.2 Survey-weighted estimation (R)

Estimates account for the complex survey design using the `survey` package: the sampling weight (`v005` divided by 1,000,000), clusters (`v021`) and strata (`v022`). Weighted prevalence with 95% confidence intervals was calculated nationally and by age group, education, wealth quintile and residence. These comparisons are unadjusted (each characteristic is examined on its own).

### 4.3 Cluster-level dataset (R)

For each of the 618 survey clusters, the survey-weighted screening rate was calculated as the weighted number of screened women divided by the weighted number of women with a valid answer, multiplied by 100. The cluster rates were joined to the GPS dataset by cluster number and exported for ArcGIS. Clusters are small (median 15 women, range 6 to 27), so cluster rates are unstable. This is especially true for cervical screening, where the median cluster contained no screened woman.

### 4.4 Spatial analysis (ArcMap)

1. The cluster points and boundaries were projected to WGS 1984 UTM Zone 30N.
2. **Incremental Spatial Autocorrelation** (10 distance bands, beginning distance 44,009 m, increment 8,773 m, Euclidean distance, row standardisation) was run for each outcome to identify the distance at which spatial clustering peaks. The first peak occurred at 61,555 m for both outcomes.
3. **Global Moran's I** was calculated for each outcome using a fixed distance band of 61,555 m, Euclidean distance and row standardisation.
4. **Getis-Ord Gi\* hotspot analysis** was run for each outcome with the same fixed distance band, Euclidean distance and False Discovery Rate correction.

## 5. Results

### 5.1 Screening coverage and differences between groups of women

Screening coverage was low. Among women aged 25 to 49 years, the weighted prevalence of ever having had a cervical cancer test was **6.9%** (standard error 0.5 percentage points), and the weighted prevalence of ever having had a clinical breast examination was **22.5%** (standard error 0.8 percentage points).

Coverage differed strongly by education and household wealth. Cervical screening rose from 3.2% among women with no education to 19.7% among women with higher education, and from 2.0% in the poorest wealth quintile to 13.2% in the richest, roughly a six-fold difference in each case. Clinical breast examination followed the same pattern, from 9.9% to 48.7% across education levels and from 9.8% to 39.6% across wealth quintiles. Women in urban areas were screened about twice as often as women in rural areas (cervical screening 8.9% versus 4.0%; breast examination 27.9% versus 15.2%). Differences by age were small: cervical screening rose gradually from 5.5% in women aged 25 to 29 to 8.5% in women aged 45 to 49, while breast examination was between 20% and 25% in every age group with overlapping confidence intervals (Table 1). These comparisons are unadjusted, and because education, wealth and residence are related to each other, they should not be read as independent effects.

**Table 1. Weighted prevalence of cervical cancer screening and clinical breast examination among women aged 25 to 49 years, Ghana 2022 DHS**

| Characteristic | n | Cervical screening, % (95% CI) | Breast examination, % (95% CI) |
|---|---|---|---|
| **Age group** | | | |
| 25 to 29 | 2,386 | 5.5 (4.3 to 6.7) | 20.1 (17.9 to 22.3) |
| 30 to 34 | 2,228 | 6.9 (5.4 to 8.4) | 23.6 (21.2 to 25.9) |
| 35 to 39 | 2,021 | 7.1 (5.5 to 8.6) | 24.5 (21.7 to 27.2) |
| 40 to 44 | 1,646 | 7.1 (5.2 to 9.0) | 21.1 (18.5 to 23.8) |
| 45 to 49 | 1,229 | 8.5 (6.4 to 10.6) | 23.9 (20.4 to 27.3) |
| **Education** | | | |
| No education | 2,893 | 3.2 (2.2 to 4.3) | 9.9 (8.1 to 11.6) |
| Primary | 1,438 | 4.1 (2.7 to 5.6) | 14.4 (11.6 to 17.2) |
| Secondary | 4,123 | 6.0 (5.0 to 7.0) | 23.9 (21.9 to 25.8) |
| Higher | 1,056 | 19.7 (16.3 to 23.1) | 48.7 (44.6 to 52.7) |
| **Wealth quintile** | | | |
| Poorest | 2,270 | 2.0 (1.2 to 2.8) | 9.8 (8.0 to 11.6) |
| Poorer | 2,039 | 3.4 (2.4 to 4.4) | 14.0 (11.4 to 16.7) |
| Middle | 1,834 | 5.3 (3.6 to 7.0) | 18.2 (15.6 to 20.8) |
| Richer | 1,758 | 7.4 (5.5 to 9.4) | 23.4 (20.3 to 26.5) |
| Richest | 1,609 | 13.2 (11.1 to 15.3) | 39.6 (36.7 to 42.4) |
| **Residence** | | | |
| Urban | 4,705 | 8.9 (7.5 to 10.4) | 27.9 (25.7 to 30.1) |
| Rural | 4,805 | 4.0 (3.2 to 4.9) | 15.2 (13.4 to 17.0) |

The same table is in `outputs/screening_tables.csv`.

### 5.2 Global spatial autocorrelation

Both outcomes showed statistically significant but modest positive spatial autocorrelation across the 618 clusters. For clinical breast examination, Moran's I was 0.15 (z = 13.72, p < 0.001), and for cervical screening it was 0.08 (z = 7.55, p < 0.001). Clusters with similar screening rates therefore tend to lie near each other more than expected by chance, but the low index values show that this clustering accounts for only a small part of the variation between clusters. The large z-scores reflect the large number of clusters, not strong clustering. Incremental spatial autocorrelation peaked first at about 61.6 km for both outcomes, and this distance was used for the hotspot analysis. For breast examination a higher peak also occurred at about 114 km, so results depend somewhat on the spatial scale chosen.

### 5.3 Hot spots and cold spots

For **clinical breast examination** (Figure 1), hot spots are concentrated in the south of the country, in Greater Accra, along the Eastern and Central coast and in the south of the Western Region, with a scatter of weaker hot spots in Ashanti. Cold spots lie mainly in the Oti area and the adjoining parts of Savannah, Northern and Bono East, with a few in the far north. Most clusters show no significant local pattern.

![Figure 1. Hotspot analysis of clinical breast examination among women aged 25 to 49 years](maps/map1_breast_exam_hotspots.png)

For **cervical cancer screening** (Figure 2), the pattern is different. There are almost no cold spots, only two weak (90% confidence) ones in Oti. Hot spots form a dense group in the Northern Region near the Savannah border, a few lie in the far north near the Upper East and North East boundary, and a further group lies around Greater Accra and the Eastern Region, with two in Ashanti. Of the 47 hotspot clusters, 29 were urban and 18 were rural, so the hot spots are not limited to urban areas.

![Figure 2. Hotspot analysis of cervical cancer screening among women aged 25 to 49 years](maps/map2_cervical_screening_hotspots.png)

## 6. Discussion

Cervical cancer screening reaches only a small share of women aged 25 to 49 years, and clinical breast examination reaches a little over one in five. Coverage is strongly tied to education and wealth, and is higher in urban than in rural areas, so women with more education, more resources and urban residence are far more likely to have been screened.

The hotspot map for breast examination is consistent with this pattern, with hot spots in the south, where the largest cities are, and cold spots inland. The cervical map is less simple. Besides the hot spots around Greater Accra, it shows a dense group of hot spots in the Northern Region, and more than a third of the hotspot clusters were rural, so urban residence alone does not explain the geography. Possible explanations include local screening programmes or outreach activities, the availability of services in particular areas, and differences in awareness. These are **hypotheses for further work**, because this analysis did not test them.

## 7. Limitations

- **Cluster rates are unstable.** With a median of 15 women per cluster, and a median of zero screened women per cluster for cervical screening, individual cluster rates are noisy. Hotspot analysis reduces this by using neighbouring clusters, but local results should still be read as patterns and not as facts about particular places.
- **No district estimates.** There are 618 clusters spread over roughly 260 districts, so each district has only a few clusters. District boundaries are shown for context only, and district-level screening rates were not estimated.
- **Displaced coordinates.** Cluster locations are randomly displaced (within the district). Hot spots are therefore approximate areas and not exact communities, and no distances to health facilities were calculated, as DHS advises against this.
- **Modest clustering and scale dependence.** Moran's I values are low, and the choice of distance band affects the hotspot results, particularly for breast examination.
- **Projection.** WGS 1984 UTM Zone 30N was used. Ghana lies across UTM zones 30N and 31N, so distances in the far east are slightly less accurate.
- **Self-reported and "ever" measures.** The outcomes record whether a woman reports ever having been tested or examined, not whether screening was recent or regular, and "ever tested for cervical cancer" may not capture the type of test.
- **Unadjusted comparisons and no causal claims.** Differences between groups in Table 1 are not adjusted for each other, and the analysis describes patterns without showing causes.
- **Two separate analyses.** The survey-weighted estimates in Table 1 are nationally representative. The cluster-level spatial analysis is a separate exercise and should not be read as national prevalence.

## 8. Conclusion

Screening coverage among Ghanaian women aged 25 to 49 years is low, particularly for cervical cancer (6.9%), and it is concentrated among women who are more educated, wealthier and urban. Coverage is also spatially clustered, with significant but modest clustering, and the hotspot maps show where high and low coverage concentrate for each outcome. Possible extensions include survey-weighted multivariable regression to examine the factors together, and linking the results to district-level health service data.

## 9. Software

- R 4.6.1 with the packages `haven`, `survey` and `sf`
- ArcGIS (ArcMap) for spatial statistics and mapping
- Git and GitHub for version control

## 10. Repository structure

```
scripts/   01_outcomes_and_clusters.R   outcomes, sample, cluster-level rates
           02_weighted_tables.R         survey-weighted prevalence tables
outputs/   screening_tables.csv         weighted prevalence by group (aggregate)
maps/      hotspot maps (PNG)
```

## 11. How to reproduce

1. Request the 2022 Ghana DHS Women's Individual Recode (Stata format) and the GPS dataset from the DHS Program.
2. Edit the file paths at the top of each script.
3. Run `02_weighted_tables.R` to reproduce Table 1.
4. Run `01_outcomes_and_clusters.R` to create the cluster-level table, then join it to the GPS coordinates in ArcGIS and run the spatial statistics with the settings in section 4.4.

## 12. Data source and acknowledgement

Data come from the 2022 Ghana Demographic and Health Survey, obtained from the DHS Program under an approved data-access request and used only for the registered research project. The DHS Program, the Ghana Statistical Service and the survey respondents are gratefully acknowledged.

## 13. Author

**Anita Adjei**
Public health researcher with a focus on data analytics and non-communicable diseases
Email: anitaadjei200@gmail.com
