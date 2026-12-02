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

The examples use 120 stream crossing assessments that ship with chef,
from the Provincial Stream Crossing Information System (PSCIS). They
make a long, wide table with long text, which is where tables break in
print.

``` r

f <- system.file("testdata", "pscis_assessments.csv", package = "chef")
crossings <- utils::read.csv(f, na.strings = "", check.names = FALSE)
names(crossings) <- gsub("_", " ", tolower(names(crossings)))
dim(crossings)
#> [1] 120  13
```

The table has 120 rows and 13 columns.
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
builds it with
[kableExtra](https://cran.r-project.org/package=kableExtra) and takes
its caption from `caption_text`. On a web page, like this one, the table
sits in a scroll box. In a
[bookdown](https://bookdown.org/yihui/bookdown/) web book the caption is
numbered, and `\@ref(tab:` with the chunk’s label refers to it.

``` r

chf_kable(crossings, caption_text = "PSCIS stream crossing assessments.")
```

| stream crossing id | stream name | road name | assessment date | crossing type desc | diameter or span | length or width | outlet drop | culvert slope | final score | barrier result description | habitat value desc | assessment comment |
|---:|:---|:---|:---|:---|---:|---:|---:|---:|---:|:---|:---|:---|
| 197380 | Daves Creek | Adams FSR | 2019-07-09 | Closed Bottom Structure | 1.00 | 13.5 | 1.20 | 5.5 | 36 | Barrier | Medium habitat value | 21 % gradient to outlet, culvert angled. Not recommended for fix |
| 197381 | South Stratton Creek | Adams FSR | 2019-07-09 | Closed Bottom Structure | 0.60 | 18.8 | 0.44 | 1.0 | 31 | Barrier | Low habitat value | low probability of fish useage. |
| 197382 | North Stratton Creek | Adams FSR | 2019-07-09 | Open Bottom Structure | 2.10 | 18.8 | NA | NA | NA | Passable - No barrier | NA | Recent install. Known fish upstream |
| 197383 | Gollen Creek | Adams FSR | 2019-07-09 | Open Bottom Structure | 16.20 | 6.0 | NA | NA | NA | Passable - No barrier | NA | Lower bridge crossing on Gollen Creek |
| 197384 | Faulkner Creek | Sunset Mammoth FSR | 2019-07-10 | Open Bottom Structure | 9.20 | 4.1 | NA | NA | NA | Passable - No barrier | NA | recent flood event. New bridge install. |
| 197385 | Dennery Creek | Sunset Mammoth FSR | 2019-07-10 | Open Bottom Structure | 8.40 | 4.5 | NA | NA | NA | Passable - No barrier | NA | New bridge. Recent logging in area. |
| 197386 | Dudgeon Creek | Tum Dudgeon FSR | 2019-07-10 | Open Bottom Structure | 16.40 | 4.7 | NA | NA | NA | Passable - No barrier | NA | Bridge in good condition. Bull trout stream |
| 197387 | Unnamed | FinnTum Tum | 2019-07-10 | Closed Bottom Structure | 2.00 | 10.5 | 0.56 | 3.0 | 36 | Barrier | Medium habitat value | estimated 1 km upstream habitat. Thickly shrouded stream channel |
| 197388 | Unnamed | FinnTum Tum | 2019-07-10 | Closed Bottom Structure | 1.00 | 7.5 | 0.00 | 1.0 | 18 | Potential barrier | Medium habitat value | potential rearing habitat upstream |
| 197389 | Unnamed | FinnTum Tum | 2019-07-10 | Open Bottom Structure | 14.10 | 4.8 | NA | NA | NA | Passable - No barrier | NA | Railings rotting, bridge deck in good condition |
| 197390 | Unnamed | FinnTum Tum | 2019-07-10 | Closed Bottom Structure | 1.10 | 11.8 | 0.00 | 2.0 | 18 | Potential barrier | Medium habitat value | stream channel thick with willow. Potential passage |
| 197392 | Burton Creek | Adams FSR | 2019-07-10 | Open Bottom Structure | 15.40 | 5.1 | NA | NA | NA | Passable - No barrier | NA | High quality habitat. Lower crossing |
| 197393 | Unnamed | Finn Tum Tum | 2019-07-10 | Closed Bottom Structure | 1.50 | 11.5 | 0.00 | 6.0 | 26 | Barrier | High habitat value | High quality habitat. Recommend for replacement |
| 197394 | Cayene tributary | Bates FSR | 2019-07-11 | Open Bottom Structure | 12.10 | 5.0 | NA | NA | NA | Passable - No barrier | NA | Good condition bridge and fish habitat |
| 197395 | Momich River | Cayenne FSR | 2019-07-11 | Open Bottom Structure | 16.50 | 4.1 | NA | NA | NA | Passable - No barrier | NA | Coho fry identified below bridge. |
| 197396 | Tsikwustum Creek | Adams East FSR | 2019-07-11 | Open Bottom Structure | 16.50 | 5.0 | NA | NA | NA | Passable - No barrier | NA | Concrete Deck. |
| 197397 | Bear Creek | Bear Creek FSR | 2019-07-11 | Open Bottom Structure | 9.70 | 4.2 | NA | NA | NA | Passable - No barrier | NA | Collapsed old bridge requiring removal on deactivated spur road. |
| 197398 | Unnamed Creek | Harbour FSR | 2019-07-11 | Closed Bottom Structure | 1.30 | 13.5 | 1.08 | 3.0 | 36 | Barrier | Medium habitat value | recent flood signs. 32% slope to outlet. Low fish probability. |
| 197399 | Gannett Creek | Adams East FSR | 2019-07-11 | Open Bottom Structure | 16.40 | 5.2 | NA | NA | NA | Passable - No barrier | NA | Recent newer bridge and concrete deck |
| 197400 | Dudgeon Creek | Tum Harbour FSR | 2019-07-11 | Open Bottom Structure | 13.20 | 4.5 | NA | NA | NA | Passable - No barrier | NA | NA |
| 197401 | Unnamed | Tum Harbour FSR | 2019-07-11 | Open Bottom Structure | 1.60 | 14.5 | NA | NA | NA | Passable - No barrier | NA | Past flood event and newly installed structure. |
| 197402 | Troy Creek | Sunset Mammoth FSR | 2019-07-10 | Open Bottom Structure | 7.30 | 4.0 | NA | NA | NA | Passable - No barrier | NA | Creek appears to be mapped incorrectly. End of assessment |
| 197403 | Roberts Creek | Adams Vavenby FSR | 2019-07-12 | Open Bottom Structure | 12.30 | 5.4 | NA | NA | NA | Passable - No barrier | NA | Tributary to Burton Creek |
| 197404 | Trib to Gollen Creek | Gollen FSR | 2019-07-12 | Open Bottom Structure | 12.10 | 4.9 | NA | NA | NA | Passable - No barrier | NA | Tributary to Gollen Creek. Concrete deck |
| 197405 | Gollen Creek | Gollen FSR | 2019-07-12 | Closed Bottom Structure | 0.90 | 10.0 | 0.39 | 4.0 | 36 | Barrier | Medium habitat value | Upper crossing Gollen. Good candidate for replacement |
| 197406 | Harper Creek | Harper FSR | 2019-08-20 | Open Bottom Structure | 14.00 | 4.7 | NA | NA | NA | Passable - No barrier | NA | upper bridge crossing. Concrete deck. Railing rough shape |
| 197407 | Trib to Harper Creek | Harper FSR | 2019-08-20 | Open Bottom Structure | 13.00 | 4.8 | NA | NA | NA | Passable - No barrier | NA | Tailings Creek old Yellowhead Mine. Concrete deck |
| 197408 | Trib to Harper Creek | Barriere Lake-Dunn FSR | 2019-08-20 | Open Bottom Structure | 10.40 | 4.6 | NA | NA | NA | Passable - No barrier | NA | older bridge with wood deck |
| 197409 | Trib to Harper Creek | Barriere Lake-Dunn FSR | 2019-08-20 | Open Bottom Structure | 10.50 | 4.5 | NA | NA | NA | Passable - No barrier | NA | large trib to Harper Creek. Wood deck |
| 197410 | Harper Creek | Barriere Lake-Dunn FSR | 2019-08-20 | Open Bottom Structure | 14.50 | 4.4 | NA | NA | NA | Passable - No barrier | NA | older bridge with wood deck may need replacing soon. |
| 197411 | Trib to Harper Creek | Harper FSR | 2019-08-20 | Open Bottom Structure | 10.20 | 5.0 | NA | NA | NA | Passable - No barrier | NA | water staff guage noted upstream side. Wood deck |
| 197414 | Fennell Creek | Kozy Lake | 2019-08-21 | Open Bottom Structure | 18.50 | 4.4 | NA | NA | NA | Passable - No barrier | NA | Concrete deck high fish habitat value |
| 197415 | Trib to Barriere River | Kozy Lake | 2019-08-21 | Closed Bottom Structure | 1.80 | 13.4 | 1.17 | 1.0 | 31 | Barrier | Low habitat value | Drains Baird Lake and small wetland |
| 197416 | Barriere River | Doe FSR | 2019-08-21 | Open Bottom Structure | 15.70 | 3.8 | NA | NA | NA | Passable - No barrier | NA | Boulder section of Barriere River. |
| 197417 | Fennell Creek | Swale FSR | 2019-08-21 | Open Bottom Structure | 15.30 | 4.6 | NA | NA | NA | Passable - No barrier | NA | hole in road approach. Concrete deck |
| 197418 | Trib to Fennell Creek | Swale FSR | 2019-08-21 | Closed Bottom Structure | 1.00 | 9.9 | 0.25 | 2.0 | 23 | Barrier | Low habitat value | flowing stream marginal habitat potential. |
| 197419 | Trib to Fennell Creek | North Barriere FSR | 2019-08-21 | Closed Bottom Structure | 1.00 | 9.2 | 0.00 | 4.0 | 23 | Barrier | Medium habitat value | outlet from Summitt Lake. Suspected passable |
| 197420 | Trib to Fennell Creek | Summitt Lake FSR | 2019-08-21 | Closed Bottom Structure | 1.20 | 16.0 | 0.00 | 5.0 | 29 | Barrier | Medium habitat value | Newer culvert. Summitt Lake outlet stream. Active logging |
| 197421 | Trib to Fennell Creek | Summitt Lake FSR | 2019-08-21 | Closed Bottom Structure | 1.20 | 14.3 | 0.08 | 4.0 | 23 | Barrier | Medium habitat value | unmapped spur road access. |
| 197422 | Trib to Fennell Creek | Summitt Lake FSR | 2019-08-21 | Other e.g. Ford, Deactivated | NA | NA | NA | NA | NA | Unknown | NA | upper crossing below Summitt Lake. Inactive road. |
| 197423 | Trib to Bendelin Creek | Bendelin FSR | 2019-08-21 | Open Bottom Structure | 8.00 | 4.9 | NA | NA | NA | Passable - No barrier | NA | wood deck bridge. Good condition |
| 197424 | Bendelin Creek | Bendelin FSR | 2019-08-21 | Open Bottom Structure | 8.60 | 4.5 | NA | NA | NA | Passable - No barrier | NA | bridge in good condition |
| 197425 | Trib to Bendelin Creek | spur off Bendelin | 2019-08-21 | Closed Bottom Structure | 1.10 | 9.8 | 0.26 | 1.0 | 26 | Barrier | Medium habitat value | old inactive road. Potential rehab site. |
| 197426 | Bendelin Creek | Bendelin FSR | 2019-08-21 | Open Bottom Structure | 8.00 | 4.4 | NA | NA | NA | Passable - No barrier | NA | filter fabric over log stringer |
| 197427 | Trib to Haggard Creek | Spur off South Lake | 2019-08-22 | Other e.g. Ford, Deactivated | NA | NA | NA | NA | NA | Unknown | NA | ATV crossing old deactivated road |
| 197428 | Blomley Creek | Blomley Creek FSR | 2019-08-22 | Open Bottom Structure | 9.40 | 4.6 | NA | NA | NA | Passable - No barrier | NA | Concrete deck bridge. Sediment source |
| 197429 | Trib to Blomley Creek | Grouse Road | 2019-08-22 | Open Bottom Structure | 7.10 | 3.1 | NA | NA | NA | Passable - No barrier | NA | Sanders Pipe Arch culvert |
| 197430 | Blomley Creek | South Barriere Lake FSR | 2019-08-22 | Open Bottom Structure | 11.40 | 4.2 | NA | NA | NA | Passable - No barrier | NA | Concrete deck. High fish habitat |
| 197431 | Haggard Creek | South Barriere Lake FSR | 2019-08-22 | Open Bottom Structure | 12.70 | 4.5 | NA | NA | NA | Passable - No barrier | NA | Concrete deck. High fish habitat |
| 197432 | Trib to Haggard Creek | Upper South Barriere Lake | 2019-08-22 | Other e.g. Ford, Deactivated | NA | NA | NA | NA | NA | Unknown | NA | Dry channel road crosses |
| 197433 | East Barriere River | East Barriere Lake Br 12 | 2019-08-22 | Open Bottom Structure | 12.40 | 4.9 | NA | NA | NA | Passable - No barrier | NA | Brand new bridge install. New road |
| 197434 | East Barriere River | East Barriere Lake | 2019-08-22 | Open Bottom Structure | 16.40 | 4.8 | NA | NA | NA | Passable - No barrier | NA | Concrete deck. High fish habitat |
| 197435 | Trib to East Barriere | spur off East Barriere | 2019-08-22 | Open Bottom Structure | 6.50 | 4.4 | NA | NA | NA | Passable - No barrier | NA | log stringer bridge |
| 197436 | Trib to East Barriere | spur off East Barriere | 2019-08-22 | Closed Bottom Structure | 1.60 | 14.0 | 0.45 | 5.0 | 30 | Barrier | Low habitat value | little habitat upstream, unconfined channel downstream |
| 197437 | John Creek | East Barriere Lake | 2019-08-22 | Open Bottom Structure | 6.50 | 4.3 | NA | NA | NA | Passable - No barrier | NA | lower crossing near East Barriere Lake |
| 197438 | East Barriere River | spur off East Barriere | 2019-08-22 | Open Bottom Structure | 16.60 | 4.9 | NA | NA | NA | Passable - No barrier | NA | NA |
| 197439 | Deadfall Creek | East Barriere Lake | 2019-08-22 | Closed Bottom Structure | 1.00 | 12.1 | 0.67 | 6.0 | 33 | Barrier | Medium habitat value | Not mapped correctly. Potential for rehab. |
| 197440 | John Creek | Upper John Creek | 2019-08-22 | Open Bottom Structure | 3.10 | 7.2 | NA | NA | NA | Passable - No barrier | NA | Sanders Pipe Arch culvert |
| 197441 | Rushton Creek | Wentworth FSR | 2019-09-11 | Closed Bottom Structure | 1.70 | 21.7 | 0.69 | 2.0 | 34 | Barrier | Medium habitat value | Older culvert. Candidate for restoration |
| 197442 | Trib to Rushton Creek | spur off Wentworth | 2019-09-11 | Closed Bottom Structure | 0.50 | 10.6 | 0.20 | 8.0 | 28 | Barrier | Low habitat value | Marginal habitat potential. Channel goes subsurface |
| 197443 | Inskip Creek | spur off Wentworth | 2019-09-11 | Closed Bottom Structure | 1.10 | 8.0 | 0.00 | 2.0 | 18 | Potential barrier | Medium habitat value | Porcupine snow mobile trail. Deactivated road. |
| 197444 | Trib to Bob Lake | Meighan Lake FSR | 2019-09-11 | Closed Bottom Structure | 1.25 | 11.8 | 0.22 | 4.0 | 28 | Barrier | Medium habitat value | two recently installed plastic pipes |
| 197445 | Trib to Jamieson | Jamieson Beaverhut FSR | 2019-09-12 | Closed Bottom Structure | 1.80 | 17.9 | 0.58 | 2.0 | 34 | Barrier | Medium habitat value | culvert crushed in center in bent. Potential rehab. |
| 197446 | Trib to Jamieson | spur Jamieson Beaverhut | 2019-09-12 | Closed Bottom Structure | 0.60 | 12.2 | 0.00 | 5.0 | 26 | Barrier | Medium habitat value | Poison Hill area. Possible Weyrhauser road |
| 197448 | Trib to Jamieson | Rea Lake | 2019-09-12 | Closed Bottom Structure | 0.90 | 11.4 | 0.26 | 3.0 | 28 | Barrier | Medium habitat value | channel goes subsurface downstream under rootwad. |
| 197449 | Trib to Jamieson | Rea Lake | 2019-09-12 | Closed Bottom Structure | 1.00 | 11.5 | 0.28 | 2.0 | 26 | Barrier | Medium habitat value | pond upstream |
| 197451 | Jamieson Creek | spur off Rea Lake | 2019-09-12 | Other e.g. Ford, Deactivated | NA | NA | NA | NA | NA | Unknown | NA | Crossing recently removed |
| 197452 | Jamieson Creek | spur off Rea Lake | 2019-09-12 | Other e.g. Ford, Deactivated | NA | NA | NA | NA | NA | Unknown | NA | ford crossing |
| 197453 | Trib to Jamieson | Jamieson FSR | 2019-09-12 | Closed Bottom Structure | 1.00 | 19.1 | 0.41 | 3.0 | 39 | Barrier | Low habitat value | minimal habitat upstream. |
| 197454 | Trib to Jamieson | spur off Jamieson | 2019-09-12 | Closed Bottom Structure | 1.00 | 14.5 | 0.35 | 2.5 | 31 | Barrier | Low habitat value | low probability of fish useage. |
| 197455 | Trib to Jamieson | Jamieson FSR | 2019-09-12 | Closed Bottom Structure | 2.00 | 19.0 | 0.00 | 1.0 | 16 | Potential barrier | Medium habitat value | Previously rehab culvert for fish passage. |
| 197456 | Stuart Creek | Jamieson FSR | 2019-09-12 | Closed Bottom Structure | 0.90 | 13.0 | 0.00 | 2.0 | 21 | Barrier | Low habitat value | mapped incorrect. Fish useage seasonal. Dry channel |
| 197457 | Jamieson Creek | Jamieson Wenworth | 2019-09-12 | Open Bottom Structure | 15.30 | 5.2 | NA | NA | NA | Passable - No barrier | NA | older bridge. Deck covered in sediment |
| 197458 | Stuart Creek | Stuart Lake Road | 2019-09-12 | Closed Bottom Structure | 1.00 | 6.7 | 0.00 | 1.0 | 21 | Barrier | Low habitat value | Dry channel. Undefined upstream. Low probability of fish |
| 197459 | Jamieson Creek | Jamieson FSR | 2019-09-15 | Open Bottom Structure | 31.50 | 4.9 | NA | NA | NA | Passable - No barrier | NA | Lower crossing , adult Pink Salmon observed |
| 197460 | Jamieson Creek | Jamieson FSR | 2019-09-15 | Open Bottom Structure | 24.60 | 9.5 | NA | NA | NA | Passable - No barrier | NA | New bridge, adult pink salmon observed spawning |
| 197461 | Jamieson Creek | Jamieson FSR | 2019-09-15 | Open Bottom Structure | 9.00 | 4.6 | NA | NA | NA | Passable - No barrier | NA | adult pink salmon spotted below bridge |
| 197462 | Jamieson Creek | Jamieson FSR | 2019-09-15 | Open Bottom Structure | 10.00 | 5.2 | NA | NA | NA | Passable - No barrier | NA | older bridge, adult pink salmon observed. |
| 197463 | Jamieson Creek | Jamieson FSR | 2019-09-15 | Open Bottom Structure | 10.60 | 6.8 | NA | NA | NA | Passable - No barrier | NA | Older bridge |
| 197464 | Gollen Creek | Gollen Branch 3 | 2019-07-12 | Open Bottom Structure | 19.00 | 4.8 | NA | NA | NA | Passable - No barrier | NA | NA |
| 197465 | Trib to Rushton Creek | spur off Wentworth | 2019-09-11 | Closed Bottom Structure | 0.50 | 10.5 | 0.28 | 8.0 | 31 | Barrier | Medium habitat value | Marginal habitat potential. Channel goes subsurface |
| 197466 | Wentworth Creek | Wentworth FSR | 2019-09-11 | Open Bottom Structure | 15.20 | 5.5 | NA | NA | NA | Passable - No barrier | NA | Concrete deck, new bridge. |
| 197467 | Wentworth Creek | Brown RR12 | 2019-09-11 | Open Bottom Structure | 12.30 | 4.3 | NA | NA | NA | Passable - No barrier | NA | wood deck bridge. Good condition |
| 6432 | George Creek | Adams Vavenby FSR | 2019-07-12 | Open Bottom Structure | 11.60 | 4.2 | NA | NA | NA | Passable - No barrier | NA | Tributary to Burton Creek. Previously assessed 6432. |
| 7870 | Trib to Wentworth | Brown RR12 | 2019-09-11 | Closed Bottom Structure | 1.00 | 10.9 | 0.24 | 8.0 | 31 | Barrier | Medium habitat value | Potential candidate for rehab |
| 7924 | Trib to Bob Creek | Bob Lake | 2019-09-12 | Closed Bottom Structure | 1.50 | 10.3 | 0.00 | 1.0 | 21 | Barrier | High habitat value | Previously assessed 7924. Road damage and recent flood signs downstream. |
| 358 | Fisher Creek | Adams FSR | 2019-07-12 | Closed Bottom Structure | 2.10 | 22.5 | 0.42 | 1.0 | 34 | Barrier | High habitat value | Fish observed and indicated upstream. Potential replacement. |
| 7867 | Rushton Creek | spur off Wentworth | 2019-09-11 | Closed Bottom Structure | 1.80 | 9.6 | 0.21 | 3.0 | 31 | Barrier | High habitat value | High Candidate for rehab. Damaged culvert |
| 7871 | Wentworth Creek | Brown RR12 | 2019-09-11 | Closed Bottom Structure | 2.00 | 25.0 | 0.68 | 15.0 | 36 | Barrier | Medium habitat value | Potential candidate for rehab |
| 197480 | Hodda Creek | Hodda FSR | 2019-08-30 | Closed Bottom Structure | 1.50 | 12.0 | 0.00 | 0.7 | 11 | Passable - No barrier | Medium habitat value | Nice stream. Culvert passable. Some debris at inlet. |
| 197481 | Unnamed tributary to Parsnip River | Hodda FSR | 2019-08-30 | Open Bottom Structure | 12.00 | 4.0 | NA | NA | NA | Passable - No barrier | NA | Bridge |
| 197482 | Unnamed tributary to Parsnip River | CN Railway | 2019-09-04 | Closed Bottom Structure | 3.00 | 92.0 | 0.00 | 0.0 | 22 | Barrier | Medium habitat value | Good habitat. Surveyed downstream for 250 m to beaver dammed area on floodplain of Parsnip River. |
| 197483 | Unnamed tributary to Table River | NA | 2019-09-04 | Open Bottom Structure | 12.00 | 4.8 | NA | NA | NA | Passable - No barrier | NA | new structure. Upstream from BR2 |
| 197484 | Unnamed tributary to Table River | Chuchinka-Table FSR | 2019-09-04 | Open Bottom Structure | 9.00 | 4.8 | NA | NA | NA | Passable - No barrier | NA | new structure. Downstream from BR1 |
| 197486 | Tributary to Parsnip River | Hodda FSR | 2019-08-30 | Closed Bottom Structure | 0.50 | 12.0 | 0.00 | 2.0 | 21 | Barrier | Low habitat value | Small stream. A few gravels present. Abundant small woody debris and overhanging vegetation for cover. Frog in outlet pool. |
| 197487 | Tributary to Parsnip River | Hodda FSR | 2019-08-30 | Closed Bottom Structure | 0.50 | 12.0 | 0.40 | 2.0 | 31 | Barrier | Low habitat value | Small stream. Some gravels present. Very low flows. Vole (shrew?) in outlet pool. |
| 197488 | Tributary to Parsnip River | Hodda FSR | 2019-08-30 | Open Bottom Structure | 40.00 | 4.8 | NA | NA | NA | Passable - No barrier | NA | Bridge |
| 197489 | Tributary to Parsnip River | Hodda FSR | 2019-08-30 | Open Bottom Structure | 19.00 | 5.0 | NA | NA | NA | Passable - No barrier | NA | Bridge |
| 197490 | Tributary to Parsnip River | Hodda FSR | 2019-08-30 | Closed Bottom Structure | 0.80 | 13.0 | 0.60 | 6.0 | 36 | Barrier | Low habitat value | Steeper small stream. Some gravels present. |
| 197491 | Isadore Ck | Parsnip River Rd | 2019-08-30 | Other e.g. Ford, Deactivated | NA | NA | NA | NA | NA | Unknown | NA | Ford. Crossing removed. No issues. |
| 197494 | Tributary to Table River | R09333 UR5_1 0 | 2019-09-04 | Open Bottom Structure | 16.00 | 4.5 | NA | NA | NA | Passable - No barrier | NA | Newly installed bridge upstream of crossing 125243 |
| 197495 | Tributary to Table River | R09333 UR5_1 0 | 2019-09-04 | Open Bottom Structure | 15.00 | 4.5 | NA | NA | NA | Passable - No barrier | NA | NA |
| 197496 | Tributary to Parsnip River | CN Railway | 2019-09-04 | Closed Bottom Structure | 2.30 | 47.0 | 0.00 | 0.5 | 22 | Barrier | Medium habitat value | Fully backwatered due to beaver dam located downstream of the FSR. Wetland located upstream. |
| 197497 | Trib to Tacheeda Lk | CN Railway | 2019-09-05 | Closed Bottom Structure | 0.90 | 40.0 | 0.70 | 5.0 | 39 | Barrier | Low habitat value | Dry stream with no visible channel. |
| 197498 | Tacheeda Lk | CN Railway | 2019-09-05 | Open Bottom Structure | 35.00 | 4.3 | NA | NA | NA | Passable - No barrier | NA | NA |
| 197499 | Tributary to Table River | R09333 UN5_4 0 | 2019-09-05 | Open Bottom Structure | 12.00 | 4.5 | NA | NA | NA | Passable - No barrier | NA | NA |
| 197500 | Tributary to Parsnip River | R01821 49A 0 | 2019-09-08 | Closed Bottom Structure | 0.60 | 10.0 | 0.20 | 4.0 | 31 | Barrier | Low habitat value | Shallow stagnant water. Fine substrate. Length of culvert estimated. |
| 57696 | Unnamed tributary to Wichcika Creek | Chuchinka-Wichcika FSR | 2019-08-28 | Closed Bottom Structure | 0.65 | 20.0 | 0.60 | 7.0 | 39 | Barrier | Medium habitat value | Moderate priority for rehabilitation. Some occasional pools. Frequent steps 30 - 50 cm due to large woody debris jams. Mature spreuce forest. Cascade at top end of site not passable by any species or life stage. Good sized stream with som intermittent small paches of gravel suitable forspawning. Overall nice stream but unlikely overly important to adfluvial bull trout populations due to limited spawning habitat. Too steep for rainbow access due to rock drop below the crossing. |
| 125175 | Unnamed tributary to Missinka River | Chuchinka-Missinka FSR | 2019-08-29 | Closed Bottom Structure | 1.20 | 15.0 | 0.10 | 4.0 | 29 | Barrier | Medium habitat value | Moderate priority for rehabilitation. Surveyed upstream for 565 m. At approximately 300m upstream of culvert stream spilts into three tributaries. Western most tributary has the most flow. Abundant gravels. Very overwintering habitat available if fish passage was restored at the crossing due to lack of large woody debris and deep pools. |
| 125179 | Unnamed tributary to Missinka River | Chuchinka-Missinka FSR | 2019-08-29 | Closed Bottom Structure | 1.20 | 10.0 | 0.30 | 5.0 | 36 | Barrier | High habitat value | High priority candidate for restoration with habitat for rearing and overwintering upstream. Surveyed upstream for 520 m with no barriers to fish passage present. Bull trout and rainbow recorded upstream. Some deep pools for overwintering and rearing. Large woody debris and undercut banks throughout. Sections of gravel suitable for spawning. Good flow. Surveyed downstream for 360 m. No barriers observed and none likely downstream of surveyed section due to gradients. Abundant large woody debris and gravels suitable for spawning. |
| 125403 | tributary to Parsnip River | Hodda Lake FSR | 2019-08-30 | Closed Bottom Structure | 0.80 | 20.0 | 0.48 | 8.0 | 39 | Barrier | Low habitat value | Low priority for rehabilitation. Surveyed upstream for approximately 350 m. Beaver influenced wetland for first 50 m then small stream with deep polls and undercut banks, overhanging vegetation. Large wetland upstream of beaver dam located at approx. 200m from crossing. Fixing culvert provides access to plateau wetland areas and not a priority. |
| 57695 | tributary to Wichcika Creek | Chuchinka-Wichcika FSR | 2019-09-01 | Closed Bottom Structure | 1.50 | 20.0 | 0.95 | 8.0 | 39 | Barrier | Medium habitat value | Moderate priority for rehabilitation. Surveyed upstream for 920 m. Larger stream wth pockets of gravels, some shallow pools and some widely spaced large woody devris. No bariers observed besides debris jams of 50 - 100cm. These obstructions are non-permanent and likley navigateable at different flows and by large fish. Surveyed downstream for 520 m to beyond historic observation of bull trout. |
| 57690 | tributary to Wichcika Creek | Chuchinka FSR | 2019-09-01 | Closed Bottom Structure | 1.80 | 38.0 | 0.80 | 5.0 | 42 | Barrier | Medium habitat value | Moderate priority for rehabilitation. Surveyed upstream for 650 m. Large stream with many deep pools suitable for overwintering and rearing. Multiple rock chutes up to 1 m high in surveyed area with 1.4 m falls at top end of site. Rainbow trout (120 mm) observed approximately 60 m upstream of culvert. Some gravels present suitable for spawning . Falls only potentially passable for adfluvial bull trout and migration to this area seems unlikely given plateau topography and wetland character present upstream (based on google earth review). Downstream surveyed to Wichcika Creek. |
| 125247 | tributary to Parsnip River | Chuchinka-Table FSR and CN Railway | 2019-09-06 | Closed Bottom Structure | 0.90 | 12.0 | 0.00 | 2.0 | 21 | Barrier | Medium habitat value | High priority candidate for restoration. Surveyed to 700 m upstream. Good habitat to where beaver dammed area begins at 700m. Abundant undercut banks, overhanging vegetation, large woody debris and gravels. Gradients decreasing at top end of the site due to historic beaver dam. Railway culvert (modelled crossing 16603287) is located approximately 200 m upstream and is barrier (very long, unembedded and 3%). |
| 125253 | tributary to Parsnip River | Chuchinka-Table FSR | 2019-06-04 | Closed Bottom Structure | 0.80 | 16.0 | 0.00 | 2.0 | 24 | Barrier | High habitat value | High priority for restoration. Surveyed upstream for 800 m. Stable channel with large woody debris throughout. Railway crossing culvert (modelled ID 16603267) is located 60 m downstream of the crossing and is a barrier. Overhanging vegetation and undercut banks present for cover. Historic beaver impounded area at top of site. |
| 197485 | tributary to Table River | CN Railway | 2019-06-05 | Closed Bottom Structure | 3.00 | 28.0 | 0.20 | 5.0 | 34 | Barrier | High habitat value | Good habitat. Surveyed upstream for 440 m. Culvert is under railway and there are recently installed bridges downsteam and upstream. 20 cm long bull trout observed approximately 340 m upstream of the culvert at (10 U 547058 6064136). Redd (40 - 50 cm diameter) observed as well as young of year salmonids. Abundant gravels, large woody debris, undercut banks, overhanging vegetation and small woody debris. Stable stream with good flow. |
| 57681 | tributary to Parsnip River | Chuchinka-Colbourne FSR and CN Railway | 2019-06-04 | Closed Bottom Structure | 1.50 | 50.0 | 0.50 | 5.0 | 42 | Barrier | Medium habitat value | Drains Goose Lake. Surveyed upstream for 550 m. Culvert is continous under the CN railway (PSCIS crossing 57681) and Anzac FSR (PSCIS crossing 125353) and empties into margins of Parsnip River. No downstream site recorded. Numerous unidentified salmonids present upstream. Small woody debris and undercut banks abundant. Overhanging vegetation. Minnowtrapping conducted upsteam and downstream. Rainbow trout captured upstream and burbot and rainbow trout captured downstream. |
| 198692 | Tributary To Kerry Lake | Kerry Lake FSR | 2024-09-05 | Closed Bottom Structure | 1.20 | 19.0 | 0.34 | 4.0 | 39 | Barrier | Medium habitat value | Rainbow trout juveniles and adults (40-120mm in fork length) were captured with electrofishing within sites located 50m upstream and downstream of the Kerry Lake FSR. Fish were also observed in the outlet pool and upstream of the FSR crossing. There was beaver activity near the inlet and a large outlet drop. Upstream gravels provide suitable spawning habitat for resident fish, with good riparian vegetation supporting overall habitat quality. If there are no plans for further logging in the area, removing the crossing and deactivating the road could be considered as a fish passage remediation option. |
| 199278 | Teepee Creek | Highway 5 | 2024-10-09 | Closed Bottom Structure | 1.40 | 22.0 | 0.40 | 2.0 | 34 | Barrier | High habitat value | A moderate outlet drop was present and would be substantial at lower flows. Flow was steady at the time of assessment. The culvert was in good condition. A large, deep outlet pool indicated the culvert was likely undersized for the stream. Additionally, minimal road fill made this crossing a significant flood hazard, which could wash out Highway 5. Downstream, the stream had frequent pools 0.3-0.5m deep, providing good overwintering habitat for fish, and abundant gravels suitable for spawning. Roughly 150m downstream of the culvert, several cattle pens crossed the stream and appeared to be set up to provide cattle access for drinking. These areas were visibly trampled, with significant loss of riparian vegetation. Upstream, the stream was relatively confined, with only rare pockets of unembedded gravels. Deep pools were present, formed by boulder and large woody debris scour. Numerous small steps, ranging from 30-60cm, were present due to the steep, boulder-dominated nature of the stream. A salmon point was noted near the pipeline location in FISS. Bull trout have previously been captured both upstream and downstream of the highway crossing by Triton Environmental Consultants Ltd. Electrofishing would be beneficial for further assessment. The site was a highway crossing, making replacement difficult. Upstream of the Mount Tinsley Pit Road crossing, a hiking trail follows Teepee Creek and provides access to Mount Terry Fox Provincial Park. MoTi chris_culvert_id: 1467202 |
| 204365 | Craig Creek | E&N Railway | 2025-04-01 | Closed Bottom Structure | 2.45 | 60.0 | 0.38 | 1.1 | 37 | Barrier | High habitat value | The crossing consists of a concrete arch culvert with concrete bottom and aprons. The culvert had a outlet drop of 38cm at the time of the survey. The culvert is also very long, has a large stream width ration and lacks embeddedness. Due to these factors the culvert scored as a barrier and in all aspects appears to be a complete barrier to fish passage. This being said coho are known to pass through this culvert and spawn upstream of it. Coho juveniles were observed below the culvert but none we seen above during the survey. There is a large amount of fill on top of this crossing making removal or replacement difficult and very costly. Baffles could be installed in this culvert to alleviate some of the fish passage issues. |

PSCIS stream crossing assessments. {.table .chf-kable .table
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

All 120 rows print, on 14 pages. The pages were built by
`data-raw/vignette_paged.R` in chef’s source repository, at commit
58f87a8 on 2026-11-21, with pagedown 0.24. That script stops before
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

chf_lt(crossings, caption_text = "PSCIS stream crossing assessments, to filter and export.")
```

For a caption with a tip on how to see every column, write it with
[`chf_caption()`](https://www.newgraphenvironment.com/chef/reference/chf_caption.md)
in a chunk of its own and name the table’s chunk as its `label`.

## How does a report choose a table for each output?

[`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md)
reads from the knit whether a chunk is rendering the paged PDF, the web
book or a Shiny app, so a report needs no switch of its own. One chunk
puts the print table in the paged PDF and the interactive table
everywhere else, under one label, so `\@ref(tab:crossings)` refers to
whichever table the output shows:

```` markdown
```{r crossings}
if (chef::chf_output() == "paged") {
  chef::chf_kable(crossings, caption_text = "PSCIS stream crossing assessments.")
} else {
  chef::chf_lt(crossings, caption_text = "PSCIS stream crossing assessments.")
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

ui <- fluidPage(chef::chf_lt_output("crossings"))
server <- function(input, output) {
  output$crossings <- lt::render_lt(chef::chf_lt(crossings))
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

The crossings are from PSCIS on the BC Data Catalogue
(`WHSE_FISH.PSCIS_ASSESSMENT_SVW`).
