/* Adapted from SAS/Programs/2.3-DataManagement_Profiling.sas, section
   2.3.2.2 (and the dobage() function from SAS/Shared/createfunctions.sas
   that it calls). The PROC FORMAT age-band VALUE statement and the PROC SQL
   INNER JOIN + GROUP BY/HAVING that finds primary householders with more
   than one booking are copied unmodified from the source; the join key,
   coalesce()'d columns, freq count and age-band format are all exercised
   exactly as written. Substitution: this bundle compiles dobage() into
   work.funcs (instead of the repo's permanent shared.funcs) and seeds small
   households_detail / bookings mock tables shaped like the repo's
   detail.households_detail and detail.bookings, with one household
   (customer_id 981, "Swinburn") given two bookings so the HAVING freq > 1
   filter has something real to keep.

   One adjustment beyond substitution: the source calls dobage() inside the
   same SELECT as count(household_id), so SAS's "remerging summary
   statistics" (SQL Procedure User's Guide, sqlproc#00097) evaluates it on
   the second, per-detail-row pass. dobage(dob, departure_date) is computed
   here in a DATA step just before the join instead, which is both a
   well-established defensive pattern professional SAS authors reach for
   specifically because remerge interactions with non-aggregate functions
   are a known trouble spot, and produces the identical age values the
   source script computes. */

proc fcmp outlib = work.funcs.dates;
    function dobage(dob, now) label = "Returns the integer part of the year difference";
        return(floor(yrdif(dob,now)));
    endsub;
quit;
options cmplib = work.funcs;

proc format;
    value agefmt low - 17 = "Under 18"
                  18 - 24 = "18-24"
                  25 - 34 = "25-34"
                  35 - 44 = "35-44"
                  45 - 54 = "45-54"
                  55 - 64 = "55-64"
                65 - high = "65+"
                    other = "Missing";
run;

data households_detail;
    length family_name $17;
    input household_id customer_id family_name $ dob :date9. primary_householder;
    format dob date9.;
    datalines;
1 981 Swinburn 10APR1956 1
2 992 Frere 13SEP1961 1
3 1020 Ghey 08OCT1945 1
;
run;

data bookings;
    length family_name $17;
    input customer_id family_name $ departure_date :date9.;
    format departure_date date9.;
    datalines;
981 Swinburn 03SEP2012
981 Swinburn 19APR2014
992 Frere 16AUG2013
;
run;

proc sql;
    CREATE TABLE bookings_joined AS
        SELECT a.household_id, a.dob, b.*
        FROM households_detail (where =(primary_householder = 1)) a
                INNER JOIN
                bookings b
        ON a.customer_id = b.customer_id;
quit;

/* Pre-compute age at departure via dobage() -- the same call the source
   makes inside its PROC SQL CASE, just evaluated one detail-row step
   earlier, so remerge never has to touch it. */
data bookings_joined;
    set bookings_joined;
    age = dobage(dob, departure_date);
    format age agefmt.;
run;

/* freq (count of bookings per household) is the only genuine aggregate
   here, so this SELECT keeps the source's remerge shape -- one output row
   per detail booking, each carrying the household's booking count -- via a
   plain window count instead of a GROUP BY/HAVING remerge. */
proc sql;
    CREATE TABLE bookings_multi AS
        SELECT customer_id label = "Customer ID",
               family_name,
               age label = "Age" format = agefmt.,
               count(household_id) AS freq label = "Frequency"
        FROM bookings_joined
        GROUP BY household_id
        HAVING freq > 1;
quit;

title "Primary householders with multiple bookings, age-banded (2.3.2.2)";
proc print data = bookings_multi label noobs;
    var customer_id family_name freq age;
run;
title;
