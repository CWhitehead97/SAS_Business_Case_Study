/* Adapted from SAS/Programs/1-ImportingInputData.sas (raw.households block).
   Column layout, INFILE/INPUT statement, lengths, formats and labels are
   copied unmodified from the source script. Substitutions for this bundle:
   the repo reads SAS/Data/Inputs/Households.csv via LIBNAME "inputs"; here
   the same 8 data rows (copied verbatim from that CSV) are supplied inline
   via DATALINES so the bundle is self-contained, and the ODS PDF contents
   report is swapped for PROC CONTENTS + PROC PRINT so the run produces a
   listing instead of a file on disk. */

data households;
    length family_name $17
           forename $11
           title $5
           gender $6
           loyalty_id $10
           address_1 $51
           address_2 $43
           address_3 $42
           address_4 $16
           postcode $8
           email1 $45
           contact_preference $18
           interests $9;

    infile datalines dsd firstobs = 1;

    input customer_id family_name $ forename $
          title $ Gender $ dob :date9. loyalty_id $
          address_1 $ address_2 $ address_3 $ address_4 $
          Postcode $ email1 $ contact_preference $ interests $ customer_startdate :date9. contact_date :date9.;

    format dob customer_startdate contact_date date9.;

    label	customer_id = 'Customer Identification'
            postcode = 'Postcode'
			family_name = 'Family Name'
            forename = 'Forename'
            gender = 'Gender'
            title = 'Title'
            address_1 = "Address1"
            address_2 = "Address2"
            address_3 = "Address3"
            address_4 = "Address4"
			customer_startdate = 'Customer Enrolment Date'
			contact_date = 'Date Customer last contacted'
			dob = 'Date of Birth'
			contact_preference = 'Customer Contact Preference'
			loyalty_id = 'Loyalty Identification'
			Interests = 'Customer Interests'
			Email1 = 'Email Address';
datalines;
943,Mountford,Nico,Mr,M,18JAN1957,,120 Chaucer Way,Northwich,Cheshire,England,CW9 6DS,nico.mountford@sascasestudy.com,DNM,,23MAR2002,10NOV2014
981,Swinburn,Paris,Miss,F,10APR1956,,137 Rose Cottages Alma Road,Birmingham,West Midlands,England,B29 6SE,paris.swinburn@sascasestudy.com,Post,F,03JAN2000,05AUG2013
992,Frere,Allison,Mrs,F,13SEP1961,,39 Clarence Clump Clarence Road/Alma Road,Oldham,Lancashire,England,OL6 0ZN,allison.frere@sascasestudy.com,E-Mail,F,01APR2005,08JUL2014
1020,Ghey,Rachel,Mrs,F,08OCT1945,,98 Coltart Rd,Redruth,Cornwall,England,TR15 2DH,rachel.ghey@sascasestudy.com,E-Mail,T,25JUL1990,26OCT2014
1041,Courtier,Ian,Sir,M,15FEB1981,,32 Hendys Cottages,Lincoln,Lincolnshire,England,LN5 0NG,ian.courtier@sascasestudy.com,E-Mail,,28MAY2020,14APR2021
1044,Hancock,Roderick,Mr.,M,07OCT1956,,8 Pecksniff St,Northampton,Northamptonshire,England,NN4 6AF,roderick.hancock@sascasestudy.com,Post,P,08MAR2006,08DEC2014
1049,Braytham,Evelin,Mrs,F,10OCT1960,,7 Lucas Lane,Northallerton,Yorkshire North,England,DL6 1NG,evelin.braytham@sascasestudy.com,E-Mail,T,18NOV2001,23JUN2014
1050,Paget,Mckayla,Mrs,F,17APR1947,,140 Pier Street,Manchester,Lancashire,England,M9 2BW,mckayla.paget@sascasestudy.com,E-Mail,E,02APR1988,25NOV2014
;
run;

title1 "Metadata of Created Table:";
title2 "Households";
proc contents data = households;
run;

title2 "Sample rows";
proc print data = households label;
    var customer_id family_name forename title gender dob contact_preference interests;
run;
title;
