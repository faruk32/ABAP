CLASS zcl_duplicate_handle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DUPLICATE_HANDLE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    SELECT  * FROM zpatbh_bed
      INTO TABLE @DATA(lt_patbh_bed_old).
    DATA(lt_patbh_bed_new) = lt_patbh_bed_old.
    SORT lt_patbh_bed_new BY currentdate.
    DELETE ADJACENT DUPLICATES FROM lt_patbh_bed_new COMPARING patientid ipdbill matnr admid currentdate.
    DELETE lt_patbh_bed_new WHERE admid IS INITIAL.
    DELETE lt_patbh_bed_new WHERE ipdbill = 'IP5000176'.
    DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_old.
    MODIFY zpatbh_bed FROM TABLE @lt_patbh_bed_new.
    out->write( 'Done' ).

  ENDMETHOD.
ENDCLASS.
