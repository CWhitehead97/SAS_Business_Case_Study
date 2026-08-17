/* Adapted from SAS/Macros/print.sas, called unmodified. This wrapper macro
   is called throughout the repo's reporting sections, e.g.
   %print(lib=detail, file=households_detail, noobs = true, obs = 30, var = customer_id primary_householder)
   in 2.1-DataManagement_Households.sas and %print(lib=marts, file=bookings_deposit, noobs = true, obs = 30)
   in 2.2-DataManagement_Bookings.sas. This bundle exercises its lib/file
   existence check, its obs= and var= passthrough, and its noobs=/nolabel=
   validation branches (including the deliberate "true"/"false" typo-guard
   %put ERROR: messages) against a small mock bookings table shaped like the
   repo's marts.bookings_deposit. */

%macro print (lib=work, file=, obs=max, var=, format=, noobs=, nolabel=);
	%if %length(&lib..&file.)=0 %then %put
		%str(ER)ROR: Parameters LIB and FILE are required;
	%else %if %qsysfunc(exist(&lib..&file.))=0 %then %put
		%str(ER)ROR: Data set not found;

	%else %do;
		proc print data=&lib..&file. (obs=&obs.) %if %upcase(&noobs.) = TRUE %then noobs;
                                                 %else %if %length(&noobs.) > 0 AND %upcase(&noobs.) ne FALSE %then %put %str(ER)ROR: Noobs parameter must be true or false if included;
                                                 %if %upcase(&nolabel.) = FALSE OR %length(&nolabel.) = 0 %then label ;
                                                 %else %if %upcase(&nolabel.) ne TRUE %then %put %str(ER)ROR: Nolabel parameter must be true or false if included;
                                                ;
			%if %length(&var.)>0 %then %do;
				var &var.;
			%end;
			%if %length(&format.)>0 %then %do;
				format &format.;
			%end;
		run;
	%end;
%mend;

/* Mock bookings_deposit, shaped like marts.bookings_deposit from
   2.2-DataManagement_Bookings.sas (booking_id, customer_id, family_name,
   destination_code, holiday_cost, deposit, balance) */
data work.bookings_deposit;
    length family_name $17 destination_code $2;
    label booking_id = 'Booking ID'
          customer_id = 'Customer ID'
          family_name = 'Family Name'
          destination_code = 'Destination Code'
          holiday_cost = 'Total Cost of Holiday'
          deposit = 'Deposit (20%)'
          balance = 'Balance (80%)';
    input booking_id $ customer_id family_name $ destination_code $ holiday_cost;
    deposit = 0.2 * holiday_cost;
    balance = 0.8 * holiday_cost;
    datalines;
100026 981 Swinburn BC 1342.44
100041 992 Frere CN 2114.92
100054 1020 Ghey RJ 2675.90
100072 1044 Hancock TI 1696.14
;
run;

/* As called from 2.2-DataManagement_Bookings.sas:
   %print(lib=marts, file=bookings_deposit, noobs = true, obs = 30) */
%print(lib=work, file=bookings_deposit, noobs=true, obs=30)

/* As called from 2.1-DataManagement_Households.sas, restricting to a var list:
   %print(lib=detail, file=households_detail, noobs = true, obs = 30, var = customer_id primary_householder) */
%print(lib=work, file=bookings_deposit, noobs=true, obs=30, var=booking_id family_name holiday_cost deposit balance)

/* Exercise the macro's own validation guard: an invalid noobs value should
   emit "ERROR: Noobs parameter must be true or false if included" without
   halting the run, exactly as the macro's %put branch is written to do. */
%print(lib=work, file=bookings_deposit, noobs=maybe, obs=5)
