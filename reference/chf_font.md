# The report's type size for the output being rendered

Returns the type size a report sets once for each output, read for the
output the knit is rendering
([`chf_output()`](https://www.newgraphenvironment.com/chef/reference/chf_output.md)).
It takes the place of a global `font_set` assigned per output and passed
to every table.

## Usage

``` r
chf_font()
```

## Value

A number: `getOption("chef.font_paged", 9)` when the knit is the paged
PDF, and `getOption("chef.font_web", 11)` otherwise.

## Details

Set the sizes once in the report's setup chunk:

    options(chef.font_paged = 9, chef.font_web = 11)

With an option unset, the size falls back to 9 for the paged PDF and 11
for the web, the sizes the reports pass now. A Shiny app takes the web
size.
[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md)
passes the size to kableExtra, which reads it as pixels.

The paged PDF's type scale, under the reports' 10 pt body and 11 and 12
pt headings: table text at 9 px (6.75 pt), its caption at 9 pt bold, and
its lines 1.3 times the type size. The table text stays small so a wide
table fits the page: the 11 columns of the bundled stream sample site
table fit a letter page with 30 mm margins up to about 11 px, and a
larger size lets words break mid-word to fit. The caption is set by
chef's stylesheet, below the headings, where kableExtra would print it
at 16 px, as large as a chapter heading (`research/table-pdf-sizing.md`,
"Type scale", in the source repository). A report with narrower tables
can set a larger size.

## See also

[`chf_kable()`](https://www.newgraphenvironment.com/chef/reference/chf_kable.md),
which uses it as its default `font`.

## Examples

``` r
# At the console, outside any knit, the web size:
chf_font()
#> [1] 11

# A report that wants larger type in the web book:
old <- options(chef.font_web = 12)
chf_font()
#> [1] 12
options(old)
```
