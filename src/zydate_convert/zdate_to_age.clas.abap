CLASS zdate_to_age DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF rtpg_date_struct,
             year  TYPE i,
             month TYPE i,
             day   TYPE i,
           END OF rtpg_date_struct.

    METHODS: Date_to_age
      IMPORTING i_from_date  TYPE datum
                i_to_date    TYPE datum
      EXPORTING
                e_age_years  TYPE i
                e_age_months TYPE i
                e_age_days   TYPE i.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZDATE_TO_AGE IMPLEMENTATION.


  METHOD date_to_age.

    DATA: l_days          TYPE i,
          l_max_days      TYPE i,
          l_str_from_date TYPE rtpg_date_struct,
          l_str_to_date   TYPE rtpg_date_struct,
          l_prev_month    LIKE l_str_from_date-month,
          l_prev_year     LIKE l_str_from_date-year.

* Calculate total number of days
    l_days = i_to_date - i_from_date.

* If TO DATE is greater than FROM DATE, raise error
*  IF l_days < 0.
*    RAISE invalid_date_range.
*  ENDIF.

    DATA(obj_date_to_struct) = NEW zdate_to_struct( ).

    l_str_from_date = obj_date_to_struct->date_to_struct( EXPORTING i_date = i_from_date ).
    l_str_to_date = obj_date_to_struct->date_to_struct( EXPORTING i_date = i_to_date ).



* Calculate number of years
    e_age_years = l_str_to_date-year - l_str_from_date-year.

* Calculate number of months
    e_age_months = l_str_to_date-month - l_str_from_date-month.

    IF e_age_months < 0.
      ADD      12 TO   e_age_months.
      IF e_age_years NE 0.
        SUBTRACT 1 FROM e_age_years.
      ENDIF.
    ENDIF.

* Calculate number of days
    e_age_days   = l_str_to_date-day  - l_str_from_date-day.
    IF e_age_days IS NOT INITIAL.
      e_age_days = e_age_days + 1.
    ENDIF.


    IF e_age_days < 0.
      l_prev_month = l_str_to_date-month - 1.
      l_prev_year  = l_str_to_date-year.

      IF l_prev_month = 0.
        ADD 12 TO l_prev_month.
        SUBTRACT 1 FROM l_prev_year .
      ENDIF.

      DATA(obj_max_day_month) = NEW zmax_days_in_month(  ).

      l_max_days = obj_max_day_month->max_day_month( EXPORTING i_date_month = l_prev_month i_date_year = l_prev_year ).



      IF sy-subrc = 0.
        e_age_days = e_age_days + l_max_days.
        SUBTRACT 1 FROM e_age_months.
        IF e_age_months < 0.
          ADD 12 TO e_age_months.
          SUBTRACT 1  FROM e_age_years.
        ENDIF.
      ENDIF.
    ENDIF.



  ENDMETHOD.
ENDCLASS.
