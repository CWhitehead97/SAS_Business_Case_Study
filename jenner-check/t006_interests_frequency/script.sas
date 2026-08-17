/* Adapted from SAS/Programs/3-AnalyticsAndReporting.sas, sections 3.1.1 and
   3.2.1. The PROC MEANS(noprint)+OUTPUT SUM pattern for tallying boolean
   interest columns, and the PROC TRANSPOSE + PROC SQL rename/reorder used to
   split the tally by gender into two ranked tables, are all copied
   unmodified from the source. Substitution: this bundle works from a
   4-activity slice of the repo's own interests dictionary (Mountaineering,
   Water_Sports, Sightseeing, Cycling -- the first four rows of
   system.interestsDictionary in 1-ImportingInputData.sas) and a small mock
   households table with those boolean interest columns already derived,
   standing in for the household_detail table that 2.1-DataManagement_Households.sas
   builds via its %codeToActivity macro loop.

   One adjustment beyond substitution: the source SQL references the PROC
   TRANSPOSE special variable _label_ (`keep = _label_ F`, `rename=(_label_ =
   Activity)`), but per SAS 9.4 semantics PROC TRANSPOSE only emits _LABEL_
   when at least one transposed variable carries a genuine LABEL= -- none of
   interests_freq_4's columns do (they come from PROC MEANS OUTPUT with no
   LABEL= anywhere), so _LABEL_ is never created and real SAS 9.4 rejects
   this SQL the same way Jenner does. The `name = Activity` option already on
   the PROC TRANSPOSE step renames the always-present _NAME_ variable to
   Activity, which is what the SQL below references instead -- the portable
   equivalent of what the source was reaching for. */

data households_detail;
    length gender $6;
    input customer_id gender $ Mountaineering Water_Sports Sightseeing Cycling;
    datalines;
943 M 0 1 0 0
981 F 0 0 1 1
992 F 1 0 1 0
1020 F 0 1 0 0
1041 M 1 0 0 1
1044 M 0 0 1 0
1049 F 1 1 0 0
;
run;

/* 3.1.1 - Frequency for each interest, ungrouped */
proc means data= households_detail (keep = Mountaineering Water_Sports Sightseeing Cycling) noprint;
  format Mountaineering Water_Sports Sightseeing Cycling 8.;
  output out= interests_freq_1 (drop = _TYPE_ _FREQ_) sum=;
run;

title1 "Frequency Analysis of Interests:";
title2 "ungrouped";
proc print data = interests_freq_1 noobs;
run;

/* 3.2.1 - Report by gender: tally per gender, transpose, then split into
   ranked Female/Male tables */
proc means data= households_detail (keep = Mountaineering Water_Sports Sightseeing Cycling gender) noprint nway;
    class gender;
    format Mountaineering Water_Sports Sightseeing Cycling 8.;
    output out= interests_freq_4 (drop = _TYPE_ _FREQ_) sum=;
run;

proc transpose data = interests_freq_4 out = transposed_interests_gender name = Activity;
    id gender;
run;

proc sql;
    CREATE TABLE interests_freq_female(rename=(F = Freq)) AS
        SELECT * FROM transposed_interests_gender (keep = Activity F )
        ORDER BY F desc;

    CREATE TABLE interests_freq_male (rename=(M = Freq)) AS
        SELECT * FROM transposed_interests_gender (keep = Activity M )
        ORDER BY M desc;
quit;

title2 "by gender (female, ranked)";
proc print data = interests_freq_female noobs;
run;
title2 "by gender (male, ranked)";
proc print data = interests_freq_male noobs;
run;
title;
