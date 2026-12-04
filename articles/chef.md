# Get started with chef

chef lets a report define each table once and serve it to every place
the report is read. One
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
call prints a numbered table in the paged PDF, keeping its rows whole
across pages and its caption with it, and shows the same table in the
web book.
[`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
gives the web book and Shiny an interactive table, to filter, sort and
export, from the same data. A report stops keeping a second copy of each
table, and a switch rewritten before each build, for each output.

## What does a table look like on the web?

The examples use 120 stream inventory sample sites that ship with chef,
from the BC Data Catalogue: the channel measured at each site, and the
surveyor’s comments. They make a long, wide table with long text, which
is where tables break in print.

``` r

f <- system.file("testdata", "fiss_sample_sites.csv", package = "chef")
sites <- utils::read.csv(f, na.strings = "", check.names = FALSE)
names(sites) <- gsub("_", " ", tolower(names(sites)))
dim(sites)
#> [1] 120  11
```

The table has 120 rows and 11 columns.
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
builds it with
[kableExtra](https://cran.r-project.org/package=kableExtra) and takes
its caption from `caption_text`. On a web page, like this one, the table
sits in a scroll box. In a
[bookdown](https://bookdown.org/yihui/bookdown/) web book the caption is
numbered, and `\@ref(tab:` with the chunk’s label refers to it.

``` r

chf_kable(sites, caption_text = "Stream inventory sample sites.")
```

| stream sample site id | gazetted name | survey date | surveyed length | channel width | wetted width | gradient | pool depth | dominant bed material | channel pattern | site comments |
|---:|:---|:---|---:|---:|---:|---:|---:|:---|:---|:---|
| 17305 | PHILLIPS RIVER | 2000-09-06 | 192 | 18.07 | 12.27 | 2.33 | 0.37 | Cobble | Sinuous | WATER: Conductivity too low to measure (\<10ms) |
| 17306 | PHILLIPS RIVER | 2000-09-07 | 140 | 13.60 | 9.95 | 5.67 | 0.24 | Cobble | Sinuous | SITE CARD: This site is located above the 10 and 25m falls on the Philips mainstem. MORPHOLOGY: LWD jam, while changing stream direction, would not hinder any u/s fish migration. |
| 17423 | MALLARD CREEK | 1998-08-22 | 203 | 2.42 | 1.15 | 10.75 | 0.11 | Cobble | Sinuous | COVER: Cover is more abundant than reach 1. SITE CARD: Irrigation pipe located just below culvert in reach 2 is removing most of the flow for about 30 m, and then dumps back into channel. |
| 17425 | HOGRANCH CREEK | 1998-08-18 | 210 | 3.17 | 2.03 | 4.75 | 0.26 | Cobble | Sinuous | COVER: Swift creek with good habitat |
| 17426 | HOGRANCH CREEK | 1998-08-21 | 100 | 7.70 | 3.70 | 22.00 | 0.23 | Cobble | Sinuous | CHANNEL: Falls and chutes are frequent in this reach. The reach is non-fish bearing. The gradient increases to \>30% above and below site. |
| 17427 | HOGGET CREEK | 1998-08-21 | 204 | 4.82 | 3.85 | 7.00 | 0.38 | Fines | Irregular, Wandering | MORPHOLOGY: Abundant amount of silt and clay. COVER: Very good habitat; deep pools and lots of cover. SITE CARD: Series of chutes and cascades throughout reach 2 in the mainstem below this site. Very probable that high velocity is the fish barrier. There is an irrigation dam located in reach 2 of the mainstem of Hogranch creek. |
| 17486 | CARBONATE CREEK | 1998-08-18 | 120 | 3.35 | 2.70 | 2.00 | 0.34 | Gravels | Sinuous | SITE CARD: Creek has been affected by the public. Lots of garbage in creek. Very close to private homes. SITE CARD: The dam is not considered a barrier in high flow. Fish were observed above. COVER: Abundant with fish; excellent cover. |
| 17505 | WILSON CREEK | 2000-09-30 | 100 | 9.63 | 7.85 | 2.50 | 2.60 | Rock | Sinuous | SITE CARD: there are bedrock islands SITE CARD: flood signs, yes LWD on bank 1m above water MORPHOLOGY: all habitat units excellent for fish activity SITE CARD: had to estimate all parameters due to depth and flow of water, \>6m deep in some areas |
| 17508 | FITZSTUBBS CREEK | 2000-09-27 | 100 | 18.42 | 14.77 | 1.00 | 1.33 | Fines | Sinuous | SITE CARD: had to estimate pools depths, to deep for meter stick |
| 17509 | FITZSTUBBS CREEK | 2000-09-05 | 100 | 4.26 | 3.63 | 3.00 | 0.24 | Fines | Irregular Meanders | CHANNEL: the bank shape is mostly sloping but very undercut where thalweg MORPHOLOGY: substrate changes from fines to cobbles covered in moss COVER: the majority of the stream cover is moderate except for a few sections with thick alder CHANNEL: the undercut banks in some areas are \<50cm above water, this stream must rage at freshet |
| 17521 | HAMLING CREEK | 2000-08-24 | 100 | 10.56 | 8.65 | 9.50 | 0.38 | Boulders | Sinuous | COVER: plenty of rootwads in stream that where cut and burnt MORPHOLOGY: this stream becomes braided below road SITE CARD: added salt block conductivity went from 27 to 98 |
| 17522 | HAMLING CREEK | 2000-09-14 | 100 | 3.44 | 3.08 | 26.50 | 0.35 | Rock | Sinuous | WATER: added salt block to raise conductivity from 7 to 52 MORPHOLOGY: approximately 100m d/s fo headwaters substrate consists predom. Of bedrock MORPHOLOGY: gradient and substrate change dramatically within site, should be a reach break |
| 17526 | BURKITT CREEK | 2000-09-18 | 100 | 20.88 | 12.62 | 4.00 | 0.41 | Cobble | Regular Meanders | CHANNEL: this section of the reach is braided with islands providing lots of OV COVER: there are a few log jams close together WATER: added salt block to raise conductivity from 23 to 141 |
| 17527 | KEENE CREEK | 2000-09-18 | 100 | 11.93 | 9.60 | 5.00 | 0.44 | Boulders | Irregular, Wandering | WATER: extremely fast flowing water WATER: added salt block to raise the conductivity from 50 to 136 CHANNEL: fines deposited along sides of channel downstream of slide |
| 17759 | BREADALBANE CREEK | 1998-09-01 | 100 | 1.70 | 1.56 | 1.00 | 0.33 | Fines | Irregular, Wandering | MORPHOLOGY: Braiding channels and islands throughout reach. Flood signs consist of spongy banks and water logged, dead, willow. |
| 17760 | BREADALBANE CREEK | 1998-09-01 | 100 | 2.40 | 2.37 | 1.50 | 0.51 | Fines | Irregular, Wandering | MORPHOLOGY: Flood signs include undercut banks, instream vegetation, abandoned off-channel habitats. There are occassional islands which may provide good habitat for fish. |
| 17761 | BREADALBANE CREEK | 1998-09-01 | 100 | 0.95 | 0.95 | 1.00 | 0.74 | Fines | Sinuous | CHANNEL: The pool depths are only depths not really pools as there were no riffles present |
| 17860 | MCNALLY CREEK | 1999-09-10 | 100 | 2.15 | 1.63 | 7.00 | 0.25 | Gravels | Irregular, Wandering | WATER: Water levels probably become lower during drier years. |
| 17863 | MURPHY CREEK | 1999-09-17 | 100 | 6.58 | 4.57 | 6.50 | 0.44 | Cobble | Sinuous | CHANNEL: Site near top of the 100m section is highly disturbed. Multiple channels are present and the channel is extremely aggraded. |
| 17880 | NOOTUM RIVER | 2001-09-27 | 170 | 16.98 | 16.82 | 0.50 | 1.34 | Fines | Sinuous | CHANNEL: Residual pools few- site is long glide habitat with occasional LWD influenced riffles COVER: localized rearing habitat cover present however mid-channel areas are predominantly open sand substrate. MORPHOLOGY: Gravel is very small and in limited amounts intermixed with sand. SITE CARD: Pink carcasses in channel |
| 17881 | NOOTUM RIVER | 2001-09-27 | 100 | 5.30 | 4.13 | 6.25 | 0.38 | Cobble | Sinuous | COVER: Cutblock on L. bank reaches to stream bank at 0+040m to 0+050m. SITE CARD: Access to site from Nootum mainline at 15 km sign down very steep, thickly vegetated bank, heavy slash. Previous hipchain noted in stream. |
| 17938 | ALEXANDER CREEK | 2001-08-30 | 200 | 14.98 | 4.93 | 1.25 | 0.36 | Fines | Irregular Meanders | SITE CARD: Electro-fishing effort: 501 seconds @ 250 volts. Lake chub, longnose sucker and longnose dace captured. |
| 17939 | ALEXANDER CREEK | 2001-08-30 | 150 | 6.97 | 6.60 | 0.50 | 0.98 | Fines | Irregular Meanders | SITE CARD: Electro-fishing effort: 209 seconds @ 250 volts Lake chub and white sucker captured. WATER: Water tannic. CHANNEL: Backful depth = residual pool depth due to large channel morphology. |
| 17961 | LITTLE TOBA RIVER | 1999-08-25 | 289 | 67.50 | 38.33 | 3.33 | 1.33 | Cobble | Irregular, Wandering | SITE CARD: The full 10x the bankfull width was not surveyed in this reach as the stream was uncrossable and therefore all measurements were ground estimates. |
| 17965 | LITTLE TOBA RIVER | 1999-08-28 | 128 | 13.17 | 11.00 | 6.00 | 0.77 | Boulders | Irregular, Wandering | WATER: Electrofishing cancelled due to hazardous conditions. |
| 17966 | LITTLE TOBA RIVER | 1999-08-28 | 150 | 15.33 | 11.67 | 7.50 | 0.45 | Boulders | Sinuous | WATER: Too fast to cross |
| 17968 | LUNAR CREEK | 1999-08-27 | 135 | 17.50 | 15.50 | 1.67 | 0.55 | Gravels | Sinuous | WATER: Water level too high to cross river. |
| 18098 | MOOSE CREEK | 1998-09-04 | 601 | 5.55 | 4.37 | 9.50 | 0.34 | Boulders | Regular Meanders | CHANNEL: Channel avulsing into avalanche colluvial deposits. CHANNEL: Numerous boulder falls to 1.5m. WATER: pH meter broken. |
| 18214 | DAINARD CREEK | 1998-09-03 | 600 | 23.83 | 9.21 | 3.25 | 0.45 | Cobble | Irregular, Wandering | CHANNEL: Large debris jam causing downstream channel widening and braiding. Large amounts of wedge sediment remains upstream. |
| 18215 | DAINARD CREEK | 1998-09-03 | 200 | 6.35 | 5.92 | 6.00 | 0.29 | Boulders | Irregular, Wandering | CHANNEL: Stable natural boulder step pool habitat with conifers on banks. Moss throughout channel. Fairly confined with good flow. |
| 18216 | DAINARD CREEK | 1998-09-03 | 200 | 2.23 | 2.23 | 1.00 | 0.20 | Fines | Tortuous Meanders | CHANNEL: Tortuous meander alpine meadow channel with riffle/glide habitat. Good cutbank and over vegetation. High turbidity throughout. |
| 18268 | QUILCHENA CREEK | 1998-09-16 | 100 | 5.30 | 4.87 | 1.00 | 0.83 | Gravels | Sinuous | CHANNEL: channel passes through the middle of an open field. water is taken for irrigation |
| 18269 | POTHOLE CREEK | 1998-09-13 | 305 | 14.33 | 5.17 | 3.00 | 0.80 | Cobble | Irregular Meanders | CHANNEL: very good fish habitat |
| 18278 | PIMAINUS CREEK | 1998-09-14 | 100 | 2.04 | 1.29 | 1.00 | 0.33 | Fines | Sinuous | CHANNEL: numerous undercut banks throughout site. sand and fines dominate above BD. BD is 55m from road. |
| 18280 | POTHOLE CREEK | 1998-09-22 | 100 | 2.95 | 1.92 | 4.00 | 0.12 | Cobble | Irregular Meanders | CHANNEL: good cover for fish |
| 18312 | KLOKLOWUCK CREEK | 1998-09-21 | 100 | 1.80 | 0.83 | 7.00 | 0.18 | Boulders | Sinuous | CHANNEL: clear water, good flow at top of reach. lower in reach there is little flow. |
| 18431 | QUEEST CREEK | 1999-09-14 | 639 | 4.98 | 4.47 | 3.00 | 0.40 | Cobble | Sinuous | MORPHOLOGY: Channel morphology bordering between RP and CP with boulder, cobble and wood. SITE CARD: Very few aquatic insects. Only 1 Rb captured despite 200m of habitat sampled. Very low densities. Fish possibly downstream migrants. CHANNEL: Cascade section between 200 - 389m upstream into site. |
| 18438 | OLD TOWN CREEK | 1999-09-21 | 200 | 2.22 | 1.38 | 13.50 | 0.28 | Cobble | Sinuous | CHANNEL: Natural stable CP channel with moss to banks in mature forest. Some evidence of aggradation and scour along streambanks and behind LWD. SITE CARD: New road built in lower reach with moderate to high amounts of sedimentation downstream of culvert. |
| 18456 | TENTFIRE CREEK | 1998-08-02 | 100 | 0.47 | 0.00 | 15.67 | 0.10 | Gravels | Sinuous | SITE CARD: Site located in a sub-alpine meadow WATER: No water, no shocking |
| 18463 | TENTFIRE CREEK | 1998-07-30 | 150 | 13.52 | 3.27 | 2.50 | 0.32 | Cobble | Irregular, Wandering | MORPHOLOGY: Wide flood plain. 2m high rafted debris. |
| 18474 | CLUB CREEK | 1998-07-30 | 100 | 11.75 | 6.93 | 2.33 | 0.65 | Cobble | Sinuous | COVER: Outstanding pools created by LWD |
| 18531 | SWIFT RIVER | 1998-10-04 | 100 | 0.50 | 0.35 | 33.33 | 0.01 | Fines | Straight | COVER: Instream vegetation includes small-fruited bulrush, cattail in short (3m) flat near river. MORPHOLOGY: Fines 60%, Gravels 40%. Fines dominate with a thin layer of gravel. |
| 18533 | SWIFT RIVER | 1998-09-30 | 817 | 259.33 | 38.85 | 0.50 | 0.62 | Gravels | Irregular Meanders | CHANNEL: Refer to aerial photo for bars and channel braiding. Sandbars in channel have been bulldozed and piled for 500m, and there is also cattle activity in channel, which have impacted fish habitats. MORPHOLOGY: Gravel 70%, Cobble 20%, Fines 10%. Scattered boulders. SITE CARD: See also Site 222 at confluence with Fraser River for fish sampling (only) results where the channel is highly braided and a range of high value rearing habitats for juv CH (and RB), as well as other non-game species (PCC, CMC, CSU, LDC) were sampled. |
| 18534 | TAKO CREEK | 1998-10-11 | 300 | 7.13 | 3.77 | 2.75 | 0.33 | Gravels | Irregular, Wandering | CHANNEL: Canyon banks are bedrock (20m long). Fish caught above cascade (1.5m). RB only caught. Elsewhere banks are fines, gravels. |
| 18535 | MARVIN CREEK | 1998-10-20 | 210 | 2.42 | 1.87 | 3.50 | 0.36 | Gravels | Irregular Meanders | SITE CARD: Site done at the road crossing at upstream end. MORPHOLOGY: Gravel 70%, Fines 30%. Fines 70% sand and 30% silt. COVER: Cover total 10% - horsetail, grass and an unknown aquatic. |
| 18563 | STEWART CREEK | 1999-07-09 | 250 | 3.40 | 3.37 | 8.25 | 0.47 | Gravels | Sinuous | SITE CARD: Fish Collection Form \#006702 |
| 18565 | WALLACE CREEK | 2001-10-02 | 100 | 2.60 | 1.05 | 4.50 | 0.27 | Gravels | Sinuous | CHANNEL: intermittent pockets of water. Possible undergound flow. Ef upstream from10km. No other barriers. Walked 400 m u/s from 10km and no barriers observed. CHANNEL: intermittent pockets of water. Possible undergound flow. Ef upstream from10km. No other barriers. Walked 400 m u/s from 10km and no barriers observed. |
| 18566 | CHRISTENSEN CREEK | 1999-07-12 | 300 | 3.55 | 3.87 | 6.75 | 0.57 | Cobble | Sinuous | SITE CARD: Fish Collection form \#003482. Fish may not have moved into upper stream due to low water temp. Aquatic invert sample taken. |
| 18567 | LEE CREEK | 2001-09-28 | 100 | 1.88 | 1.17 | 6.50 | 0.09 | Gravels | Sinuous | CHANNEL: several RB observed during stream card. CHANNEL: several RB observed during stream card. |
| 18568 | CARMI CREEK | 1999-07-08 | 150 | 0.85 | 0.77 | 3.25 | 0.15 | Gravels | Sinuous | SITE CARD: Fish Collection Form \#006704 |
| 18571 | MANNING CREEK | 1998-10-06 | 200 | 6.98 | 3.18 | 24.00 | 0.27 | Boulders | Sinuous | CHANNEL: falls and cascade start at 350m, EF for 200m found fish - seen fish right up to the falls |
| 18593 | CASCADE CREEK | 2000-09-11 | 100 | 16.47 | 13.05 | 2.50 | 0.83 | Cobble | Sinuous | COVER: A relatively large portion of the left bank is bordered by the road with shrubs and small conifers and deciduous trees holding up the banks. COVER: Many of the pools are composed completely of fines. MORPHOLOGY: Above the log jam (at the falls), substrate consists of C and G; upstream (at 2nd log jam), substrate consists of C and B. MORPHOLOGY: Texture of the left bank consists mostly of cobble-sized, turquoise bedrock. COVER: Lots of LWD pileups along banks, with lots of cut LWD in jams. MORPHOLOGY: Fines deposited on top of cobbles and lots of gravels along sides of channel. |
| 18594 | CASCADE CREEK | 2000-09-08 | 120 | 10.27 | 7.89 | 6.00 | 0.70 | Boulders | Sinuous | CHANNEL: This reach is primarily whitewater/cascades with few resting areas. Side channels (2 dry) have lots of fines and gravels deposited. COVER: There are lots of log jams. MORPHOLOGY: The banks are slumping into the creek (30 m upstream of first slump is another slump). WATER: The temperature at the time of shocking dropped to 4.0 degrees Celsius. |
| 18595 | CASCADE CREEK | 2000-09-08 | 100 | 12.48 | 10.57 | 2.50 | 0.65 | Cobble | Sinuous | MORPHOLOGY: Fines deposited along the sides of channel - perhaps from landslides upstream. COVER: Lots of LWD jams. MORPHOLOGY: Lots of potential landslide areas between the road and creek. COVER: Most of the riparian zone consists of shrubs growing in avalanche chutes, but there is small pockets of mature conifers. |
| 18596 | CASCADE CREEK | 2000-09-09 | 100 | 10.43 | 8.49 | 0.50 | 0.82 | Cobble | Irregular, Wandering | MORPHOLOGY: Left bank is eroding throughout reach. MORPHOLOGY: Lots of gravels and fines deposited along sides of channel; some sediment cover on top of cobbles. COVER: Bridge debris laid in reach providing cover. MORPHOLOGY: Lots of sediment wedges. WATER: Temperature dropped 1 degree Celsius overnight (4.5-3.5). |
| 18598 | CASCADE CREEK | 2000-09-12 | 100 | 7.68 | 5.97 | 11.50 | 0.47 | Boulders | Sinuous | MORPHOLOGY: Fines deposited along the sides of stream. MORPHOLOGY: The tributary attached to this site has a side channel that flows into the stream. The is an abandoned channel attached to this site. |
| 18610 | FAITH CREEK | 1999-08-24 | 100 | 10.38 | 6.47 | 6.67 | 0.43 | Boulders | Sinuous | SITE CARD: Site 100m above mouth, bottom of reach. MORPHOLOGY: Barrier below site stops fish passage from Dog creek. |
| 18611 | FAITH CREEK | 1999-09-27 | 324 | 7.15 | 3.98 | 16.00 | 0.81 | Boulders | Sinuous | SITE CARD: Site below trib -49700. Very hard access. |
| 18699 | HUME CREEK | 1999-09-21 | 200 | 17.70 | 14.32 | 8.25 | 0.23 | Cobble | Sinuous | CHANNEL: Very steep |
| 18701 | HUME CREEK | 1999-08-13 | 100 | 6.28 | 5.05 | 1.50 | 0.20 | Cobble | Irregular, Wandering | SITE CARD: DID NOT FISH SAMPLE. 5 SITES SAMPLED DOWNSTREAM BETWEEN THE CHUTE IN REACH 10 OF HUME. THE CHUTE FALLS IN REACH 6 OF 70800 AND NO FISH WERE CAPTURED. THIS REACH IS BETWEEN A LARGE CHUTE DOWNSTREAM AND FALLS UPSTREAM. |
| 18721 | HAINES CREEK | 2000-09-26 | 100 | 3.06 | 2.36 | 0.50 | 0.43 | Boulders | Sinuous | CHANNEL: BD NEAR UPSTREAM END OF SITE (IMPASSABLE AT LOW FLOWS). CHANNEL BEGINS TO ALTERNATE POND/STREAM 50 M DOWNSTREAM OF SITE (ROLL 6-29) |
| 18722 | HAINES CREEK | 2000-09-24 | 200 | 3.07 | 2.35 | 0.50 | 0.33 | Cobble | Irregular Meanders | CHANNEL: ABUNDANT MILFOIL AND BRANCHING PLANTS IN CHANNEL. CHANNEL DRYS IN SECTIONS WITH ALTERNATING PONDS AND LOW FLOW |
| 18758 | KLOCH CREEK | 1999-08-10 | 100 | 1.03 | 0.85 | 5.00 | 0.06 | Gravels | Straight | COVER: THE RIPARIAN HABITAT ON THE LEFT BANK IS A CLEARCUT. |
| 18766 | TAKATOOT CREEK | 1999-08-05 | 100 | 8.10 | 5.93 | 1.00 | 0.40 | Cobble | Sinuous | MORPHOLOGY: THE BANK SHAPE SWITCHES BETWEEN THE LEFT AND RIGHT, DEPENDING ON THE WAY THE RIVER CUTS. MORPHOLOGY: BOULDERS ARE A COMMON SUBSTRATE. |
| 18768 | TAKATOOT CREEK | 1999-08-08 | 150 | 8.59 | 8.25 | 1.33 | 0.46 | Cobble | Sinuous | CHANNEL: ONLY FOUR RESIDUAL POOLS EXISTED IN THE 150M SAMPLE SITE. SITE CARD: THE UPPER LIMIT OF SAMPLE SITE IS ACTUALLY 50 M U/S OF GPS POSITION. |
| 18769 | TAKATOOT CREEK | 1999-08-06 | 100 | 5.20 | 5.20 | 0.00 | 1.00 | Fines | Regular Meanders | CHANNEL: THE WETTED WIDTH WAS MEASURED THE SAME AS THE CHANNEL BECAUSE MOST OF THE WATER WAS CONFINED TO THE CHANNEL. SITE CARD: THE RESIDUAL POOL IS ACTUALLY THE AVERAGE CHANNEL DEPTH. CHANNEL: BANK NOT REALLY HIGHER THAN WATER. |
| 18798 | PEARSON CREEK | 1999-08-27 | 100 | 3.78 | 3.70 | 3.67 | 0.33 | Gravels | Irregular, Wandering | SITE CARD: Site bottom of reach above road. MORPHOLOGY: Beaver dams are in the top of reach 1. |
| 18800 | ARMSTRONG CREEK | 1999-09-20 | 200 | 15.65 | 3.68 | 17.75 | 0.18 | Gravels | Tortuous Meanders | SITE CARD: Site bottom of reach. MORPHOLOGY: High flooding throughout vegetation with no defined channel. |
| 18802 | FULLMER CREEK | 1999-09-29 | 200 | 7.57 | 6.00 | 12.00 | 0.33 | Cobble | Sinuous | SITE CARD: Site middle of reach. Photos did not turn out. |
| 18803 | FULLMER CREEK | 1999-09-21 | 215 | 1.72 | 1.53 | 10.67 | 0.21 | Cobble | Sinuous | SITE CARD: Site top of reach below lake. MORPHOLOGY: Below site gradient is 75%. WATER: Lake is not deep enough to support fish through winter. |
| 18910 | CHAMBERS CREEK | 2000-12-01 | 150 | 9.00 | 8.00 | 5.00 | 2.50 | Boulders | Sinuous | SITE CARD: site=UTM=above 1st chute CHANNEL: FPC=S5 |
| 18911 | CHAMBERS CREEK | 2000-12-02 | 100 | 5.18 | 4.53 | 6.50 | 0.39 | Boulders | Straight | SITE CARD: site=UTM=near lower boundary d/s from ILP 81087 SITE CARD: Added reach instead of reach 8 to confirm fish absence in best available habitat above cascades d/s MORPHOLOGY: 8m falls observed from helicopter in reach 6 above cascade. CHANNEL: FPC=S5 |
| 18952 | MCNAIRN CREEK | 1998-08-06 | 100 | 1.93 | 1.24 | 6.50 | 0.27 | Gravels | Sinuous | WATER: recent rainfall |
| 18964 | DOONAN CREEK | 1998-08-06 | 110 | 1.28 | 0.40 | 4.67 | 0.08 | Cobble | Sinuous | WATER: Most of the wetted parts of the stream are standing water WATER: Too shallow to shock |
| 18997 | HEAKAMIE RIVER | 2000-09-18 | 100 | 2.97 | 0.53 | 12.75 | 0.23 | Cobble | Sinuous | CHANNEL: stream runs subsurface approx. 30m upstream from the road. WATER: water appears to run subsurface under road as well. SITE CARD: This site replaces 900-406900-11600, reach 10 (Jewakwa) CHANNEL: Trib. Gradient increases around area of subsurface flow approx. 30m upstream from bridge. SITE CARD: substrate: gravels present as well CHANNEL: stream not visible on NTS, only at 1:20000 scale SITE CARD: Site appears to be located in what would be reach 1. Trib. Not broken out into reaches. |
| 18999 | HOMATHKO RIVER | 2000-09-18 | 75 | 5.70 | 3.97 | 2.00 | 0.21 | Fines | Sinuous | CHANNEL: stream is filled with alder leaves CHANNEL: This stream flows into ILP 3 - 75m downstream from road crossing SITE CARD: this site replaces 900-406900-10500, reach 5 |
| 19004 | TOBA RIVER | 2000-09-13 | 110 | 30.86 | 27.86 | 9.33 | 0.28 | Cobble | Sinuous | SITE CARD: High number of fines also present from glacial meltwater MORPHOLOGY: Cascades all throughout this reach WATER: conductivity \<10ms |
| 19006 | KLITE RIVER | 2000-09-13 | 201 | 40.88 | 29.05 | 5.50 | 0.32 | Cobble | Sinuous | WATER: conductivity \<10ms |
| 19008 | BOYLE CREEK | 2000-09-13 | 103 | 11.10 | 7.58 | 3.50 | 0.63 | Gravels | Irregular, Wandering | WATER: conductivity \<10ms |
| 19010 | FILER CREEK | 2000-09-13 | 300 | 224.17 | 42.50 | 1.00 | 0.32 | Cobble | Sinuous | CHANNEL: Channel widths hipchained, with the wetted distances being estimated WATER: conductivity \<10ms SITE CARD: Substrate is 95% cobble and 5% gravel. |
| 19012 | FILER CREEK | 2000-09-12 | 242 | 24.67 | 16.83 | 6.00 | 0.51 | Boulders | Sinuous | WATER: Stream not crossable due to high and fast water. SITE CARD: Only edge habitat was sampled due to safety concerns WATER: conductivity \<10ms |
| 19016 | HEADWALL CREEK | 2000-09-12 | 200 | 41.09 | 36.90 | 3.00 | 0.25 | Cobble | Sinuous | WATER: turbidity due to glacial meltwater WATER: conductivity \<10ms |
| 19018 | RACOON CREEK | 2000-09-13 | 200 | 32.88 | 26.97 | 7.33 | 0.42 | Cobble | Sinuous | SITE CARD: Immediate riparian veg. Includes alders and willows. |
| 19022 | RACOON CREEK | 2000-09-13 | 200 | 14.30 | 11.00 | 5.50 | 0.37 | Cobble | Sinuous | COVER: Abundance of willow along stream bank which acts as overhanging veg. WATER: conductivity \<10ms |
| 19024 | JIMMIE CREEK | 2000-09-12 | 200 | 39.59 | 28.47 | 4.33 | 0.16 | Boulders | Sinuous | SITE CARD: Abundance of willow as riparian veg. MORPHOLOGY: Also a lot of fines from glacial meltwater WATER: conductivity \<10ms |
| 19026 | EAST TOBA RIVER | 2000-09-12 | 200 | 80.00 | 43.57 | 1.67 | 0.17 | Cobble | Sinuous | SITE CARD: substrate: also a lot of fines present, presumably from glacial meltwater CHANNEL: Multiple channels resulted from very high flows in fall and spring. |
| 19028 | ZOLTAN CREEK | 2000-09-12 | 150 | 14.50 | 11.17 | 2.67 | 0.17 | Cobble | Straight | WATER: Water is moderately turbid due to glacial run-off. |
| 19032 | BREM RIVER | 2000-09-14 | 205 | 25.33 | 19.83 | 2.00 | 0.23 | Cobble | Sinuous | SITE CARD: Lots of deep pools, however the riffle crest is approx. 0.4m at most of them. Therefore residual depths are low. WATER: Stream too deep and fast to cross. |
| 19040 | HILLIS CREEK | 2000-09-14 | 150 | 15.02 | 10.07 | 1.38 | 0.44 | Cobble | Sinuous | SITE CARD: Riparian veg includes willows WATER: conductivity \<10ms |
| 19042 | LARSON CREEK | 2000-09-15 | 205 | 14.83 | 10.87 | 2.67 | 0.36 | Cobble | Sinuous | SITE CARD: Majority of riparian vegetation is willows with the occasional mature conifer along bank. |
| 19046 | QUATAM RIVER | 2000-09-11 | 254 | 24.17 | 13.50 | 3.50 | 0.83 | Boulders | Sinuous | WATER: stream too deep and fast to cross |
| 19048 | QUATAM RIVER | 2000-09-11 | 100 | 6.15 | 3.30 | 6.00 | 0.30 | Cobble | Sinuous | SITE CARD: Other riparian veg. Consists of willows and alders. COVER: The majority of overhanging veg. Is willow. WATER: turbidity \<10ms |
| 19052 | SOUTHGATE RIVER | 2000-09-16 | 140 | 104.17 | 83.50 | 2.00 | 0.20 | Cobble | Straight | SITE CARD: Replacement site for 900-404100-50400, reach 1 (Raleigh Creek) WATER: Stream too fast and deep to measure or estimate pool depths. |
| 19056 | ELLIOT CREEK | 2000-09-16 | 226 | 32.00 | 27.17 | 4.00 | 0.24 | Cobble | Sinuous | WATER: Stream too fast and deep to cross. SITE CARD: Pool depths measured from edge of stream. WATER: conductivity \<10ms |
| 19058 | HOMATHKO RIVER | 2000-09-17 | 110 | 285.00 | 163.33 | 3.00 | 0.23 | Cobble | Sinuous | SITE CARD: Replacement site for 900-406900-21700, reach 11. |
| 19060 | SMITH CREEK | 2000-09-15 | 110 | 21.50 | 19.00 | 3.00 | 0.39 | Cobble | Sinuous | WATER: Stream too deep and fast to cross. Edge habitat sampled for fish. |
| 19064 | BREW CREEK | 2000-09-17 | 200 | 124.17 | 32.50 | 3.33 | 0.28 | Cobble | Irregular, Wandering | WATER: conductivity \<10ms |
| 19079 | CLEMENT CREEK | 1999-08-30 | 100 | 3.95 | 2.66 | 10.00 | 0.38 | Cobble | Sinuous | WATER: Flow severly altered to provide irrigation for farmers, water pipes present MORPHOLOGY: Sections of bedrock create falls and chutes CHANNEL: Reach 1 should be moved to first set of falls |
| 19083 | CHRISTENSEN CREEK | 1999-08-27 | 100 | 1.46 | 1.55 | 8.50 | 0.21 | Gravels | Sinuous | MORPHOLOGY: Good habitat however several small drops ranging from 0.5-1m were seen in reach 4 SITE CARD: No fish recorded in reach 1 by TCL |
| 19093 | ARTHURS CREEK | 1999-09-25 | 100 | 8.31 | 18.55 | 3.50 | 0.42 | Boulders | Sinuous | MORPHOLOGY: Large barrier at reach 1-2, prevent upstream movement from Rendell Creek but all of Arthurs considered fish bearing due to stocked lake |
| 19096 | BEHRMAN CREEK | 2001-08-10 | 200 | 8.73 | 5.83 | 39.67 | 0.38 | Cobble | Sinuous | MORPHOLOGY: Very steep channel with sedimentation. Small sets of falls throughout reach and 1large falls. No fish captured. |
| 19097 | BEHRMAN CREEK | 2001-08-10 | 265 | 12.35 | 11.30 | 13.33 | 0.57 | Cobble | Sinuous | CHANNEL: Suspect no fish captured due to gradient barriers downstream. Lots of LWD jams throughout reach. Stream appears to get very high flows that probably create and flush out log jams every year. |
| 19098 | BEHRMAN CREEK | 2001-08-10 | 200 | 8.93 | 5.55 | 13.33 | 0.32 | Cobble | Sinuous | CHANNEL: Avalanche chutes cross stream completely in some areas. |
| 19099 | BEHRMAN CREEK | 2001-08-10 | 200 | 8.20 | 4.75 | 8.33 | 0.08 | Cobble | Irregular, Wandering | WATER: The stream and lake are very turbid. |
| 19100 | BEHRMAN CREEK | 2001-08-10 | 200 | 6.12 | 3.67 | 8.67 | 0.05 | Gravels | Sinuous | CHANNEL: This reach has large amounts of braiding. |
| 19210 | ANTONELLI CREEK | 2001-09-06 | 500 | 1.55 | 1.02 | 1.13 | 0.17 | Fines | Sinuous | SITE CARD: POC 10 668478 6259965 and POT 10 668337 6260384 WATER: lots of algae and vascular plants in the water COVER: riparian zone destroyed by beavers above the road crossing MORPHOLOGY: multiple, old, non-functioning, beaver dams present SITE CARD: no beaver dams inhibiting U/S migration of fish present in survey |
| 19214 | MACKIE CREEK | 2001-09-07 | 500 | 1.25 | 0.28 | 1.00 | 0.15 | Fines | Sinuous | WATER: no flow at time of sampling, only stagnant pools of standing water, EF 300m of stagnant pools, no flow SITE CARD: pH meter has water damage unable to obtained reading |
| 19223 | PRESPATOU CREEK | 2001-09-14 | 500 | 1.83 | 1.83 | 0.75 | 0.00 | Fines | Irregular Meanders | MORPHOLOGY: No residual pools located in the large cahnnel morphology, uniform depth |
| 19279 | YAHWA CREEK | 1999-07-07 | 100 | 9.50 | 9.50 | 0.50 | 0.88 | Fines | Irregular, Wandering | CHANNEL: Stream channel is mapped incorrectly. Upstream pond does not exist and the channel flows through wetland and connects to lake at downstream end of the reach, further to the north that shown on the map. CHANNEL: Measurements estimated at OWB (Methods GE). MORPHOLOGY: Stream reach is largely beaver dam impounded OWB. Water flows over top of dams and through various channels to next OWB location. |
| 19280 | INATI CREEK | 1999-07-12 | 300 | 4.05 | 3.02 | 8.00 | 0.34 | Cobble | Sinuous | CHANNEL: Downstream of cascade, gradient is approximately 20%. CHANNEL: There is no obstruction for fish, from the CV to start of Reach 2. SITE CARD: UTM u/s 10V.467750.6177630 (GIS). |
| 19283 | MESILINKA RIVER | 1999-07-29 | 150 | 8.85 | 7.72 | 1.00 | 0.35 | Cobble | Irregular, Wandering | SITE CARD: Sampled the side channel of the Mesilinka River downstream of the pond. CHANNEL: All measurements are for the side channel only. SITE CARD: Sample site located on LP 92377 Reach 1, but it is really a side channel of the Mesilinka River. |
| 19317 | OLE CREEK | 1999-07-16 | 200 | 10.95 | 7.78 | 3.67 | 0.28 | Boulders | Sinuous | SITE CARD: Upstream of falls on Reach 3, lack of fish in reach probably result of falls downstream of site. MORPHOLOGY: Extensive bars present. Stream must have very high discharge during snow melt. CHANNEL: Limited number of pools. Most slow water is behind boulders, resulting in low residual pool depths. |
| 19321 | FAST CREEK | 1999-07-10 | 130 | 8.73 | 6.87 | 3.50 | 0.65 | Boulders | Sinuous | MORPHOLOGY: Mixture of bed material types, ranging from gravel to bedrock. COVER: Habitat seems more suitable for BT, rather than RB, due to the velocity and cover types (lack of LWD). |
| 19322 | FAST CREEK | 1999-07-10 | 100 | 2.48 | 2.48 | 3.50 | 0.37 | Gravels | Irregular Meanders | SITE CARD: Sampled near upstream end of reach. LWD is more abundant in lower sections of the stream. |
| 19328 | OSILINKA RIVER | 1999-08-01 | 300 | 14.03 | 13.90 | 0.15 | 1.45 | Gravels | Irregular Meanders | CHANNEL: All channel measurements are for the main channel of the river. Several side channels exist within the flood plain, but they are not included. CHANNEL: Pool depths measured using metre stick and some estimation because of depth. SITE CARD: pH meter malfunctioned. |
| 19329 | OSILINKA RIVER | 1999-08-19 | 163 | 15.10 | 14.38 | 2.00 | 2.18 | Gravels | Irregular Meanders | SITE CARD: Upstream UTM 10.328148.6226616 CHANNEL: Channel width measurement of 27.8 m was taken at a widening of the river, where mid channel bar was located. |
| 19333 | JIM MAY CREEK | 1999-07-31 | 160 | 5.07 | 4.65 | 6.67 | 0.32 | Boulders | Sinuous | MORPHOLOGY: Variety of substrates present, including gravel. Some areas with bedrock and steep banks. |
| 23490 | CROCKER CREEK | 1999-09-18 | 600 | 11.60 | 10.90 | 5.75 | 1.02 | Cobble | Sinuous | SITE CARD: Some small canyons along the reach, no real barriers. Cobbles and boulders run the entire reach. Lower reach break moved d/s to below cascade/falls complex. Site was 600 m long, walked 3000 m of reach and found no significant changes. SITE CARD: Probable fall/barrier at bottom of this reach (ie., reach 2). See features and photos. SITE CARD: Some small canyons along the reach, no real barriers. Cobbles and boulders run the entire reach. Lower reach break moved d/s to below cascade/falls complex. Site was 600 m long, walked 3000 m of reach and found no significant changes. SITE CARD: Probable fall/barrier at bottom of this reach (ie., reach 2). See features and photos. SITE CARD: Some small canyons along the reach, no real barriers. Cobbles and boulders run the entire reach. Lower reach break moved d/s to below cascade/falls complex. Site was 600 m long, walked 3000 m of reach and found no significant changes. SITE CARD: Probable fall/barrier at bottom of this reach (ie., reach 2). See features and photos. SITE CARD: Some small canyons along the reach, no real barriers. Cobbles and boulders run the entire reach. Lower reach break moved d/s to below cascade/falls complex. Site was 600 m long, walked 3000 m of reach and found no significant changes. SITE CARD: Probable fall/barrier at bottom of this reach (ie., reach 2). See features and photos. |
| 55194 | KLUSKUS CREEK | 1999-07-12 | 125 | 7.65 | 7.65 | 2.50 | 0.52 | Gravels | Irregular Meanders | MORPHOLOGY: Bed material consists of 60% cobble, 30% gravels and 10% boulders. CHANNEL: The flow stage was high at time of survey - full to top of banks and flooded over the top of the banks by 0.1 - 0.2 m in some portions of the site. COVER: Abundant sedge along the channel banks in the downstream portion of the site (near Kluskus Lake). SITE CARD: According to a local resident, rainbow trout are present here in the spring and then move upstream into next lake. Rainbow trout then return to this site in October. High summer water temperatures likely limit the use of this habitat by salmonids. |
| 75073 | STELKUZ CREEK | 1997-08-16 | 230 | 10.15 | 10.15 | 0.50 | 2.71 | Fines | Irregular, Wandering | WATER: Only fines in channel, no subdom., D(cm), D95 measurements possible. D95 set to 0.1 due to FDIS requirements. CHANNEL: No riffle found, no residual depths possible, just pools depths. SITE CARD: Trout seen in stream. Slow flow, but lots of water. If gradient increases then probably gravels would be present. WATER: Flood sign: Dead sedges in OV. WATER: Only fines in channel, no subdom., D(cm), D95 measurements possible. D95 set to 0.1 due to FDIS requirements. CHANNEL: No riffle found, no residual depths possible, just pools depths. SITE CARD: Trout seen in stream. Slow flow, but lots of water. If gradient increases then probably gravels would be present. WATER: Flood sign: Dead sedges in OV. |

Stream inventory sample sites. {.table .chf-kable .table
.table-condensed .table-responsive
style="font-size: 11px; margin-left: auto; margin-right: auto;"}

## What does the same table look like in the paged PDF?

The same chunk, knit to a
[pagedown](https://github.com/rstudio/pagedown) paged PDF, prints every
row with no scroll box. Rows are kept whole across pages, and the header
repeats on each page. The figures below are the first two pages of that
table, printed by
[`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html)
on a letter page with 30 mm margins.

![The table's first page in the paged PDF, under its numbered
caption.](figures/paged-1.png)

The table’s first page in the paged PDF, under its numbered caption.

![The table's second page in the paged PDF: the header repeats, and no
row is split between the pages.](figures/paged-2.png)

The table’s second page in the paged PDF: the header repeats, and no row
is split between the pages.

All 120 rows print, on 11 pages. The pages were built by
`data-raw/vignette_paged.R` in chef’s source repository, at commit
f018c26 on 2026-12-03, with pagedown 0.25. That script stops before
writing a page if any row is missing from the PDF or any row splits
across pages.

## How do I give the web book an interactive table?

[`chf_lt()`](https://www.newgraphenvironment.com/chef/reference/chf_lt.md)
builds an interactive table with [lt](https://github.com/yihui/lt): a
filter on each column, chosen from its data (a range slider for numbers
and dates, a checklist for text with few values, an expression box for
other text), a CSV download of the rows the filters leave, and the first
three columns frozen while the rest scroll sideways. Given
`caption_text` in a bookdown knit, it writes a caption bookdown numbers.

``` r

chf_lt(sites, caption_text = "Stream inventory sample sites, to filter and export.")
```

For a caption with a tip on how to see every column, write it with
[`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)
in a chunk of its own and name the table’s chunk as its `label`.

## How does a report choose a table for each output?

[`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md)
reads from the knit whether a chunk is rendering the paged PDF, the web
book or a Shiny app, so a report needs no switch of its own. One chunk
puts the print table in the paged PDF and the interactive table
everywhere else, under one label, so `\@ref(tab:sites)` refers to
whichever table the output shows:

```` markdown
```{r sites}
if (chef::chf_output() == "paged") {
  chef::chf_kable(sites, caption_text = "Stream inventory sample sites.")
} else {
  chef::chf_lt(sites, caption_text = "Stream inventory sample sites.")
}
```
````

[`chf_font()`](https://www.newgraphenvironment.com/chef/reference/chf_font.md)
gives both tables the report’s type size for the output being rendered.
Set the sizes once in the setup chunk; unset, they are 9 for the paged
PDF and 11 for the web:

``` r

options(chef.font_paged = 9, chef.font_web = 11)
```

At the console, outside any knit, both read as the web:

``` r

chf_output()
#> [1] "web"
chf_font()
#> [1] 11
```

In a Shiny app, put
[`chf_lt_output()`](https://www.newgraphenvironment.com/chef/reference/chf_lt_output.md)
in the UI, which brings chef’s script for the frozen columns, and return
the table from
[`lt::render_lt()`](https://rdrr.io/pkg/lt/man/lt_output.html). The
download takes every row the filters leave, not only the page on screen:

``` r

library(shiny)

ui <- fluidPage(chef::chf_lt_output("sites"))
server <- function(input, output) {
  output$sites <- lt::render_lt(chef::chf_lt(sites))
}
shinyApp(ui, server)
```

## What does chef not do?

Each limit is described in full in
[`?chf_kable`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md).

- The paged PDF’s List of Tables lists no
  [`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
  table
  ([chef#12](https://github.com/NewGraphEnvironment/chef/issues/12)).
- A table too wide for the text block warns, naming the table, and lets
  its words break so it fits, so ids and names break mid-word.
- A row too tall for a page starts a new page and breaks across pages,
  with a warning naming the table and the row.
- At knit time the width and height are estimated, assuming Helvetica,
  chef’s own line height (1.3 times the type size) and caption (9 pt
  bold), and a letter page with 30 mm margins; a report on another page
  sets the text block with
  `options(chef.width_paged = , chef.height_paged = )`, in px. When the
  PDF prints, each table is laid out again in the browser, under the
  report’s own fonts, stylesheets and page, and what the estimate missed
  is marked then. That warning comes from
  [`pagedown::chrome_print()`](https://rdrr.io/pkg/pagedown/man/chrome_print.html),
  in the build’s output, not in the document.
- A row that fits a page only without the rows after it, because one of
  them narrows its column, gets the page to itself.
- Headings that open a page above a table whose first row does not fit
  below them stay there, and the table starts the next page.
- A chunk with `cache = TRUE` read back from the cache brings no
  stylesheet or script, so its rows can split again.

The sample sites are from [Stream Inventory Sample
Sites](https://catalogue.data.gov.bc.ca/dataset/stream-inventory-sample-sites)
on the BC Data Catalogue (`WHSE_FISH.FISS_STREAM_SAMPLE_SITES_SP`), and
contain information licensed under the Open Government Licence – British
Columbia.
