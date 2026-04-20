CLASS zcl_bp_draft_hadler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_DRAFT_HADLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    SELECT * FROM zpatient_reg_dt INTO TABLE @DATA(lt_patient_reg).
    DELETE zpatient_reg_dt FROM TABLE @lt_patient_reg.
  ENDMETHOD.
ENDCLASS.
