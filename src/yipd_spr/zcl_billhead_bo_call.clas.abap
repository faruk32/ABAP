CLASS zcl_billhead_bo_call DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_BILLHEAD_BO_CALL IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_admid    TYPE zipd_fbill_hdr-adm_id,
          lv_patient  TYPE zipd_fbill_hdr-patient_id,
          lt_billhead TYPE TABLE OF zhims_i_zbill_head_item,
          ls_billhead TYPE  zhims_i_zbill_head_item.


*    key PatientId,
*    key IpdBill,
*    key ItmNo,
    SELECT SINGLE * FROM zhims_i_zipd_fbill_hdr
    WHERE AdmId = @lv_admid
    AND PatientId = @lv_patient
    INTO @DATA(ls_bill_hdr).
    SELECT * FROM zhims_i_zipd_spr_item
        WHERE AdmId = @lv_admid
    AND PatientId = @lv_patient
    INTO TABLE @DATA(lt_spr_items).


    IF lt_spr_items IS NOT INITIAL.
      IF ls_bill_hdr IS NOT INITIAL.
        LOOP AT lt_spr_items INTO DATA(ls_spr_items).
            ls_billhead-BillHead = ls_spr_items-Sarvpackage.
            ls_billhead-ItmNo = ls_spr_items-Sarvpackage.
            ls_billhead-Amount = ls_spr_items-Amt.
            ls_billhead-Cuky = ls_spr_items-Sarvpackage.
        ENDLOOP.

        MODIFY ENTITIES OF zhims_i_zipd_fbill_hdr
        ENTITY zhims_i_zipd_fbill_hdr
        CREATE BY \_zbill_head FIELDS ( BillHead ) WITH
        VALUE #( (
          IpdBill = ls_bill_hdr-IpdBill
*                    %key =

        ) )
        MAPPED DATA(mapped)
        REPORTED DATA(reported)
        FAILED DATA(failed).
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
