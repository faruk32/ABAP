CLASS zcl_spr_date_handeler DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
   INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SPR_DATE_HANDELER IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    SELECT * FROM zipd_spr WHERE patientid is INITIAL or adm_id is INITIAL or zdate is INITIAL INTO TABLE @DATA(it_spr).
    DELETE zipd_spr FROM TABLE @it_spr.

    SELECT * FROM zipd_sprdt WHERE patientid is INITIAL or admid is INITIAL or zdate is INITIAL INTO TABLE @DATA(it_spr_dt).
    DELETE zipd_sprdt FROM TABLE @it_spr_dt.

    SELECT * FROM zipd_spr_item WHERE patientid is INITIAL or adm_id is INITIAL or zdate is INITIAL INTO TABLE @DATA(it_spr_item).
    DELETE zipd_spr_item FROM TABLE @it_spr_item.

    SELECT * FROM zipd_spr_itemdt WHERE patientid is INITIAL or admid is INITIAL or zdate is INITIAL INTO TABLE @DATA(it_spr_itemdt).
    DELETE zipd_spr_itemdt FROM TABLE @it_spr_itemdt.

    COMMIT WORK.

  ENDMETHOD.
ENDCLASS.
