/* yaml_writer: %inline_nest, cat=sequence -- compact inline sequences
   like [Alfred, 14]. Macro body is from yaml_writer/06_macro/inline_nest.sas
   in the source repo, with the count() substituted to countw() to match
   the SAS-recommended idiom for counting words. */

%macro inline_nest(key=, varlist=, cat=mapping, maxlength=1000);
%let varlist = %sysfunc(compbl(&varlist));
%let varnum  = %sysfunc(countw(&varlist));
%do i = 1 %to &varnum + 1;
  %let var&i = %sysfunc(scan(&varlist, &i, %str( )));
%end;
length &key $&maxlength.;
%if %index(%lowcase(&cat), mapping) %then %do;
  %do i = 1 %to &varnum;
    &key = catx(", ", &key, catx(": ", vname(&&var&i), &&var&i));
    %if &i = &varnum %then %do; &key = cats("{", &key, "}"); %end;
  %end;
%end;
%if %index(%lowcase(&cat), sequence) %then %do;
  &key = cats("[", catx(", ", of &varlist), "]");
%end;
%mend;

data class_inline_sequence;
   set sashelp.class;
   %inline_nest(key=NAMEAGE,  varlist=NAME AGE,       cat=sequence);
   %inline_nest(key=HW,       varlist=HEIGHT WEIGHT,  cat=sequence);
run;

proc print data=class_inline_sequence;
   var name age height weight NAMEAGE HW;
run;
