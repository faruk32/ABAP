CLASS zdate_to_struct DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

TYPES: BEGIN OF rtpg_date_struct,
                      year  TYPE i,
                      month TYPE i,
                      day   TYPE i,
       END OF rtpg_date_struct.


  METHODS: date_to_struct
   IMPORTING i_date TYPE datum
   RETURNING VALUE(e_str_date) TYPE rtpg_date_struct.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZDATE_TO_STRUCT IMPLEMENTATION.


  METHOD date_to_struct.

DATA: l_month_day TYPE i,
        l_date_i    TYPE i,
        l_date_c(8) TYPE c.

  CLEAR e_str_date.

*  Convert the date into an integer in two steps:
*                          Step 1: Convert the date to a char.
*                          Step 2: Convert the char to an integer.
*  Directly converting a date to an integer results in the number of
*  days since 01.01.0001
*  MOVE i_date   TO l_date_c.
*  MOVE l_date_c TO l_date_i.
  l_date_c = i_date.
  l_date_i = l_date_c.


  e_str_date-year  = l_date_i DIV 10000.
  l_month_day      = l_date_i MOD 10000.
  e_str_date-month = l_month_day DIV 100.
  e_str_date-day   = l_month_day MOD 100.


  ENDMETHOD.
ENDCLASS.
