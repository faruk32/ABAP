CLASS zmax_days_in_month DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

  METHODS: max_day_month
   IMPORTING i_date_month TYPE i
             i_date_year  TYPE i
    RETURNING VALUE(e_max_days) TYPE i.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZMAX_DAYS_IN_MONTH IMPLEMENTATION.


  METHOD max_day_month.

    DATA: l_leap_year TYPE i.

    CLEAR e_max_days.

    CASE i_date_month.
      WHEN 1 OR 3 OR 5 OR 7 OR 8 OR 10 OR 12.
        e_max_days = 31.

      WHEN 4 OR 6 OR 9 OR 11.
        e_max_days = 30.

      WHEN 2.
*  Find out whether or not it is a leap year
        l_leap_year = i_date_year MOD 400.
*  If the year can be divided by 400: it's a leap-year
        IF l_leap_year = 0.
          e_max_days = 29.
        ELSE.
          l_leap_year = i_date_year MOD 100.
*  If the year can be divided by 100, but not by 400:
*  it's not a leap-year
          IF l_leap_year = 0.
            e_max_days = 28.
          ELSE.
*  If the year can be divided by 4, but not by 100:
*  it's a leap-year
            l_leap_year = i_date_year MOD 4.
            IF l_leap_year = 0.
              e_max_days = 29.
            ELSE.
*  If the year cannot be divided by 4: it's not a leap-year
              e_max_days = 28.
            ENDIF.
          ENDIF.
        ENDIF.
    ENDCASE.


  ENDMETHOD.
ENDCLASS.
