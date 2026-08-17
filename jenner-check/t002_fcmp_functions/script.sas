/* Adapted from SAS/Shared/createfunctions.sas + its callers in
   SAS/Programs/2.1-DataManagement_Households.sas (greeting()) and
   2.3-DataManagement_Profiling.sas (dobage()). The PROC FCMP function bodies
   are copied unmodified from the source. Substitution for this bundle: the
   repo compiles these into shared.funcs (a permanent library referenced via
   the autoexec's cmplib= option); here they're compiled into work.funcs and
   exercised directly with a small caller DATA step built from a few real
   rows' worth of title/forename/family_name/dob shapes seen in
   SAS/Data/Inputs/Households.csv, mirroring how 2.1 derives formal_greeting
   and 2.3 derives age via dobage(dob, departure_date). */

proc fcmp outlib = work.funcs.dates;
    function dobage(dob, now) label = "Returns the integer part of the year difference";
        return(floor(yrdif(dob,now)));
    endsub;
quit;

proc fcmp outlib = work.funcs.strings;
    function greeting(title $, forename $, family_name $) $ label = "Makes a formal greeting given a title, forename and surname. Corrects the case of the strings.";
            return(catx(" ","Dear", propcase(title), upcase(substr(forename,1,1)), propcase(family_name)));
    endsub;
quit;

options cmplib = work.funcs;

data greetings_demo;
    length title $5 forename $11 family_name $17 formal_greeting $40 dob customer_startdate 8;
    format dob customer_startdate date9.;
    input title $ forename $ family_name $ dob :date9. customer_startdate :date9.;
    formal_greeting = greeting(title, forename, family_name);
    age_at_enrolment = dobage(dob, customer_startdate);
    datalines;
Mr Nico Mountford 18JAN1957 23MAR2002
Miss Paris Swinburn 10APR1956 03JAN2000
Mrs Allison Frere 13SEP1961 01APR2005
Mrs Rachel Ghey 08OCT1945 25JUL1990
Sir Ian Courtier 15FEB1981 28MAY2020
;
run;

title "Formal greetings and enrolment age (SAS_Business_Case_Study shared functions)";
proc print data = greetings_demo label;
    var title forename family_name formal_greeting age_at_enrolment;
run;
title;
