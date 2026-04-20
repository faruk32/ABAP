CLASS zcl_test_book_surg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TEST_BOOK_SURG IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

   DATA: lv_sdate TYPE zhims_i_ipd_surg_hdr-Sursdat,
          lv_edate TYPE zhims_i_ipd_surg_hdr-Suredat,
          lv_stime TYPE zhims_i_ipd_surg_hdr-Surstime,
          lv_etime TYPE zhims_i_ipd_surg_hdr-Suretime.

    SELECT * FROM zipd_surg_mate_i
    WHERE otroom IS NOT INITIAL
    INTO TABLE @DATA(lt_ot).
    SORT lt_ot BY sydate.

    LOOP AT lt_ot INTO DATA(ls_ot).
      READ TABLE lt_ot INTO DATA(wa_ot) WITH KEY sydate = ls_ot-sydate  Otroom = ls_ot-Otroom BINARY SEARCH.

      IF ls_ot-sursdat EQ wa_ot-sursdat AND ls_ot-suredat EQ ls_ot-suredat.
*        IF ( ls_ot-surstime GE wa_ot-suretime AND ls_ot-suretime LE wa_ot-suretime )
*           OR ( ls_ot-surstime LT wa_ot-surstime AND ls_ot-suretime LT wa_ot-suretime )
*           OR ( ls_ot-surstime GT wa_ot-suretime AND ls_ot-suretime GT wa_ot-suretime )
*           OR ( ls_ot-surstime LT wa_ot-suretime AND ls_ot-suretime GT wa_ot-suretime ).



*        ENDIF.
      ENDIF.
    ENDLOOP.

*  ls_time = wa_ot-Surstime .
*  IF ls_ot-Surstime GT wa_ot-Surstime.
*    DATA(date_gap_low) =  ls_ot-Surstime - wa_ot-Surstime .
*    DO date_gap_low TIMES.
*
*      APPEND ls_time TO lt_time.
*      ls_time += 15.
**        CLEAR: ls_date.
*    ENDDO.
*  ELSE.
*    ls_time = wa_ot-Surstime.
*    APPEND ls_time TO lt_time.
*    CLEAR ls_time.
*  ENDIF.
*  temp_date = ls_time.
*  CLEAR: ls_time.
*
*  IF ls_ot-Suretime LT wa_ot-suretime.
*    ls_time = ls_ot-Suretime + 15.
*    DATA(date_gap_high) =  wa_ot-suretime - ls_ot-Suretime .
*    DO date_gap_high TIMES.
*
*      APPEND ls_time TO lt_time.
*      ls_time += 15.
**        CLEAR: ls_date.
*    ENDDO.
*  ELSE.
*    ls_time = wa_ot-suretime.
*    APPEND ls_time TO lt_time.
*    CLEAR ls_time.
*  ENDIF.
*  DELETE lt_time WHERE table_line LT wa_ot-surstime OR table_line GT wa_ot-suretime .
*  SORT lt_time .
*  DELETE ADJACENT DUPLICATES FROM lt_time COMPARING ALL FIELDS." WHERE table_line LT adm_date OR table_line GT discharge_date .

  ENDMETHOD.
ENDCLASS.
