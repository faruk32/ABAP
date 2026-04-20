CLASS zcl_bp_adjust DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    METHODS: adjust_bp_patient.
    INTERFACES: if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_ADJUST IMPLEMENTATION.


  METHOD adjust_bp_patient.
    DATA: ls_patient TYPE zpatient_reg,
          lt_patient TYPE TABLE OF zpatient_reg.
    SELECT MAX( Customer ) FROM i_customer WHERE CustomerAccountGroup = 'ZPAT' INTO @DATA(max_bp).
    SELECT MAX( customerid ) FROM zpatient_reg INTO @DATA(max_patient).
    SELECT MAX( zpatient_id ) FROM zpatient_reg INTO @DATA(max_zpat_id).

    DATA(i_maxbp) = CONV i( max_bp ).
    DATA(i_maxpatient) = CONV i( max_patient ).
    DATA(i_gap) = i_maxbp - i_maxpatient.
    IF i_gap > 0.
      max_zpat_id += 1.
      DO i_gap TIMES.
        DATA(lv_patient) = CONV i(  max_zpat_id + i_gap - 1 ).
        ls_patient = VALUE #( zpatient_id = lv_patient
                              customerid = max_bp
                              zfname = 'Patient w/o BP' ).
        APPEND ls_patient TO lt_patient.
        CLEAR ls_patient.
        i_gap -= 1.
      ENDDO.
      MODIFY zpatient_reg FROM TABLE @lt_patient.
    ELSEIF i_gap < 0.
      DATA(p_gap) = -1 * i_gap.
      DO p_gap TIMES.
        DATA(lv_patient2) = CONV i( max_zpat_id - p_gap + 1 ).
        SELECT SINGLE * FROM zpatient_reg WHERE zpatient_id = @lv_patient2 INTO @ls_patient.
        APPEND ls_patient to lt_patient.
        CLEAR ls_patient.
        p_gap -= 1.
      ENDDO.
      DELETE zpatient_reg FROM TABLE @lt_patient.
    ENDIF.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    call METHOD adjust_bp_patient.
     out->write( 'Done...' ).
  ENDMETHOD.
ENDCLASS.
