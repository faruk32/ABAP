CLASS zcl_ipdbill_delete DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_IPDBILL_DELETE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    " Admission
    SELECT * FROM zipd_adm
    INTO TABLE @DATA(lt_ipd_adm).
    DELETE zipd_adm FROM TABLE @lt_ipd_adm.
    " Bed
    SELECT * FROM zipd_bed
    INTO TABLE @DATA(lt_ipd_bed).
    DELETE zipd_bed FROM TABLE @lt_ipd_bed.
    " Bed Item
    SELECT * FROM zipd_bed_item
    INTO TABLE @DATA(lt_ipd_bed_item).
    DELETE zipd_bed_item FROM TABLE @lt_ipd_bed_item.
    " Doctor
    SELECT * FROM zipd_doctor
    INTO TABLE @DATA(lt_ipd_doc).
    DELETE zipd_doctor FROM TABLE @lt_ipd_doc.
    " Doctor Item
    SELECT * FROM zipd_doc_item
    INTO TABLE @DATA(lt_ipd_doc_item).
    DELETE zipd_doc_item FROM TABLE @lt_ipd_doc_item.
    " Spr item
    SELECT * FROM zipd_spr_item
    INTO TABLE @DATA(lt_ipd_spr_item).
    DELETE zipd_spr_item FROM TABLE @lt_ipd_spr_item.
    " Spr
    SELECT * FROM zipd_spr
    INTO TABLE @DATA(lt_ipd_spr).
    DELETE zipd_spr FROM TABLE @lt_ipd_spr.
    " IPD Surgery Hdr
    SELECT * FROM zipd_surg_hdr
    INTO TABLE @DATA(lt_ipd_surg_hdr).
    DELETE zipd_surg_hdr FROM TABLE @lt_ipd_surg_hdr.
    " Surgery Drug
    SELECT * FROM zipd_surg_drug_i
    INTO TABLE @DATA(lt_ipd_surg_drug).
    DELETE zipd_surg_drug_i FROM TABLE @lt_ipd_surg_drug.
    " Surg Material
    SELECT * FROM zipd_surg_mate_i
    INTO TABLE @DATA(lt_ipd_surg_mate).
    DELETE zipd_surg_mate_i FROM TABLE @lt_ipd_surg_mate.
    "Surgery role
    SELECT * FROM zipd_surg_role_i
    INTO TABLE @DATA(lt_ipd_surg_role).
    DELETE zipd_surg_role_i FROM TABLE @lt_ipd_surg_role.
    "Surgery Pro
    SELECT * FROM zipd_surg_pro_i
    INTO TABLE @DATA(lt_ipd_surg_pro).
    DELETE zipd_surg_pro_i FROM TABLE @lt_ipd_surg_pro.
    "Admission Package
    SELECT * FROM zipd_adm_pack_hd
    INTO TABLE @DATA(lt_ipd_adm_pack_hd).
    DELETE zipd_adm_pack_hd FROM TABLE @lt_ipd_adm_pack_hd.
    "Admission Package Dt
    SELECT * FROM zipd_adm_pack_dt
    INTO TABLE @DATA(lt_ipd_adm_pack_dt).
    DELETE zipd_adm_pack_dt FROM TABLE @lt_ipd_adm_pack_dt.
    "Admission Bill Sub Head
    SELECT * FROM zipd_adm_bill_sh
    INTO TABLE @DATA(lt_zipd_adm_bill_sh).
    DELETE zipd_adm_bill_sh FROM TABLE @lt_zipd_adm_bill_sh.
    "Admission Service
    SELECT * FROM zipd_adm_pck_srv
    INTO TABLE @DATA(lt_zipd_adm_pck_srv).
    DELETE zipd_adm_pck_srv FROM TABLE @lt_zipd_adm_pck_srv.
    " Discharge
    SELECT * FROM zipd_discharge
    INTO TABLE @DATA(lt_zipd_discharge).
    DELETE zipd_discharge FROM TABLE @lt_zipd_discharge.
    " Discharge Ward
    SELECT * FROM zipd_disward
    INTO TABLE @DATA(lt_zipd_disward).
    DELETE zipd_disward FROM TABLE @lt_zipd_disward.
    " Discharge CTVS
    SELECT * FROM zipd_disch_ctvs
    INTO TABLE @DATA(lt_zipd_disch_ctvs).
    DELETE zipd_disch_ctvs FROM TABLE @lt_zipd_disch_ctvs.
    " Discharge Summ
    SELECT * FROM zipd_discha_summ
    INTO TABLE @DATA(lt_zipd_discha_summ).
    DELETE zipd_discha_summ FROM TABLE @lt_zipd_discha_summ.
    " IPD Receipt
    SELECT * FROM zipd_rcpt_hd
    INTO TABLE @DATA(lt_zipd_rcpt).
    DELETE zipd_rcpt_hd FROM TABLE @lt_zipd_rcpt.
    " IPD Receipt Item
    SELECT * FROM zipd_rcpt_item
    INTO TABLE @DATA(lt_zipd_rcpt_item).
    DELETE zipd_rcpt_item FROM TABLE @lt_zipd_rcpt_item.
    " IPD Refund
    SELECT * FROM zipd_rfnd
    INTO TABLE @DATA(lt_zipd_rfnd).
    DELETE zipd_rfnd FROM TABLE @lt_zipd_rfnd.

    " IPD Patient Bill
    SELECT * FROM zipd_fbill_hdr
    INTO TABLE @DATA(lt_zipd_fbill_hdr).
    DELETE zipd_fbill_hdr FROM TABLE @lt_zipd_fbill_hdr.
    " Bill Head
    SELECT * FROM zbill_head_item
    INTO TABLE @DATA(lt_zbill_head_item).
    DELETE zbill_head_item FROM TABLE @lt_zbill_head_item.
    " Bill Bed
    SELECT * FROM zpatbh_bed
    INTO TABLE @DATA(lt_zpatbh_bed).
    DELETE zpatbh_bed FROM TABLE @lt_zpatbh_bed.
    " Bill Doc
    SELECT * FROM zpatbh_doc
    INTO TABLE @DATA(lt_zpatbh_doc).
    DELETE zpatbh_doc FROM TABLE @lt_zpatbh_doc.
    " Bill SPR
    SELECT * FROM zpatbh_spr
    INTO TABLE @DATA(lt_zpatbh_spr).
    DELETE zpatbh_spr FROM TABLE @lt_zpatbh_spr.
    " Bill pharma
    SELECT * FROM zpatbh_pharma
    INTO TABLE @DATA(lt_zpatbh_pharma).
    DELETE zpatbh_pharma FROM TABLE @lt_zpatbh_pharma.
    " Bill pharma rfnd
    SELECT * FROM zpatbh_pharrfnd
    INTO TABLE @DATA(lt_zpatbh_pharrfnd).
    DELETE zpatbh_pharrfnd FROM TABLE @lt_zpatbh_pharrfnd.
    " Bill Surgery
    SELECT * FROM zpatbh_ot
    INTO TABLE @DATA(lt_zpatbh_ot).
    DELETE zpatbh_ot FROM TABLE @lt_zpatbh_ot.
    " Bill Exclude
    SELECT * FROM zpatbh_exclude
    INTO TABLE @DATA(lt_zpatbh_exclude).
    DELETE zpatbh_exclude FROM TABLE @lt_zpatbh_exclude.
    " Pharmacy
    DATA(lv_status) = |IPD PATIEN|.
    SELECT * FROM zpharmacy_bill WHERE customer_status = @lv_status
    INTO TABLE @DATA(lt_zpharmacy_bill).
    DELETE zpharmacy_bill FROM TABLE @lt_zpharmacy_bill.
    " Pharmacy Drug
    IF lt_zpharmacy_bill IS NOT INITIAL.
      SELECT * FROM zphr_drug_itm FOR ALL ENTRIES IN @lt_zpharmacy_bill
      WHERE zphar_bill_no = @lt_zpharmacy_bill-zphar_bill_no
      INTO TABLE @DATA(lt_zphr_drug_itm).
      DELETE zphr_drug_itm FROM TABLE @lt_zphr_drug_itm.
    ENDIF.
    " Pharmacy Refund
    lv_status = |IPD PATIEN|.
    SELECT * FROM zphar_rfnd WHERE zcust_status = @lv_status
    INTO TABLE @DATA(lt_zphar_rfnd).
    DELETE zphar_rfnd FROM TABLE @lt_zphar_rfnd.
    " Pharmacy Refund Drug
    IF lt_zphar_rfnd IS NOT INITIAL.
      SELECT * FROM zphar_rfnd_item FOR ALL ENTRIES IN @lt_zphar_rfnd
      WHERE zrfnd_bill_no = @lt_zphar_rfnd-zrfnd_bill_no
      INTO TABLE @DATA(lt_zphar_rfnd_item).
      DELETE zphar_rfnd_item FROM TABLE @lt_zphar_rfnd_item.
    ENDIF.
    SELECT * FROM zyipd_postbil_hd
    INTO TABLE @DATA(lt_zyipd_postbil_hd).
    DELETE zyipd_postbil_hd FROM TABLE @lt_zyipd_postbil_hd.


    COMMIT WORK.
    out->write( |Done...| ).

  ENDMETHOD.
ENDCLASS.
