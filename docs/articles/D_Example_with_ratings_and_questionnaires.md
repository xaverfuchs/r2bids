# BIDS conversion example with ratings and questionnaires

``` r

library(r2bids)
library(dplyr)
```

Many experiments collect data besides the main task: ratings that
participants give during the experiment, and questionnaires. This
vignette shows where these data belong in BIDS and how to write them,
together with the participant information and the description of the
data set. At the end we have a complete small data set.

We will go through these steps:

1.  Load the example data and decide where each part belongs
2.  Write the participant information
3.  Write the ratings as task data
4.  Write the questionnaire as phenotype data
5.  Describe the data set
6.  Read the data back into R

## Step 1: Load the example data and decide where each part belongs

The package contains data of three participants from the experiment B082
(see
[`?B082Data`](https://xaverfuchs.github.io/r2bids/reference/B082Data.md)).
Besides the skin temperature recordings (see vignette C), there are
three data sets:

``` r

data(B082Data)
head(Ratings)
#> # A tibble: 6 × 5
#>   participant timepoint scale        hand  rating
#>   <chr>       <fct>     <fct>        <fct> <chr> 
#> 1 B082_VP03   baseline  pain         LH    5     
#> 2 B082_VP03   baseline  pain         RH    0     
#> 3 B082_VP03   baseline  disownership LH    3     
#> 4 B082_VP03   baseline  disownership RH    0     
#> 5 B082_VP03   uncrossed pain         LH    5     
#> 6 B082_VP03   uncrossed pain         RH    0
HADS
#> # A tibble: 3 × 15
#>   participant hads01_a_tense hads02_d_enjoy hads03_a_dread hads04_d_laugh
#>   <chr>                <dbl>          <dbl>          <dbl>          <dbl>
#> 1 B082_VP03                1              1              3              1
#> 2 B082_VP04                0              0              0              0
#> 3 B082_VP05               NA             NA             NA             NA
#> # ℹ 10 more variables: hads05_a_worry <dbl>, hads06_d_cheerful <dbl>,
#> #   hads07_a_relaxed <dbl>, hads08_d_slowed <dbl>, hads09_a_butterflies <dbl>,
#> #   hads10_d_appearance <dbl>, hads11_a_restless <dbl>,
#> #   hads12_d_lookforward <dbl>, hads13_a_panic <dbl>, hads14_d_leisure <dbl>
Demo
#> # A tibble: 3 × 3
#>   participant sex      age
#>   <chr>       <chr>  <dbl>
#> 1 B082_VP03   female    56
#> 2 B082_VP04   female    60
#> 3 B082_VP05   female    73
```

BIDS distinguishes data by how often they were measured:

| Data | Measured | Where it goes in BIDS |
|----|----|----|
| `Demo`: age and sex | once per participant | `participants.tsv` |
| `HADS`: the Hospital Anxiety and Depression Scale | once per participant | `phenotype/` folder |
| `Ratings`: pain and (dis)ownership | several times during the experiment | task data (`_beh.tsv`) |

- **Questionnaires** that describe a participant (here: anxiety and
  depression) are stored in the `phenotype/` folder, with one file per
  questionnaire and one row per participant.
- **Ratings** that are repeated during the experiment (here: before the
  experiment and after each block) belong to the experiment itself. They
  are stored like other task data, with one row per rating.

## Step 2: Write the participant information

Every BIDS data set lists its participants in `participants.tsv`. We
check the demographic data as in the other vignettes:

``` r

participant_data <- check_participant_data(Demo, participant_col = "participant",
                                           sex_col = "sex", age_col = "age")
#> 
#> Step 1: checking participant data
#> renamed variable: participant -> participant_id
#> Warning: BIDS labels may only contain letters and numbers. Other characters
#> were removed from the participant labels: B082_VP03 -> B082VP03, B082_VP04 ->
#> B082VP04, B082_VP05 -> B082VP05
#> renamed ids to sub-B082VP03, sub-B082VP04, sub-B082VP05 ...
#> 
#> Step 2: checking correct coding of sex variable
#> Warning in check_participant_data(Demo, participant_col = "participant", :
#> Invalid values found in sex column. Please recode to 'm', 'f', or 'o'.
#> 
#> Step 3: checking if all variable names are snake_case
#> 
#> Step 4: checking that each participant has only one set of values
```

The function reports two problems. The participant identifiers (for
example “B082_VP03”) contain an underscore, which it removes. And sex is
coded as “female”, while BIDS expects “m”, “f” or “o”. We recode it:

``` r

participant_data <- participant_data %>%
  mutate(sex = recode(sex, "female" = "f", "male" = "m", "other" = "o"))
participant_data
#>   participant_id sex age
#> 1   sub-B082VP03   f  56
#> 2   sub-B082VP04   f  60
#> 3   sub-B082VP05   f  73
```

Then we write the file and its description:

``` r

bids_dir <- file.path(tempdir(), "example_bids_ratings")

write_participants_tsv(participant_data, bids_dir = bids_dir)
#> Main BIDS directory successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings
#> Participants data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/participants.tsv

meta_data_participants <- create_meta_data()
meta_data_participants <- add_meta_data(meta_data_participants, "participant_id",
                                        Description = "Unique participant identifier")
meta_data_participants <- add_meta_data(meta_data_participants, "sex",
                                        Description = "Sex of the participant",
                                        Levels = list("f" = "female", "m" = "male", "o" = "other"))
meta_data_participants <- add_meta_data(meta_data_participants, "age",
                                        Description = "Age of the participant in years",
                                        Units = "years")

write_meta_data(meta_data_participants, bids_dir = bids_dir, data_type = "participants")
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/participants.json
```

[`write_meta_data()`](https://xaverfuchs.github.io/r2bids/reference/write_meta_data.md)
adds standard annotations to `participant_id`, `age` and `sex`
(Neurobagel annotations). They make the data set searchable by
participant characteristics, for example in the Austrian NeuroCloud. Our
descriptions are kept:

``` r

cat(readLines(file.path(bids_dir, "participants.json")), sep = "\n")
#> {
#>   "participant_id": {
#>     "Description": "Unique participant identifier",
#>     "Annotations": {
#>       "IsAbout": {
#>         "TermURL": "nb:ParticipantID",
#>         "Label": "Participant ID"
#>       },
#>       "VariableType": "Identifier"
#>     }
#>   },
#>   "sex": {
#>     "Description": "Sex of the participant",
#>     "Levels": {
#>       "f": "female",
#>       "m": "male",
#>       "o": "other"
#>     },
#>     "Annotations": {
#>       "IsAbout": {
#>         "TermURL": "nb:Sex",
#>         "Label": "Sex"
#>       },
#>       "VariableType": "Categorical",
#>       "Levels": {
#>         "f": {
#>           "TermURL": "snomed:248152002",
#>           "Label": "Female"
#>         },
#>         "m": {
#>           "TermURL": "snomed:248153007",
#>           "Label": "Male"
#>         },
#>         "o": {
#>           "TermURL": "snomed:32570681000036106",
#>           "Label": "Other"
#>         }
#>       },
#>       "MissingValues": ["n/a"]
#>     }
#>   },
#>   "age": {
#>     "Description": "Age of the participant in years",
#>     "Units": "years",
#>     "Annotations": {
#>       "IsAbout": {
#>         "TermURL": "nb:Age",
#>         "Label": "Age"
#>       },
#>       "VariableType": "Continuous",
#>       "Format": {
#>         "TermURL": "nb:FromFloat",
#>         "Label": "float"
#>       },
#>       "MissingValues": ["n/a"]
#>     }
#>   }
#> }
```

## Step 3: Write the ratings as task data

Before the experiment and after each block, participants rated the
ongoing pain in each hand and how much each hand felt like a foreign
body, both on a scale from 0 to 10. The ratings are in long format, with
one row per rating: the time point, the scale, the hand and the rating.
This is a valid format for BIDS task data, so we keep it.

Two adjustments are needed: the ratings are stored as text, so we
convert them to numbers, and we add the session (the participants had
one session).

``` r

rating_data <- Ratings %>%
  mutate(rating = as.numeric(rating),
         session = 1)

rating_data <- check_task_data(rating_data, participant_col = "participant", session_col = "session")
#> 
#> Step 1: checking variable labels in task data
#> checking variable timepoint
#> checking variable scale
#> checking variable hand
#> renamed variable label: LH -> lh
#> renamed variable label: RH -> rh
#> 
#> Step 2: checking participant and session identifiers
#> renamed variable: participant -> participant_id
#> Warning: BIDS labels may only contain letters and numbers. Other characters
#> were removed from the participant labels: B082_VP03 -> B082VP03, B082_VP04 ->
#> B082VP04, B082_VP05 -> B082VP05
#> renamed ids to sub-B082VP03, sub-B082VP04, sub-B082VP05 ...
#> renamed sessions to ses-01 ...
#> 
#> Step 3: checking if all variable names are snake_case
```

Note that
[`check_task_data()`](https://xaverfuchs.github.io/r2bids/reference/check_task_data.md)
changed the labels of the hands from “LH” and “RH” to “lh” and “rh”.

We write one file per participant and session. The ratings get their own
task label, “ratings”, so that they do not mix with other task data of
the same session:

``` r

write_task_tsv(rating_data, bids_dir = bids_dir,
               filename_prefixes = c("sub-", "ses-", "task-"),
               filename_variables = c("participant_id", "session", "ratings" = "task"))
#> Variable task does not exist in the data and will be imputed as ratings
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/sub-B082VP03/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/sub-B082VP03/ses-01/beh/sub-B082VP03_ses-01_task-ratings_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/sub-B082VP04/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/sub-B082VP04/ses-01/beh/sub-B082VP04_ses-01_task-ratings_beh.tsv
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/sub-B082VP05/ses-01/beh
#> Task data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/sub-B082VP05/ses-01/beh/sub-B082VP05_ses-01_task-ratings_beh.tsv
```

The description of the ratings contains the name of the task, a
description, the instructions (the questions the participants answered)
and the meaning of each column:

``` r

meta_data_ratings <- create_meta_data()
meta_data_ratings <- add_meta_data(meta_data_ratings, "TaskName", "ratings")
meta_data_ratings <- add_meta_data(meta_data_ratings, "TaskDescription",
  paste("Ratings of ongoing hand pain and hand (dis)ownership, given before the experiment (baseline)",
        "and after each block of the tactile task."))
meta_data_ratings <- add_meta_data(meta_data_ratings, "Instructions",
  paste("Pain: 'How severe is the pain in your hand?' (0 = no pain, 10 = worst imaginable pain).",
        "Disownership: 'Do you experience your hand as strange or as not belonging to your body?'",
        "(0 = completely part of my body, 10 = completely like a foreign body)."))

meta_data_ratings <- add_meta_data(meta_data_ratings, "timepoint",
  Description = "When the rating was given",
  Levels = list("baseline" = "before the experiment, before any tactile stimulation",
                "uncrossed" = "after the block with uncrossed hands",
                "crossed" = "after the block with crossed hands",
                "bothleft" = "after the block with both hands on the left side",
                "bothright" = "after the block with both hands on the right side"))
meta_data_ratings <- add_meta_data(meta_data_ratings, "scale",
  Description = "What was rated",
  Levels = list("pain" = "ongoing pain in the hand",
                "disownership" = "feeling that the hand is strange or not part of the body"))
meta_data_ratings <- add_meta_data(meta_data_ratings, "hand",
  Description = "The rated hand",
  Levels = list("lh" = "left hand", "rh" = "right hand"))
meta_data_ratings <- add_meta_data(meta_data_ratings, "rating",
  Description = paste("Rating on an 11-point numerical rating scale from 0 to 10. Pain: 0 = no pain,",
                      "10 = worst imaginable pain. Disownership: 0 = completely part of my body,",
                      "10 = completely like a foreign body."))

check_meta_data(meta_data_ratings, rating_data, ignore_variables = c("participant_id", "session"))
#> 🔍 Validating meta_data against data...
#> 
#> ✔ timepoint ...ok
#> ✔ scale ...ok
#> ✔ hand ...ok
#> ✔ rating ...ok

write_meta_data(meta_data_ratings, bids_dir = bids_dir, task_name = "ratings", data_type = "beh")
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/task-ratings_beh.json
```

## Step 4: Write the questionnaire as phenotype data

The HADS has 14 items, seven for anxiety and seven for depression, each
scored from 0 to 3. In the data, the items are named by number, subscale
(“a” = anxiety, “d” = depression) and a keyword. One participant did not
fill in the questionnaire.

[`write_phenotype_tsv()`](https://xaverfuchs.github.io/r2bids/reference/write_phenotype_tsv.md)
needs a column `participant_id`, so we rename the participant column.
The identifiers are adjusted like in Step 2 (with the same warning), so
that they match `participants.tsv`:

``` r

hads_data <- HADS %>%
  rename(participant_id = participant)
```

The description of a questionnaire has two parts: a description of the
questionnaire as a whole (`MeasurementToolMetadata`) and one entry per
item. The questionnaire can be identified with a standard term
(`TermURL`); here we use the SNOMED CT concept for an assessment with
the HADS. For the items, we give a short paraphrase of their content
instead of the original wording, which is protected by copyright.

Writing 14 similar item descriptions one by one would be long, so we put
the paraphrases in a small table and add them in a loop:

``` r

hads_items <- data.frame(
  item = names(hads_data)[-1],
  content = c("Feeling tense or wound up",
              "Still enjoying the things one used to enjoy",
              "Frightened feeling that something awful is about to happen",
              "Being able to laugh and see the funny side of things",
              "Worrying thoughts",
              "Feeling cheerful",
              "Being able to sit at ease and feel relaxed",
              "Feeling slowed down",
              "Frightened feeling in the stomach",
              "Having lost interest in one's appearance",
              "Feeling restless",
              "Looking forward to things with enjoyment",
              "Sudden feelings of panic",
              "Being able to enjoy a book, radio or TV programme")
)
hads_items$subscale <- ifelse(grepl("_a_", hads_items$item), "anxiety", "depression")
hads_items
#>                    item
#> 1        hads01_a_tense
#> 2        hads02_d_enjoy
#> 3        hads03_a_dread
#> 4        hads04_d_laugh
#> 5        hads05_a_worry
#> 6     hads06_d_cheerful
#> 7      hads07_a_relaxed
#> 8       hads08_d_slowed
#> 9  hads09_a_butterflies
#> 10  hads10_d_appearance
#> 11    hads11_a_restless
#> 12 hads12_d_lookforward
#> 13       hads13_a_panic
#> 14     hads14_d_leisure
#>                                                       content   subscale
#> 1                                   Feeling tense or wound up    anxiety
#> 2                 Still enjoying the things one used to enjoy depression
#> 3  Frightened feeling that something awful is about to happen    anxiety
#> 4        Being able to laugh and see the funny side of things depression
#> 5                                           Worrying thoughts    anxiety
#> 6                                            Feeling cheerful depression
#> 7                  Being able to sit at ease and feel relaxed    anxiety
#> 8                                         Feeling slowed down depression
#> 9                           Frightened feeling in the stomach    anxiety
#> 10                   Having lost interest in one's appearance depression
#> 11                                           Feeling restless    anxiety
#> 12                   Looking forward to things with enjoyment depression
#> 13                                   Sudden feelings of panic    anxiety
#> 14          Being able to enjoy a book, radio or TV programme depression

meta_data_hads <- create_meta_data()
meta_data_hads <- add_meta_data(meta_data_hads, "MeasurementToolMetadata",
  Description = paste("Hospital Anxiety and Depression Scale (HADS; Zigmond & Snaith, 1983), German version.",
                      "14 items, seven for anxiety and seven for depression, each scored from 0 to 3."),
  TermURL = "snomed:445991008")
meta_data_hads <- add_meta_data(meta_data_hads, "participant_id",
                                Description = "Unique participant identifier")

for (i in seq_len(nrow(hads_items))) {
  meta_data_hads <- add_meta_data(meta_data_hads, hads_items$item[i],
    LongName = hads_items$content[i],
    Description = paste0("HADS item ", i, " (", hads_items$subscale[i], " subscale), scored so that ",
                         "higher values mean more ", hads_items$subscale[i], "."),
    Levels = list("0" = "0 points (least)", "1" = "1 point", "2" = "2 points", "3" = "3 points (most)"))
}

write_phenotype_tsv(hads_data, bids_dir = bids_dir,
                    measurement_tool = "hospital_anxiety_depression_scale",
                    meta_data = meta_data_hads)
#> Warning: BIDS labels may only contain letters and numbers. Other characters
#> were removed from the participant labels: B082_VP03 -> B082VP03, B082_VP04 ->
#> B082VP04, B082_VP05 -> B082VP05
#> Folder successfully created: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/phenotype
#> Questionnaire data saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/phenotype/hospital_anxiety_depression_scale.tsv
#> Metadata JSON saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/phenotype/hospital_anxiety_depression_scale.json
```

The participant without questionnaire data keeps a row with `n/a`, so
that the file lists every participant of the data set:

``` r

cat(readLines(file.path(bids_dir, "phenotype", "hospital_anxiety_depression_scale.tsv")), sep = "\n")
#> participant_id   hads01_a_tense  hads02_d_enjoy  hads03_a_dread  hads04_d_laugh  hads05_a_worry  hads06_d_cheerful   hads07_a_relaxed    hads08_d_slowed hads09_a_butterflies    hads10_d_appearance hads11_a_restless   hads12_d_lookforward    hads13_a_panic  hads14_d_leisure
#> sub-B082VP03 1   1   3   1   2   0   2   2   1   0   1   1   0   2
#> sub-B082VP04 0   0   0   0   0   0   0   1   0   0   0   0   0   0
#> sub-B082VP05 n/a n/a n/a n/a n/a n/a n/a n/a n/a n/a n/a n/a n/a n/a
```

We store only the items, not the sum scores: sum scores can always be
computed from the items (see Step 6), but not the other way round.

## Step 5: Describe the data set

Every BIDS data set has a file `dataset_description.json` with the name
of the data set, the BIDS version and, recommended, the authors:

``` r

write_dataset_description(bids_dir, name = "B082 example: ratings and questionnaires",
                          authors = "Xaver Fuchs",
                          License = "CC-BY-4.0")
#> Dataset description saved: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/dataset_description.json
```

Repositories may require more fields. The Austrian NeuroCloud, for
example, also requires `HEDVersion`, `Funding` and `EthicsApprovals`;
they can be added in the same way (for example `Funding = "..."`). A
`README.md` describing the data set is also recommended; it is written
by hand.

The data set now contains these files:

``` r

list.files(bids_dir, recursive = TRUE)
#> [1] "dataset_description.json"                                        
#> [2] "participants.json"                                               
#> [3] "participants.tsv"                                                
#> [4] "phenotype/hospital_anxiety_depression_scale.json"                
#> [5] "phenotype/hospital_anxiety_depression_scale.tsv"                 
#> [6] "sub-B082VP03/ses-01/beh/sub-B082VP03_ses-01_task-ratings_beh.tsv"
#> [7] "sub-B082VP04/ses-01/beh/sub-B082VP04_ses-01_task-ratings_beh.tsv"
#> [8] "sub-B082VP05/ses-01/beh/sub-B082VP05_ses-01_task-ratings_beh.tsv"
#> [9] "task-ratings_beh.json"
```

Before uploading a data set, check it with the [BIDS
validator](https://bids-standard.github.io/bids-validator/).

## Step 6: Read the data back into R

The ratings are read with
[`read_bids()`](https://xaverfuchs.github.io/r2bids/reference/read_bids.md)
like other task data. The `keywords` argument selects the files of the
ratings task:

``` r

imported_ratings <- read_bids(bids_dir, keywords = "task-ratings")
#> Task data loaded from all task files.
#> Participants data loaded from: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/participants.tsv
head(imported_ratings$task_data)
#>   participant_id session timepoint        scale hand rating
#> 1   sub-B082VP03  ses-01  baseline         pain   lh      5
#> 2   sub-B082VP03  ses-01  baseline         pain   rh      0
#> 3   sub-B082VP03  ses-01  baseline disownership   lh      3
#> 4   sub-B082VP03  ses-01  baseline disownership   rh      0
#> 5   sub-B082VP03  ses-01 uncrossed         pain   lh      5
#> 6   sub-B082VP03  ses-01 uncrossed         pain   rh      0
```

Questionnaires are read with `data_type = "phenotype"`. The result is a
list with one data frame per questionnaire:

``` r

imported_questionnaires <- read_bids(bids_dir, data_type = "phenotype")
#> Questionnaire data loaded: hospital_anxiety_depression_scale
#> Participants data loaded from: /var/folders/rj/bktt7_6d4hd_wvjsf55tnmns25fbb8/T//RtmpgwSA9b/example_bids_ratings/participants.tsv
names(imported_questionnaires$phenotype)
#> [1] "hospital_anxiety_depression_scale"
```

The sum scores of the two subscales can then be computed from the items:

``` r

imported_questionnaires$phenotype$hospital_anxiety_depression_scale %>%
  mutate(hads_anxiety = rowSums(across(contains("_a_"))),
         hads_depression = rowSums(across(contains("_d_")))) %>%
  select(participant_id, hads_anxiety, hads_depression)
#>   participant_id hads_anxiety hads_depression
#> 1   sub-B082VP03           10               7
#> 2   sub-B082VP04            0               1
#> 3   sub-B082VP05           NA              NA
```
