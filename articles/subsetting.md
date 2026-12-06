# Subsetting a corpus

A corpus is often studied in parts: the papers of the last years, the
papers on one topic, the papers that speak of gender. A part is a
subset: fewer papers, in the same form, that every analysis of the
package takes as it takes the whole corpus. The keywords of the papers
on teachers, the growth of the papers on unplugged activities and the
sources of the papers about gender are each an ordinary analysis run on
a subset.

The package has one verb that gives fewer papers,
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md).
It chooses papers in three ways: by their years, by the words they hold,
and by the terms of gender. The three can be given together, and then
all of them hold. The message of each call says how many papers are kept
and why.

\
`recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2018``, ``2025``)``)``             ``# by years`\
`unplugged`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``)``          ``# by words`\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` ``"subject"``)``   ``# by the terms of gender`\
`used`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``unplugged``, analysis ``=`` ``"descriptives"``)``      ``# a subset is analysed as any corpus`

| Argument | What it says | Default |
|----|----|----|
| `data` | The papers, one row per paper |  |
| `search` | Words or phrases: a paper is kept when it holds any of them | none |
| `include` | Words or phrases that a paper must hold, every one of them | none |
| `remove` | Words or phrases: a paper that holds any of them is left out | none |
| `span`, `drop` | The first and last year kept, and years left out | every year |
| `gender_terms` | Which lists of the terms of gender keep a paper: `"subject"`, `"variable"`, `"equality"`, or a table from [`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md) | none |
| `query` | A whole search written as in Scopus, in place of `search`, `include` and `remove` | none |
| `fields` | The fields searched: `"title"`, `"abstract"`, `"keywords"`, `"keywords_plus"`, `"source"`, `"authors"`, `"affiliation"`, `"country"` | the first four the data has |
| `whole` | Whether a term is matched as a whole word | `TRUE` |

Most analyses of the package take `span` and `drop` themselves, so a
subset is not needed to count the keywords of some years. A subset is
for a part of the corpus that is kept, looked at and analysed on its
own, several times over.

## Data

The data are `computational_thinking`, the bibliography that ships with
the package: the papers with “computational thinking” in their title or
abstract in the venues of computing education research, taken from
OpenAlex. The chapter [Reading and preparing bibliographic
data](https://pak.dynasite.org/scientometrics/articles/reading-data.md)
says how it was built.

\
[`library`](https://rdrr.io/r/base/library.html)`(`[`scientometrics`](https://pak.dynasite.org/scientometrics)`)`

\
`ct`` ``<-`` ``computational_thinking`

## By years

`span` is the first and the last year kept, both included. Years alone
are enough: no word needs to be given.

\
`recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2018``, ``2025``)``)`\
`#> data_subset: 498 of 760 papers kept (65.5%): of the years asked for`

498 of the 760 papers (65.5%) were published from 2018 to 2025. `drop`
leaves years out, and is the usual way to set aside a year that is not
complete.

\
`settled`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, drop ``=`` ``2026``)`\
`#> data_subset: 689 of 760 papers kept (90.7%): of the years asked for`

Without 2026 the corpus holds 689 papers (90.7%). An end of `span` left
as `NA` is open: the call below keeps 2018 and every later year, less
the one dropped, and so the same 498 papers as the first.

\
`since_2018`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2018``, ``NA``)``, drop ``=`` ``2026``)`\
`#> data_subset: 498 of 760 papers kept (65.5%): of the years asked for`

## By words

### Search, include and remove

A paper is kept when it holds any of the terms of `search` in its title,
abstract or keywords.

\
`unplugged`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``)`\
`#> data_subset: 49 of 760 papers kept (6.4%): in title, abstract, keywords: "unplugged" 49`\
`blocks`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"scratch"``, ``"block-based"``)``)`\
`#> data_subset: 106 of 760 papers kept (13.9%): in title, abstract, keywords: "scratch" 63, "block-based" 51`

The message counts the papers kept and, for each term, the papers that
hold it. `unplugged`, computing taught without computers, is in 49
papers (6.4%). Scratch or block-based programming is in 106 papers
(13.9%): 63 hold the first term and 51 the second, so some hold both.

`include` keeps the papers that hold every one of its terms. `remove`
leaves out the papers that hold any of its terms.

\
`development`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, include ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"teacher*"``, ``"professional development"``)``)`\
`#> data_subset: 127 of 760 papers kept (16.7%): in title, abstract, keywords: "teacher*" 127, "professional development" 127`\
`in_service`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"teacher*"``, remove ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"pre-service"``, ``"preservice"``)``)`\
`` #> data_subset: 256 of 760 papers kept (33.7%): in title, abstract, keywords: "teacher*" 256; 41 left out by `remove` ``

127 papers (16.7%) speak of teachers and of professional development. Of
the papers that speak of teachers, 41 speak of pre-service teachers and
are left out, which leaves 256 (33.7%).

### The fields searched

The search reads the title, the abstract and the keywords. `fields`
limits it to some of them, or extends it to the source, the authors, the
affiliations or the countries.

\
`unplugged_titles`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"unplugged"``, fields ``=`` ``"title"``)`\
`#> data_subset: 18 of 760 papers kept (2.4%): in title: "unplugged" 18`\
`finland`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"Finland"``, fields ``=`` ``"country"``)`\
`#> data_subset: 28 of 760 papers kept (3.7%): in country: "Finland" 28`

`unplugged` is in the title of 18 papers, against 49 in the title,
abstract or keywords. 28 papers have an author in Finland.

### How a term is written

Terms are written with the shortcuts of a Scopus search. Capitals and
accents are overlooked.

| Written | Finds |
|----|----|
| `"robot"` | the word, singular or plural: robot, robots |
| `"primary school"` | the phrase; punctuation is overlooked, so `"block based"` finds “block-based” |
| `"robot*"` | any ending: robot, robots, robotics, robotic |
| `"wom?n"` | one letter in that place: woman, women |
| `"{robot}"` | the word or phrase exactly as written |
| `"assess* W/3 skill*"` | the two within three words of each other, in any order |
| `"primary PRE/1 school"` | the first before the second, within one word |

The terms of the table, given together, are counted one by one in the
message.

\
`written`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"robot"``, ``"robot*"``, ``"{robot}"``, ``"wom?n"``,`\
`                                      ``"assess* W/3 skill*"``, ``"primary PRE/1 school"``)``)`\
`#> data_subset: 138 of 760 papers kept (18.2%): in title, abstract, keywords: "robot" 26, "robot*" 44, "{robot}" 16, "wom?n" 17, "assess* W/3 skill*" 22, "primary PRE/1 school" 64`

`robot` is in 26 papers as a word, singular or plural, and in 16 exactly
as written. With any ending it is in 44, which adds the papers on
robotics. 22 papers have a word that begins with “assess” within three
words of one that begins with “skill”.

A term is matched as whole words, so `"art"` does not find “article” or
“smart”. `whole = FALSE` finds it anywhere, which is rarely what is
wanted.

\
`art`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"art"``)`\
`#> data_subset: 32 of 760 papers kept (4.2%): in title, abstract, keywords: "art" 32`\
`art_anywhere`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"art"``, whole ``=`` ``FALSE``)`\
`#> data_subset: 427 of 760 papers kept (56.2%): in title, abstract, keywords: "art" 427`

The word is in 32 papers; the three letters are in 427.

### A query written as in Scopus

`query` takes the advanced search of Scopus as one string, so that the
search string of a study can be pasted and run on the data, or applied
to a broader export. It is given in place of `search`, `include` and
`remove`. The field codes say where a term is looked for:
`TITLE-ABS-KEY()`, `TITLE-ABS()`, `TITLE()`, `ABS()`, `KEY()`,
`AUTHKEY()`, `INDEXTERMS()`, `AUTH()`, `AUTHOR-NAME()`, `SRCTITLE()`,
`AFFIL()`, `AFFILCOUNTRY()`, `DOCTYPE()`, `LANGUAGE()`, `REF()`, `DOI()`
and `ALL()`. `OR` is read first, then `AND`, then `AND NOT`, and
brackets group. `PUBYEAR >`, `<`, `=`, `AFT` and `BEF` limit the years.

\
`blocks_query`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'TITLE-ABS-KEY(scratch OR "block-based")'``)`\
`#> data_subset: 106 of 760 papers kept (13.9%): by the query`\
`assessed`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'TITLE-ABS-KEY(assess* AND (primary OR elementary)) AND NOT TITLE(teacher*)'``)`\
`#> data_subset: 54 of 760 papers kept (7.1%): by the query`\
`unplugged_recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"TITLE-ABS-KEY(unplugged) AND PUBYEAR > 2019"``)`\
`#> data_subset: 32 of 760 papers kept (4.2%): by the query`

The first query keeps the same 106 papers as the two terms of `search`
above. 54 papers (7.1%) are about assessment in primary or elementary
school, without teachers in the title. 32 of the 49 papers on unplugged
activities were published after 2019.

The codes reach the fields beyond the text of a paper: the source and
the countries of the authors.

\
`toce_recent`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``'SRCTITLE("Transactions on Computing Education") AND PUBYEAR AFT 2020'``)`\
`#> data_subset: 29 of 760 papers kept (3.8%): by the query`\
`finland_teachers`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"AFFILCOUNTRY(Finland) AND TITLE-ABS-KEY(teacher*)"``)`\
`#> data_subset: 7 of 760 papers kept (0.9%): by the query`

ACM Transactions on Computing Education published 29 of the papers after
2020, and 7 papers with an author in Finland speak of teachers.

## By the terms of gender

`gender_terms` keeps the papers that speak of gender. It reads the text
of a paper, its title, abstract and keywords. It says nothing about the
gender of the authors, which is the subject of the chapter
[Gender](https://pak.dynasite.org/scientometrics/articles/gender.md).

### The three lists

The terms are in three lists, because a word of gender can mean three
things in a paper.

- `"subject"`: the words that name gender as a subject of the paper,
  such as `gender*`, `woman`, `girl` and `sexism`.
- `"variable"`: the words that describe a sample by sex, such as
  `female` and `male`. A paper that reports “40 male and 32 female
  students” is not about gender.
- `"equality"`: words such as `equity`, `bias*` and `diversity`, which
  are about gender only beside a term of the subject.

[`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
gives the lists. With `data` it counts the papers of each term: `papers`
is the papers that hold the term in any field searched, and
`in_title_or_keywords` the papers that hold it in the title or the
keywords. For the equality list both count only the papers that also
hold a term of the subject.

\
`counted`` ``<-`` `[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``data ``=`` ``ct``)`\
`counted`\
`#>       group                      category               term papers in_title_or_keywords`\
`#> 1   subject                        gender            gender*     56                   51`\
`#> 2   subject                sex as a topic     sex difference      0                    0`\
`#> 3   subject                sex as a topic            sex gap      0                    0`\
`#> 4   subject                sex as a topic           sex bias      0                    0`\
`#> 5   subject                sex as a topic sex discrimination      0                    0`\
`#> 6   subject                sex as a topic       sex equality      0                    0`\
`#> 7   subject                sex as a topic         sex equity      0                    0`\
`#> 8   subject                sex as a topic    sex segregation      0                    0`\
`#> 9   subject                sex as a topic           sex role      0                    0`\
`#> 10  subject                sex as a topic          sex based      0                    0`\
`#> 11  subject                sex as a topic       sex specific      0                    0`\
`#> 12  subject                sex as a topic        sex related      0                    0`\
`#> 13  subject                sex as a topic             sexism      0                    0`\
`#> 14  subject                sex as a topic             sexist      0                    0`\
`#> 15  subject               women and girls              woman     17                    9`\
`#> 16  subject               women and girls               girl     16                    7`\
`#> 17  subject                        theory           feminis*      0                    0`\
`#> 18  subject                        theory           feminin*      0                    0`\
`#> 19  subject                        theory          masculin*      0                    0`\
`#> 20  subject                        theory         patriarch*      0                    0`\
`#> 21  subject               named phenomena     male dominated      0                    0`\
`#> 22  subject               named phenomena   female dominated      0                    0`\
`#> 23  subject               named phenomena      glass ceiling      0                    0`\
`#> 24  subject               named phenomena     leaky pipeline      0                    0`\
`#> 25  subject               named phenomena  stereotype threat      0                    0`\
`#> 26  subject               named phenomena  sexual harassment      0                    0`\
`#> 27  subject gender identity and sexuality              lgbt*      0                    0`\
`#> 28  subject gender identity and sexuality        transgender      0                    0`\
`#> 29  subject gender identity and sexuality         non binary      0                    0`\
`#> 30  subject gender identity and sexuality          nonbinary      0                    0`\
`#> 31  subject gender identity and sexuality              queer      0                    0`\
`#> 32  subject gender identity and sexuality sexual orientation      0                    0`\
`#> 33  subject             intersectionality    intersectional*      1                    1`\
`#> 34 variable                    sex labels             female     29                    6`\
`#> 35 variable                    sex labels               male     13                    0`\
`#> 36 variable                    sex labels                sex      0                    0`\
`#> 37 variable                        people                men      3                    2`\
`#> 38 variable                        people                boy      8                    0`\
`#> 39 variable                       parents             mother      0                    0`\
`#> 40 variable                       parents             father      0                    0`\
`#> 41 equality                      equality           equality      1                    0`\
`#> 42 equality                      equality         inequality      1                    0`\
`#> 43 equality                      equality             equity      8                    8`\
`#> 44 equality                      equality           inequity      1                    0`\
`#> 45 equality                          gaps          disparit*      2                    1`\
`#> 46 equality                          gaps    achievement gap      0                    0`\
`#> 47 equality                          gaps    underrepresent*      8                    8`\
`#> 48 equality                          gaps   under represent*      1                    0`\
`#> 49 equality                          bias       discriminat*      1                    0`\
`#> 50 equality                          bias              bias*      4                    2`\
`#> 51 equality                          bias         stereotyp*      1                    1`\
`#> 52 equality                     inclusion          diversity      8                    7`\
`#> 53 equality                     inclusion          inclusion      1                    1`\
`#> 54 equality                     inclusion          inclusive      1                    0`\
`#> 55 equality                     inclusion           fairness      0                    0`\
`#> 56 equality                     inclusion           empower*      1                    0`

Few of the terms occur in these data. `gender*` is in 56 papers, 51 of
them in the title or the keywords; `woman` is in 17 and `girl` in 16. Of
the variable list, `female` is in 29 papers and `male` in 13, mostly in
the abstract only: 6 and 0 in the title or keywords. Most terms of the
subject list are in no paper of this corpus.

The lists are compiled from published search queries and filters: the
queries with which Elsevier and the Aurora Universities Network map
research to the goal of gender equality among the Sustainable
Development Goals, and the filters that find sex-specific evidence in
medical databases, as the help of
[`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
describes. They have not been measured on a labelled sample of papers,
and a filter does not keep its published sensitivity and precision on
another topic. The papers found are to be read, and the list checked on
the corpus it is used on.

### The papers about gender

`gender_terms = "subject"` keeps the papers that hold a term of the
subject list. `TRUE` says the same.

\
`about_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` ``"subject"``)`\
`#> data_subset: 72 of 760 papers kept (9.5%): holding a term of gender: 72 of the subject; 64 name gender or sex in the title or keywords`

72 of the 760 papers (9.5%) hold a term of the subject, and 64 of them
name gender or sex in the title or the keywords, where a paper says what
it is about.

Naming two lists keeps the papers that hold a term of either.

\
`gender_or_sex`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"subject"``, ``"variable"``)``)`\
`#> data_subset: 86 of 760 papers kept (11.3%): holding a term of gender: 72 of the subject, 41 of the variable; 68 name gender or sex in the title or keywords`

86 papers (11.3%) are kept: the 72 of the subject, and 14 more that only
describe a sample by sex. 41 papers hold a term of the variable in all,
so most of them also hold a term of the subject.

### The columns added

A subset by the terms of gender has four more columns. `gender_level` is
the first of the lists the paper holds a term of, `gender_terms` its
terms of the subject and the variable, `gender_fields` the fields they
are in, and `gender_equality` its words of equality.

They sit beside the other columns of the subset, so every later verb can
read them, and a spreadsheet of the subset shows for each paper why it
was kept.

### An edited list

The lists are a starting point.
[`gender_terms()`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)
edits them: `group` takes some of the lists, `include` adds terms to the
subject list, and `remove` takes terms out. The table it returns is
given to
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
in place of the names of the lists.

\
`mine`` ``<-`` `[`gender_terms`](https://pak.dynasite.org/scientometrics/reference/gender_terms.md)`(``group ``=`` ``"subject"``, include ``=`` ``"female student*"``)`\
`about_gender_wider`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, gender_terms ``=`` ``mine``)`\
`#> data_subset: 76 of 760 papers kept (10.0%): holding a term of gender: 76 of the subject; 66 name gender or sex in the title or keywords`

With “female student” and “female students” counted as the subject, 76
papers are kept in place of 72. Whether those four papers are about
gender is settled by reading them, not by the list.

## Conditions together

The conditions given together all hold, in this order: the papers of the
years, among them those with the words, among them those with the terms
of gender. The three calls below add one condition at a time.

\
`years`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2025``)``)`\
`#> data_subset: 382 of 760 papers kept (50.3%): of the years asked for`\
`teachers`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2025``)``, search ``=`` ``"teacher*"``)`\
`#> data_subset: 156 of 760 papers kept (20.5%): of the years asked for; in title, abstract, keywords: "teacher*" 156`\
`teachers_gender`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, span ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``2020``, ``2025``)``, search ``=`` ``"teacher*"``,`\
`                               gender_terms ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"subject"``, ``"variable"``)``)`\
`#> data_subset: 13 of 760 papers kept (1.7%): of the years asked for; in title, abstract, keywords: "teacher*" 156; holding a term of gender: 9 of the subject, 7 of the variable; 9 name gender or sex in the title or keywords`

382 papers are of 2020 to 2025. 156 of them speak of teachers. 13 of
those hold a term of gender: 9 of the subject and 7 of the variable, so
some hold both. The last message is read as that sequence: the count
beside `teacher*` is the 156 papers of the years that hold the word,
before the terms of gender are asked for, and the 13 at its head is what
is left at the end.

## Analysing a subset

A subset is a bibliography like the one it came from, and is given to
any analysis. The keywords of the 72 papers about gender, for example:

\
`gender_keywords`` ``<-`` `[`keywords`](https://pak.dynasite.org/scientometrics/reference/keywords.md)`(``about_gender``, analysis ``=`` ``"descriptives"``, n ``=`` ``10``,`\
`                            remove ``=`` ``"computational thinking"``)`\
`#> describe: remove: 1 of 1 values found in keywords; 69 entries left out`\
`gender_keywords`

**Keywords: 10 of 346**

| rank | name | papers | percent_papers | first_year | last_year | active_years | authors | citations | citations_per_paper | uncited_percent | h_index | percent_total | cumulative_percent |
|---:|:---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | gender differences | 26 | 36.11 | 2012 | 2026 | 12 | 104 | 701 | 26.96 | 7.69 | 14 | 4.80 | 4.80 |
| 2 | computer science education | 12 | 16.67 | 2012 | 2023 | 8 | 42 | 382 | 31.83 | 16.67 | 6 | 2.21 | 7.01 |
| 2 | programming education | 12 | 16.67 | 2010 | 2024 | 7 | 35 | 199 | 16.58 | 16.67 | 7 | 2.21 | 9.23 |
| 4 | elementary school students | 10 | 13.89 | 2018 | 2025 | 6 | 33 | 246 | 24.60 | 0 | 7 | 1.85 | 11.07 |
| 5 | abstraction | 8 | 11.11 | 2013 | 2026 | 6 | 28 | 314 | 39.25 | 0 | 6 | 1.48 | 12.55 |
| 5 | junior high school students | 8 | 11.11 | 2012 | 2026 | 6 | 22 | 304 | 38 | 0 | 7 | 1.48 | 14.02 |
| 7 | teacher professional development | 7 | 9.72 | 2017 | 2026 | 4 | 38 | 76 | 10.86 | 28.57 | 4 | 1.29 | 15.31 |
| 8 | gender gap in computing | 6 | 8.33 | 2012 | 2020 | 4 | 18 | 93 | 15.50 | 16.67 | 4 | 1.11 | 16.42 |
| 8 | high school students | 6 | 8.33 | 2019 | 2023 | 4 | 28 | 58 | 9.67 | 0 | 3 | 1.11 | 17.53 |
| 8 | self-efficacy | 6 | 8.33 | 2019 | 2025 | 5 | 26 | 57 | 9.50 | 0 | 3 | 1.11 | 18.63 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_keywords``)`

![](subsetting_files/figure-html/analyse-keywords-figure-1.png)

`remove` leaves out `computational thinking`, the term the whole corpus
was found by, and the message says it was found. The shares are of the
subset, not of the corpus. `gender differences` is the keyword of 26 of
the 72 papers (36.1%), and `gender gap in computing` of 6. The other
leading keywords are those of the field: programming education and
computer science education, 12 papers each, and the pupils studied, in
elementary, junior high and high school.

The papers of each year say when the subset was written.

\
`gender_years`` ``<-`` `[`field`](https://pak.dynasite.org/scientometrics/reference/field.md)`(``about_gender``, analysis ``=`` ``"production"``)`\
`gender_years`

**Annual production: 72 papers, 2010 to 2026**

| year | name      | papers | percent | rank | citations_per_paper |
|-----:|:----------|-------:|--------:|-----:|--------------------:|
| 2010 | documents |      1 |    1.39 |    1 |                  23 |
| 2012 | documents |      2 |    2.78 |    1 |               44.50 |
| 2013 | documents |      3 |    4.17 |    1 |                  32 |
| 2014 | documents |      3 |    4.17 |    1 |                  38 |
| 2015 | documents |      1 |    1.39 |    1 |                 229 |
| 2016 | documents |      3 |    4.17 |    1 |               11.67 |
| 2017 | documents |      6 |    8.33 |    1 |                  29 |
| 2018 | documents |      5 |    6.94 |    1 |               40.20 |
| 2019 | documents |      5 |    6.94 |    1 |               10.20 |
| 2020 | documents |      4 |    5.56 |    1 |               28.50 |
| 2021 | documents |      8 |   11.11 |    1 |               28.12 |
| 2022 | documents |      7 |    9.72 |    1 |               10.43 |
| 2023 | documents |     10 |   13.89 |    1 |                   6 |
| 2024 | documents |      5 |    6.94 |    1 |                  13 |
| 2025 | documents |      3 |    4.17 |    1 |                   3 |
| 2026 | documents |      6 |    8.33 |    1 |                1.33 |

\
[`plot`](https://rdrr.io/r/graphics/plot.default.html)`(``gender_years``)`

![](subsetting_files/figure-html/analyse-production-figure-1.png)

The first of the 72 papers is of 2010. No year has more than 10 papers,
the count of 2023, and most years have between 3 and 8. 2011 has no
paper and is not in the table, so the line of the figure breaks there;
2026 is the year the data were taken and is not complete. With so few
papers a year, one paper moves a share by several points, and a trend
test has little to work with. A subset is smaller than its corpus, and
every analysis of it is read with that in mind.

## What a subset keeps, and what the message says

A subset keeps the rows of the papers chosen, in their order, with every
column of the data. The terms of gender add their four columns.

\
[`dim`](https://rdrr.io/r/base/dim.html)`(``ct``)`\
`#> [1] 760  36`\
[`dim`](https://rdrr.io/r/base/dim.html)`(``unplugged``)`\
`#> [1] 49 36`\
[`dim`](https://rdrr.io/r/base/dim.html)`(``about_gender``)`\
`#> [1] 72 40`

The message is the record of the subset: the papers kept of the papers
given, the share, and the count of each condition. It is worth copying
into the methods of a study. A call with no condition, one that keeps no
paper, and a query with a field code that is not read stop with an error
of class `scientometrics_bad_input`.

\
`none`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``)`\
`#> ``Error``:`\
`#> ``!```  say which papers: `span` or `drop` (years), `search`, `include` or `query` (words), or `gender_terms` ``\
`quantum`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, search ``=`` ``"quantum computing"``)`\
`#> ``Error``:`\
`#> ``!`` no paper holds the terms`\
`unread`` ``<-`` `[`data_subset`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)`(``ct``, query ``=`` ``"TITLE-ABSTRACT(robot)"``)`\
`#> ``Error``:`\
`#> ``!`` the query has a field code that is not read: TITLE-ABSTRACT(); the codes are TITLE-ABS-KEY, TITLE-ABS, TITLE, ABS, KEY, AUTHKEY, INDEXTERMS, AUTH, AUTHOR-NAME, SRCTITLE, AFFIL, AFFILCOUNTRY, DOCTYPE, LANGUAGE, REF, DOI, ALL`

## Limits

The search reads what the data holds. A paper without an abstract is
found only by its title and keywords, and the keywords of these data are
those OpenAlex assigns, not those of the authors. A word in an abstract
does not make a paper about that word: `teacher*` keeps the papers that
mention teachers once as well as those that study them.
`fields = "title"` is the stricter search.

The terms of gender are a compiled list that has not been validated on a
labelled sample. It finds papers that use the words, misses papers that
speak of gender in other words, and reads the text of a paper, not the
gender of its authors.

A subset is described by the search that made it. Two studies agree on a
subset only when they give the same terms, the same fields and the same
years, which is what the message records.
