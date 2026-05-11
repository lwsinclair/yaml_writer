/* yaml_writer: %inline_nest, cat=mapping -- compact inline mappings
   like HEIGHT: 61.2, WEIGHT: 95. Macro body is from
   yaml_writer/06_macro/inline_nest.sas in the source repo, with the
   count() call substituted for countw(). */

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

/* Build the inline mapping. Each row's HW_INLINE column carries a
   compact "HEIGHT: <v>, WEIGHT: <v>" representation suitable for
   downstream YAML emission. */
data class_inline_mapping;
   set sashelp.class;
   %inline_nest(key=HW_INLINE, varlist=HEIGHT WEIGHT, cat=mapping);
run;

proc print data=class_inline_mapping;
   var name age height weight HW_INLINE;
run;
