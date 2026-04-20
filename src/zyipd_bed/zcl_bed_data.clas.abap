CLASS zcl_bed_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BED_DATA IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA ls_bed_item TYPE zipd_bed_item.
    DATA lt_bed_item TYPE TABLE OF zipd_bed_item.
    SELECT * FROM zipd_bed WHERE eff_date LE '20250128' AND eff_date GE '20250415' INTO TABLE @DATA(lt_bed_dummy).
*    SELECT * FROM zipd_bed WHERE eff_date LE '20241218' AND eff_date GE '20241218' INTO TABLE @DATA(lt_bed_dummy).
    LOOP AT lt_bed_dummy INTO DATA(ls_bed_hd).
      SELECT * FROM zipd_bed_item WHERE patient_id = @ls_bed_hd-patient_id AND adm_id = @ls_bed_hd-adm_id
      INTO TABLE @lt_bed_item.
      DELETE zipd_bed_item FROM TABLE @lt_bed_item.
      CLEAR lt_bed_item.
    ENDLOOP.
    DELETE zipd_bed FROM TABLE @lt_bed_dummy.

  ENDMETHOD.
ENDCLASS.
