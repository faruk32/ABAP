CLASS zcl_bp_create_handler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BP_CREATE_HANDLER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lt_patient_id TYPE TABLE OF zpatient_reg.
    IF  lt_patient_id IS NOT INITIAL.
      SELECT * FROM zpatient_reg
      FOR ALL ENTRIES IN @lt_patient_id
      WHERE zpatient_id = @lt_patient_id-zpatient_id
      INTO TABLE @DATA(lt_patient_reg).
      DELETE zpatient_reg FROM TABLE @lt_patient_reg.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
