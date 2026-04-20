CLASS zcl_hims_consultation_time_gap DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    " Define timestamp type if not available globally
    TYPES: ty_timestamp TYPE timestamp.

    " Static method to calculate difference in seconds
    CLASS-METHODS get_diff_in_seconds
      IMPORTING
        iv_tstmp1      TYPE ty_timestamp
        iv_tstmp2      TYPE ty_timestamp
      RETURNING
        VALUE(rv_diff) TYPE tzntstmpl.

ENDCLASS.



CLASS ZCL_HIMS_CONSULTATION_TIME_GAP IMPLEMENTATION.


  METHOD get_diff_in_seconds.
    " Returns the difference (t1 - t2) in seconds.
    " If t1 < t2 or invalid, it handles the exception gracefully.

    IF iv_tstmp1 IS INITIAL OR iv_tstmp2 IS INITIAL.
      rv_diff = 0.
      RETURN.
    ENDIF.

    TRY.
        rv_diff = cl_abap_tstmp=>subtract(
                    tstmp1 = iv_tstmp1
                    tstmp2 = iv_tstmp2
                  ).
      CATCH cx_parameter_invalid_range cx_parameter_invalid_type.
        rv_diff = 0.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
