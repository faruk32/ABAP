CLASS zdays_time DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS: days_time
      IMPORTING
        start_date TYPE datum
        end_date   TYPE datum
        start_time TYPE uzeit
        end_time   TYPE uzeit
      EXPORTING
        duration   TYPE sy-tabix
        days       TYPE i
        hours      TYPE i.

PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZDAYS_TIME IMPLEMENTATION.


  METHOD days_time.

    DATA: diff TYPE i.

    diff = end_date - start_date.
    IF diff < 24000 AND diff > -24000.
      duration =  ( ( end_date - start_date ) * 86400 )
               +    ( end_time - start_time ).
    ELSE.
      duration = 0.
    ENDIF.
    IF duration < 0. duration = 0. ENDIF.

    DATA(hours_cal) = duration / 3600.

    days = duration div 86400.
    DATA(rest) = duration MOD 86400.
    hours = rest DIV 3600.

  ENDMETHOD.
ENDCLASS.
