/* Adapted from SAS/Programs/2.2-DataManagement_Bookings.sas, sections 2.2.1
   through 2.2.3. The PROC FORMAT CNTLIN pattern (building a format from a
   data set instead of a VALUE statement), the PROC SQL deposit/balance
   computed columns (20%/80% of holiday_cost), and the INTCK-driven
   deposit-vs-balance split are all copied unmodified from the source.
   Substitution: mock destinations + bookings tables shaped like
   SAS/Data/Inputs/Destinations.csv and Bookings.csv are supplied inline via
   DATALINES in place of the raw.* libnames, and the repo's proprietary
   nlmnlgbp8.2 currency format (defined in the binary SAS/Shared/formats.sas7bcat
   catalog, not in any .sas source file) is swapped for the standard DOLLAR
   format so the bundle doesn't depend on an unshippable format catalog. */

data destinations;
    length code $2 description $23;
    input code $ description $20.;
    datalines;
BC Beautiful Coastline
CN Coastal Nirvana
RJ Rolling Jungle
TI Tropical Island
;
run;

data bookings;
    length family_name $17 room_type $9 destination_code $2;
    input family_name $ room_type $ booking_id $ customer_id booked_date :date9. departure_date :date9. holiday_cost destination_code $;
    format booked_date departure_date date9. holiday_cost dollar8.2;
    datalines;
Swinburn Double 100026 981 15AUG2012 03SEP2012 1342.44 BC
Frere Family 100041 992 20JUL2013 19APR2014 2114.92 CN
Ghey Family 100054 1020 02NOV2012 16AUG2013 2675.90 RJ
Hancock Double 100072 1044 14DEC2013 22DEC2013 1696.14 TI
;
run;

/* 2.2.1 - Formatting the destination_code column via a CNTLIN format built from a data set */
data destinations_fmt;
    retain fmtname "$destination_fmt" type "C";
    set destinations(rename = (code = start description = label));
run;
proc format cntlin = destinations_fmt;
run;

data bookings;
    format destination_code $destination_fmt.;
    set bookings;
run;

proc print data = bookings;
run;

/* 2.2.2 / 2.2.3 - Compute deposit (20%) and balance (80%), then split by
   lead time: >42 days before departure -> deposit table, else -> balance table */
proc sql;
    CREATE TABLE bookings_priced AS
        SELECT * ,
               0.2 * holiday_cost as deposit,
               0.8 * holiday_cost as balance
        FROM bookings
        ORDER BY booked_date;
quit;

data bookings_deposit bookings_balance;
    set bookings_priced;
    if abs(intck("day", booked_date, departure_date, "continuous")) > 42 then output bookings_deposit;
    else output bookings_balance;
run;

title1 "Bookings:";
title2 "Deposit (booked over 6 weeks before start)";
proc print data = bookings_deposit noobs label;
run;
title2 "Balance (booked 6 or fewer weeks before start)";
proc print data = bookings_balance noobs label;
run;
title;
