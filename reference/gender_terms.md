# List the terms that mark a paper as about gender

`gender_terms()` gives the terms `data_subset(gender_terms = TRUE)`
looks for, in three groups: `"subject"`, the words that name gender as a
subject (`gender*`, `woman`, `sexism`, `feminis*`); `"variable"`, the
words that describe a sample by sex (`female`, `male`); and
`"equality"`, words such as `equity` and `bias*` that say something
about gender only beside a term of the subject. `include` adds terms and
`remove` takes terms out. `data_subset(gender_terms = )` names which of
the three lists keep a paper.

## Usage

``` r
gender_terms(
  group = NULL,
  include = NULL,
  remove = NULL,
  data = NULL,
  fields = .ds_fields
)
```

## Arguments

- group:

  The groups wanted, among `"subject"`, `"variable"` and `"equality"`.
  Default `NULL`: all three.

- include:

  Terms to add: words or phrases, which join the `"subject"` group under
  the category `"added"`; or a data frame with a column `term` and, if
  wanted, `group` and `category`. Default `NULL`.

- remove:

  Terms of the list to take out, as the list writes them. Default
  `NULL`.

- data:

  A bibliography, to count the papers of each term. Default `NULL`: the
  list alone.

- fields:

  With `data`, the fields searched, as in
  [`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md).

## Value

A data frame with one row per term: `group`, `category` and `term`, the
subject first. Give it, edited or not, to the `gender_terms` of
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md).
With `data`, two more columns: `papers` (the papers that hold the term
in any field searched) and `in_title_or_keywords`; for the equality
group both count only the papers that also hold a term of the subject.

Raises `scientometrics_bad_input` when `group`, `include` or `remove` is
not as described, when `include` names a term the list has, and when
`remove` names one it does not have.

## Details

The list is compiled from published search queries and filters: the
query of Elsevier's 2023 mapping of research to the Sustainable
Development Goals for goal 5 (James, 2023), the query of the Aurora
Universities Network for the same goal (Vanderfeesten et al., 2020), and
the filters for sex-specific evidence of Montgomery and Sherif (2000),
Moerman et al. (2009) and Stewart et al. (2014). The terms of those
queries about reproductive health, violence and land rights are left
out: they mark a development target, not gender in research.
`leaky pipeline`, `stereotype threat`, the terms of gender identity and
sexuality and `intersectional*` are added to the sources. `female` and
`male` are in the variable group whatever follows them: "32 female
students" describes a sample.

No filter keeps its published sensitivity and precision on another topic
(Lorenzetti & Lin, 2017, found 14% to 93% and 18% to 51%), and this list
has not been measured on a labelled sample. Read the papers found, and
check the list on the corpus it is used on.

A term is written as
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
reads it: a word finds its singular and its plural (`woman` finds
`women`), `*` stands for any ending, a phrase overlooks the punctuation
between its words (`sex based` finds `sex-based`), and `{...}` is
matched as written.

## References

James, C. (2023). *Elsevier 2023 Sustainable Development Goals (SDGs)
mapping* \[Data set\]. Elsevier.
[doi:10.17632/y2zyy9vwzy](https://doi.org/10.17632/y2zyy9vwzy)

Lorenzetti, D. L., & Lin, Y. (2017). Locating sex- and gender-specific
data in health promotion research: Evaluating the sensitivity and
precision of published filters. *Journal of the Medical Library
Association, 105*(3), 216-225.
[doi:10.5195/jmla.2017.236](https://doi.org/10.5195/jmla.2017.236)

Montgomery, C. H., & Sherif, K. (2000). The information problem in
women's health: A piece of the solution. *Journal of Women's Health &
Gender-Based Medicine, 9*(5), 529-536.
[doi:10.1089/15246090050073611](https://doi.org/10.1089/15246090050073611)

Moerman, C. J., Deurenberg, R., & Haafkens, J. A. (2009). Locating
sex-specific evidence on clinical questions in MEDLINE: A search filter
for use on OvidSP. *BMC Medical Research Methodology, 9*, 25.
[doi:10.1186/1471-2288-9-25](https://doi.org/10.1186/1471-2288-9-25)

Stewart, F., Fraser, C., Robertson, C., Avenell, A., Archibald, D.,
Douglas, F., Hoddinott, P., van Teijlingen, E., & Boyers, D. (2014). Are
men difficult to find? Identifying male-specific studies in MEDLINE and
Embase. *Systematic Reviews, 3*, 78.
[doi:10.1186/2046-4053-3-78](https://doi.org/10.1186/2046-4053-3-78)

Vanderfeesten, M., Otten, R., & Spielberg, E. (2020). *Search queries
for "Mapping research output to the Sustainable Development Goals
(SDGs)"* (Version 5.0). Zenodo.
[doi:10.5281/zenodo.3817445](https://doi.org/10.5281/zenodo.3817445)

## See also

[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
to find the papers;
[`data_subset()`](https://pak.dynasite.org/scientometrics/reference/data_subset.md)
for the way a term is read.

## Examples

``` r
terms <- gender_terms()
terms
#>       group                      category               term
#> 1   subject                        gender            gender*
#> 2   subject                sex as a topic     sex difference
#> 3   subject                sex as a topic            sex gap
#> 4   subject                sex as a topic           sex bias
#> 5   subject                sex as a topic sex discrimination
#> 6   subject                sex as a topic       sex equality
#> 7   subject                sex as a topic         sex equity
#> 8   subject                sex as a topic    sex segregation
#> 9   subject                sex as a topic           sex role
#> 10  subject                sex as a topic          sex based
#> 11  subject                sex as a topic       sex specific
#> 12  subject                sex as a topic        sex related
#> 13  subject                sex as a topic             sexism
#> 14  subject                sex as a topic             sexist
#> 15  subject               women and girls              woman
#> 16  subject               women and girls               girl
#> 17  subject                        theory           feminis*
#> 18  subject                        theory           feminin*
#> 19  subject                        theory          masculin*
#> 20  subject                        theory         patriarch*
#> 21  subject               named phenomena     male dominated
#> 22  subject               named phenomena   female dominated
#> 23  subject               named phenomena      glass ceiling
#> 24  subject               named phenomena     leaky pipeline
#> 25  subject               named phenomena  stereotype threat
#> 26  subject               named phenomena  sexual harassment
#> 27  subject gender identity and sexuality              lgbt*
#> 28  subject gender identity and sexuality        transgender
#> 29  subject gender identity and sexuality         non binary
#> 30  subject gender identity and sexuality          nonbinary
#> 31  subject gender identity and sexuality              queer
#> 32  subject gender identity and sexuality sexual orientation
#> 33  subject             intersectionality    intersectional*
#> 34 variable                    sex labels             female
#> 35 variable                    sex labels               male
#> 36 variable                    sex labels                sex
#> 37 variable                        people                men
#> 38 variable                        people                boy
#> 39 variable                       parents             mother
#> 40 variable                       parents             father
#> 41 equality                      equality           equality
#> 42 equality                      equality         inequality
#> 43 equality                      equality             equity
#> 44 equality                      equality           inequity
#> 45 equality                          gaps          disparit*
#> 46 equality                          gaps    achievement gap
#> 47 equality                          gaps    underrepresent*
#> 48 equality                          gaps   under represent*
#> 49 equality                          bias       discriminat*
#> 50 equality                          bias              bias*
#> 51 equality                          bias         stereotyp*
#> 52 equality                     inclusion          diversity
#> 53 equality                     inclusion          inclusion
#> 54 equality                     inclusion          inclusive
#> 55 equality                     inclusion           fairness
#> 56 equality                     inclusion           empower*
subject <- gender_terms(group = "subject")
mine <- gender_terms(group = "subject", include = "gender pay gap", remove = "queer")
papers <- data.frame(
  title = c("Gender differences in help seeking", "Fairness of models"),
  abstract = c("Women asked more often; a matter of equity.", "Bias is measured.")
)
counted <- gender_terms(data = papers)
about_gender <- data_subset(papers, gender_terms = mine)
#> data_subset: 1 of 2 papers kept (50.0%): holding a term of gender: 1 of the subject; 1 name gender or sex in the title or keywords
```
