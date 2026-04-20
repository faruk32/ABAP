CLASS zcl_eff_date_adjust DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC  .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS get_effective_date
      IMPORTING admission_timestamp TYPE timestamp
                current_timestamp   TYPE timestamp
      RETURNING VALUE(new_date)     TYPE zdate.
    METHODS: constructor
      IMPORTING lv_adm_timestamp  TYPE timestamp
                lv_curr_timestamp TYPE timestamp.
    METHODS: display IMPORTING lv_data TYPE any .
    DATA: new_date TYPE c LENGTH 10.
    CLASS-METHODS get_system_date
      RETURNING VALUE(new_date) TYPE zdate.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_EFF_DATE_ADJUST IMPLEMENTATION.


  METHOD constructor.
    me->new_date =  get_effective_date( admission_timestamp = lv_adm_timestamp
                                        current_timestamp = lv_curr_timestamp ).
*    data(lv_date) =
    display( me->new_date ). " s4hana cl_demo_output=>display().
  ENDMETHOD.


  METHOD display.
    DATA(lv_str) = |This is to display { new_date }|.

    DATA(lv_display)  = lv_str .
  ENDMETHOD.


  METHOD get_effective_date.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    CONVERT TIME STAMP admission_timestamp TIME ZONE time_zone INTO TIME DATA(admission_time).
    CONVERT TIME STAMP current_timestamp TIME ZONE time_zone INTO TIME DATA(current_time).
    DATA(lv_time_gap) = current_time - admission_time.
    IF lv_time_gap >= 0.
      CONVERT TIME STAMP current_timestamp TIME ZONE time_zone INTO DATE DATA(current_date).

    ELSE.
      CONVERT TIME STAMP current_timestamp TIME ZONE time_zone INTO DATE current_date.
      current_date -= 1.
    ENDIF.
    new_date = current_date.
  ENDMETHOD.


  METHOD get_system_date.
    TRY.
        DATA(zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(lv_timestamp).
    CONVERT TIME STAMP lv_timestamp TIME ZONE zone INTO DATE new_date.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA(lv_admission_timestamp) = CONV timestamp( '20250325103000' ). " 10.30 am 25.03.2025  24 hrs  00.00 to 23.59 10:30:00 to 10:29:59
    DATA(lv_current_timestamp) = CONV timestamp( '20250325123000' ). " 9.30 am 30.03.2025     current date admission time

    DATA(lv_date) = get_effective_date( admission_timestamp = lv_admission_timestamp
                                        current_timestamp   = lv_current_timestamp ).

    out->write( lv_date ).
  ENDMETHOD.
ENDCLASS.
