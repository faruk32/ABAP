CLASS zcl_test_ooabap DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TEST_OOABAP IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA(lv_admission_timestamp) = CONV timestamp( '20250325103000' ). " 10.30 am 25.03.2025 yyyymmddhhmmss
    DATA(lv_current_timestamp) = CONV timestamp( '20250325123000' ). " 12.30 pm 25.03.2025
    DATA(lv_admission_timestamp1) = CONV timestamp( '20250325103000' ). " 10.30 am 25.03.2025 yyyymmddhhmmss
    DATA(lv_current_timestamp1) = CONV timestamp( '20250325093000' ). " 09.30 am 25.03.2025

    DATA(obj1) =  NEW zcl_eff_date_adjust( lv_adm_timestamp = '20250325103000' lv_curr_timestamp = '20250325093000' ).

    out->write( |Done....| ).
*    DATA(lv_date) = obj1->get_effective_date( admission_timestamp = lv_admission_timestamp
*                              current_timestamp   =  lv_current_timestamp ).
*    DATA(lv_date1) = zcl_eff_date_adjust=>get_effective_date( admission_timestamp = lv_admission_timestamp1
*                              current_timestamp   =  lv_current_timestamp1 ).
*    DATA(lv_user) =  cl_abap_context_info=>get_user_technical_name(  ).
*    out->write( |user: { lv_user }| ).
*    out->write( |call using instance { lv_date }| ).
*    out->write( |call using class { lv_date1 } | ).


  ENDMETHOD.
ENDCLASS.
