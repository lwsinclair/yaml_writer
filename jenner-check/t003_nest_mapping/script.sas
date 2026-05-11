/* yaml_writer: %nest, cat=mapping -- builds a multi-line mapping value
   embedded in a single character column. The "&nw;" placeholders mark
   newlines that get expanded when the dataset is later streamed to a
   YAML file. Macro body is from yaml_writer/06_macro/nest.sas in the
   source repo, with the count() call substituted for countw(). */

%macro nest(key=, varlist=, cat=mapping, indent=1, maxlength=1000);
%let varlist = %sysfunc(compbl(&varlist));
%let varnum  = %sysfunc(countw(&varlist));
%do i = 1 %to &varnum + 1;
  %let var&i = %sysfunc(scan(&varlist, &i, %str( )));
%end;
length &key $&maxlength.;
%if %index(%lowcase(&cat), mapping) %then %do;
  %do i = 1 %to &varnum;
    &key = catx(cat(" &nw;", repeat(" ", &indent * 2 + 2)), &key,
                catx(": ", vname(&&var&i), &&var&i));
    %if &i = &varnum %then %do;
      &key = cat(" &nw;", repeat(" ", &indent * 2 + 2), &key);
    %end;
  %end;
%end;
%if %index(%lowcase(&cat), sequence) %then %do;
  %do i = 1 %to &varnum;
    &key = catx(cat(" &nw;", repeat(" ", &indent * 2 + 2)), &key,
                cat("- ", &&var&i));
    %if &i = &varnum %then %do;
      &key = cat(" &nw;", repeat(" ", &indent * 2 + 2), &key);
    %end;
  %end;
%end;
%mend;

data class_nested_mapping;
   set sashelp.class;
   %nest(key=HW, varlist=HEIGHT WEIGHT, cat=mapping, indent=3);
run;

proc print data=class_nested_mapping;
   var name HW;
run;
