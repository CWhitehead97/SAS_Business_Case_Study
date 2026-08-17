/* Adapted from SAS/Programs/2.1-DataManagement_Households.sas, sections
   2.1.2 (Unique households) and 2.1.3 (Primary Householder). The PROC SORT
   BY-group logic, the household_id counter driven by first.address_1, and
   the primary_householder flag driven by first.household_id are all copied
   unmodified from the source. Substitution: this bundle seeds a small
   households table (postcode/address_1/gender/dob/customer_id) inline via
   DATALINES, shaped after several real rows from
   SAS/Data/Inputs/Households.csv, including two customers sharing a
   postcode+address (a real household in the source data: 3 people share
   "CW9 6DS"/ "120 Chaucer Way" -style addresses in the repo's actual file),
   so the BY-group household detection and primary-householder tie-break
   both fire the way they do in the real pipeline. The custom bool. format
   from proc format lib=shared is defined inline against work instead. */

proc format;
    value bool 0 = "False"
               1 = "True"
           other = ".";
run;

data households_detail;
    length postcode $8 address_1 $51 gender $6 family_name $17;
    input customer_id postcode $ address_1 $ gender $ dob :date9. family_name $;
    format dob date9.;
    datalines;
943 CW9_6DS 120_Chaucer_Way M 18JAN1957 Mountford
944 CW9_6DS 120_Chaucer_Way F 22MAY1959 Mountford
981 B29_6SE 137_Rose_Cottages F 10APR1956 Swinburn
992 OL6_0ZN 39_Clarence_Clump F 13SEP1961 Frere
1020 TR15_2DH 98_Coltart_Rd F 08OCT1945 Ghey
1021 TR15_2DH 98_Coltart_Rd M 06JUN1943 Ghey
1041 LN5_0NG 32_Hendys_Cottages M 15FEB1981 Courtier
;
run;

/* 2.1.2 - Unique households: sort by postcode/address so co-habitants are adjacent */
proc sort data = households_detail out = households_primary
          sortseq = linguistic (numeric_collation = on);
    by postcode address_1;
run;

data households_detail;
    label household_id = "Household ID";
    set households_primary;
    by postcode address_1;

    if first.address_1 then household_id + 1;
run;

/* 2.1.3 - Primary Householder: within a household, sort so the first record
   (missing gender first, then earliest dob, then customer_id) becomes the
   primary householder */
proc sort data = households_detail out = households_primary;
    by household_id gender dob customer_id;
run;

data households_detail;
    label primary_householder = "Primary Householder";
    format primary_householder bool.;

    set households_primary;
    by household_id gender dob customer_id;

    primary_householder = first.household_id;
run;

title "Household grouping and primary-householder flag (SAS_Business_Case_Study 2.1.2 / 2.1.3)";
proc print data = households_detail label;
    var customer_id family_name postcode household_id gender dob primary_householder;
run;
title;
