CLASS zcl_adjust_bed_ratetype DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    METHODS adjust_bed_ratetype
      IMPORTING ls_bed_item_new TYPE zipd_bed_item.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ADJUST_BED_RATETYPE IMPLEMENTATION.


  METHOD adjust_bed_ratetype.

    DATA(lv_patient) = ls_bed_item_new-patient_id.
    DATA(lv_admid) = ls_bed_item_new-adm_id.

    SELECT SINGLE * FROM zipd_bed_item
    WHERE adm_id = @lv_admid
    AND patient_id = @lv_patient
    INTO @DATA(ls_bed_item_old).

    SELECT SINGLE * FROM zipd_adm
    WHERE adm_id = @lv_admid
    AND patient_id = @lv_patient
    INTO @DATA(ls_admission).

    DATA(lv_bed_ratetyp_old) = ls_bed_item_old-chgbl_rate_typ.
    DATA(lv_bed_ratetyp_new) = ls_bed_item_new-chgbl_rate_typ.

  TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone(  ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
