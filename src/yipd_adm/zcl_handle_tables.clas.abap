CLASS zcl_handle_tables DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HANDLE_TABLES IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_table            TYPE c LENGTH 40,
          lv_patient_field    TYPE c LENGTH 20,
          lv_adm_field        TYPE c LENGTH 20,
          lv_ipd_bill_field   TYPE c LENGTH 20,
          lv_patient_id       TYPE zpatient_id,
          lv_adm_id           TYPE zadm_id,
          lv_ipd_bill         TYPE zipd_bill,
          flag                TYPE c LENGTH 3,
          lv_where_condition1 TYPE c LENGTH 100,
          lv_where_condition2 TYPE c LENGTH 100,
          lv_where_condition3 TYPE c LENGTH 100,
          lv_where_condition  TYPE c LENGTH 120.

    lv_table  =  'ZIPD_ADM'.
    lv_patient_field  =  ''.
    lv_adm_field  =  ''.
    lv_ipd_bill_field  =  ''.
    lv_patient_id  =  ''.
    lv_adm_id  =  ''.
    lv_ipd_bill  =  ''.
    flag  =  ''.
    lv_where_condition1  =  ''.
    lv_where_condition2  =  ''.
    lv_where_condition3  =  ''.
    lv_where_condition  =  ''.


    DATA         : lt_data   TYPE REF TO data.
    FIELD-SYMBOLS: <table>  TYPE STANDARD TABLE.
    TRY.
        CREATE DATA lt_data TYPE STANDARD TABLE OF (lv_table).
      CATCH cx_root INTO DATA(lx_root).
        out->write( 'Enter the Values...' ).
    ENDTRY.
    ASSIGN lt_data->* TO <table>.
*    Commented By Rajib For future dev 08-05-2025
*    CONSTANTS: lc_and TYPE c LENGTH 3 VALUE 'AND'.
*    CONSTANTS: lc_eq TYPE c LENGTH 3 VALUE ' = '.
*    CONSTANTS: lc_empty TYPE c LENGTH 3 VALUE ' '''.
*    IF lv_patient_id IS NOT INITIAL.
*      lv_where_condition1 = |{ lv_patient_field }{ lc_eq }{ lv_patient_id }|.
*    ELSE.
*      lv_where_condition1 = |{ lv_patient_field }{ lc_eq }{ lc_empty }|.
*    ENDIF.
*    IF lv_adm_id IS NOT INITIAL.
*      lv_where_condition2 = |{ lv_adm_field }{ lc_eq }{ lv_adm_id }|.
*    ELSE.
*      lv_where_condition2 = |{ lv_adm_field }{ lc_eq }{ lc_empty }|.
*    ENDIF.
*    IF lv_ipd_bill IS NOT INITIAL.
*      lv_where_condition3 = |{ lv_ipd_bill_field }{ lc_eq }{ lv_ipd_bill }|.
*    ELSE.
*      lv_where_condition3 = |{ lv_ipd_bill_field }{ lc_eq }{ lc_empty }|.
*    ENDIF.
*
*
*
*    IF lv_where_condition1 IS NOT INITIAL AND lv_where_condition2 IS NOT INITIAL AND lv_where_condition3 IS NOT INITIAL.
*      lv_where_condition = |{ lv_where_condition1 } { lv_where_condition2 } { lv_where_condition3 }|.
*    ELSEIF lv_where_condition1 IS NOT INITIAL AND lv_where_condition2 IS NOT INITIAL AND lv_where_condition3 IS INITIAL.
*      lv_where_condition = |{ lv_where_condition1 } { lv_where_condition2 }|.
*    ELSEIF lv_where_condition1 IS NOT INITIAL AND lv_where_condition3 IS NOT INITIAL AND lv_where_condition2 IS INITIAL.
*      lv_where_condition = |{ lv_where_condition1 } { lv_where_condition3 }|.
*    ELSEIF lv_where_condition2 IS NOT INITIAL AND lv_where_condition3 IS NOT INITIAL AND lv_where_condition1 IS INITIAL.
*      lv_where_condition = |{ lv_where_condition2 } { lv_where_condition3 }|.
*    ENDIF.
    IF lv_table IS INITIAL.
      out->write( 'Enter the Table Name' ).
    ELSE.
      TRY.
          IF lv_where_condition IS NOT INITIAL.
            SELECT *  FROM (lv_table) WHERE (lv_where_condition) INTO TABLE @<table>.
          ELSE.
            SELECT *  FROM (lv_table) INTO TABLE @<table>.
          ENDIF.

          IF flag = 'UPD'.
            MODIFY (lv_table) FROM TABLE @<table>.
            COMMIT WORK.
          ENDIF.
          IF flag = 'DEL'.
            DELETE (lv_table) FROM TABLE @<table>.

            COMMIT WORK.
          ENDIF.
        CATCH cx_root.
          out->write( 'Short dump query is not correct' ).
      ENDTRY.
    ENDIF.

    out->write( 'Done...' ).


  ENDMETHOD.
ENDCLASS.
