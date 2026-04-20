CLASS zcl_adm_subhead_handle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ADM_SUBHEAD_HANDLE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

DATA: lv_adm_id TYPE zadm_id,
      lv_adm_pack TYPE c LENGTH 90.

  SELECT * from zipd_adm_pack_dt WHERE adm_id = @lv_adm_id and admpack = @lv_adm_pack INTO TABLE @DATA(IT_SUBHEAD).


  DELETE zipd_adm_pack_dt FROM TABLE @it_subhead.

  ENDMETHOD.
ENDCLASS.
