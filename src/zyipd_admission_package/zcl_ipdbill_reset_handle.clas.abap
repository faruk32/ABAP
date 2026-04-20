CLASS zcl_ipdbill_reset_handle DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: tt_zpatbh_bed      TYPE TABLE OF zpatbh_bed.
    TYPES: tt_zpatbh_doc      TYPE TABLE OF zpatbh_doc.
    TYPES: tt_zpatbh_spr      TYPE TABLE OF zpatbh_spr.
    TYPES: tt_zpatbh_pharma   TYPE TABLE OF zpatbh_pharma.
    TYPES: tt_zpatbh_pharrfnd TYPE TABLE OF zpatbh_pharrfnd.
    TYPES: tt_zpatbh_ot       TYPE TABLE OF zpatbh_ot.
    TYPES: tt_zpatbh_exclude  TYPE TABLE OF zpatbh_exclude.
    TYPES: tt_zbill_head_item TYPE TABLE OF zbill_head_item.
    CLASS-METHODS: reset_data
      IMPORTING
        is_admission       TYPE zipd_adm
      EXPORTING
        et_zpatbh_bed      TYPE tt_zpatbh_bed
        et_zpatbh_doc      TYPE tt_zpatbh_doc
        et_zpatbh_spr      TYPE tt_zpatbh_spr
        et_zpatbh_pharma   TYPE tt_zpatbh_pharma
        et_zpatbh_pharrfnd TYPE tt_zpatbh_pharrfnd
        et_zpatbh_ot       TYPE tt_zpatbh_ot
        et_zbill_head_item TYPE tt_zbill_head_item
        es_ipd_bill_header TYPE zipd_fbill_hdr.
    CLASS-METHODS: get_billhead_data
      IMPORTING
        is_admission       TYPE zipd_adm OPTIONAL
        it_zpatbh_bed      TYPE tt_zpatbh_bed
        it_zpatbh_doc      TYPE tt_zpatbh_doc
        it_zpatbh_spr      TYPE tt_zpatbh_spr
        it_zpatbh_pharma   TYPE tt_zpatbh_pharma
        it_zpatbh_pharrfnd TYPE tt_zpatbh_pharrfnd
        it_zpatbh_ot       TYPE tt_zpatbh_ot
      EXPORTING
        et_zbill_head_item TYPE tt_zbill_head_item
        es_ipd_bill_header TYPE zipd_fbill_hdr.
    .
    CLASS-METHODS: get_old_data
      IMPORTING
        is_admission       TYPE zipd_adm
      EXPORTING
        et_zpatbh_bed      TYPE tt_zpatbh_bed
        et_zpatbh_doc      TYPE tt_zpatbh_doc
        et_zpatbh_spr      TYPE tt_zpatbh_spr
        et_zpatbh_pharma   TYPE tt_zpatbh_pharma
        et_zpatbh_pharrfnd TYPE tt_zpatbh_pharrfnd
        et_zpatbh_ot       TYPE tt_zpatbh_ot
        et_zpatbh_exclude  TYPE tt_zpatbh_exclude
        et_zbill_head_item TYPE tt_zbill_head_item
      .
    CLASS-METHODS: get_amount_from_billhead
      IMPORTING
        is_admission       TYPE zipd_adm
        it_zbill_head_item TYPE tt_zbill_head_item
      EXPORTING
        ls_ipd_bill_header TYPE zipd_fbill_hdr .
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.
    CONSTANTS: lc_currency TYPE c LENGTH 3 VALUE 'INR'.

ENDCLASS.



CLASS ZCL_IPDBILL_RESET_HANDLE IMPLEMENTATION.


  METHOD get_amount_from_billhead.
    DATA: lv_gross_amount             TYPE zamount,
          lv_gross_befr_rfnd          TYPE zamount,
          lv_net_amount               TYPE zamount,
          lv_net_amount_aftr_discount TYPE zamount,
          lv_payable_amount           TYPE zamount,
          lv_discount_amount          TYPE zamount,
          lv_refund_amount            TYPE zamount.
    DATA(lv_pharmacy_refund_head) = 'PHARMACY REFUND' .
    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id = @is_admission-adm_id
    AND patient_id = @is_admission-patient_id
    INTO @ls_ipd_bill_header.
    LOOP AT it_zbill_head_item INTO DATA(ls_bill_head_item).
      lv_gross_befr_rfnd += ls_bill_head_item-net_amount.
      IF ls_bill_head_item-bill_head = lv_pharmacy_refund_head.
        lv_discount_amount -= ls_bill_head_item-discount_rs.
      ELSE.
        lv_gross_amount += ls_bill_head_item-net_amount.
        lv_discount_amount += ls_bill_head_item-discount_rs.
      ENDIF.
    ENDLOOP.
    lv_net_amount = lv_gross_amount.
    lv_net_amount_aftr_discount = lv_net_amount - lv_discount_amount.
    ls_ipd_bill_header-gross_amount = lv_gross_amount.
    ls_ipd_bill_header-befr_gross_amount = lv_gross_befr_rfnd.
    ls_ipd_bill_header-package_amount = 0.
    ls_ipd_bill_header-zdisc_amt = lv_discount_amount.
    ls_ipd_bill_header-znet_amt = lv_net_amount.
    ls_ipd_bill_header-afterd_net_amount = lv_net_amount_aftr_discount.
    ls_ipd_bill_header-amount = lv_net_amount_aftr_discount.
  ENDMETHOD.


  METHOD get_billhead_data.
    SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @is_admission-adm_id INTO @DATA(ls_billhdr).
    DATA(lv_ipdbill) = ls_billhdr-ipd_bill.
    DATA ls_billhead_item TYPE zbill_head_item.
    DATA(lv_payer) = is_admission-payer.
    DATA(lv_payeruhid) = is_admission-payerid.
*    data lv_billhead TYPE zbill_head_item
    """"Bed
    LOOP AT it_zpatbh_bed INTO DATA(ls_zpatbh_bed).
      ls_billhead_item-ipd_bill     = lv_ipdbill.
      ls_billhead_item-patient_id   = is_admission-patient_id.
      ls_billhead_item-bill_head    = ls_zpatbh_bed-billhead.
      ls_billhead_item-bill_subhead = ls_zpatbh_bed-subbillhead.
      ls_billhead_item-amount       = ls_zpatbh_bed-amount.
      ls_billhead_item-net_amount   = ls_zpatbh_bed-amount.
      ls_billhead_item-cuky         = lc_currency.
      COLLECT ls_billhead_item INTO et_zbill_head_item.
      CLEAR: ls_billhead_item.
    ENDLOOP.
    LOOP AT it_zpatbh_doc INTO DATA(ls_zpatbh_doc).
      ls_billhead_item-ipd_bill     = lv_ipdbill.
      ls_billhead_item-patient_id   = is_admission-patient_id.
      ls_billhead_item-bill_head    = ls_zpatbh_doc-billhead.
      ls_billhead_item-bill_subhead = ls_zpatbh_doc-subbillhead.
      ls_billhead_item-amount       = ls_zpatbh_doc-rate.
      ls_billhead_item-net_amount   = ls_zpatbh_doc-rate.
      ls_billhead_item-cuky         = lc_currency.
      COLLECT ls_billhead_item INTO et_zbill_head_item.
      CLEAR: ls_billhead_item.
    ENDLOOP.
    LOOP AT it_zpatbh_spr INTO DATA(ls_zpatbh_spr).
      ls_billhead_item-ipd_bill     = lv_ipdbill.
      ls_billhead_item-patient_id   = is_admission-patient_id.
      ls_billhead_item-bill_head    = ls_zpatbh_spr-billhead.
      ls_billhead_item-bill_subhead = ls_zpatbh_spr-subbillhead.
      ls_billhead_item-amount       = ls_zpatbh_spr-rate.
      ls_billhead_item-net_amount   = ls_zpatbh_spr-rate.
      ls_billhead_item-cuky         = lc_currency.
      COLLECT ls_billhead_item INTO et_zbill_head_item.
      CLEAR: ls_billhead_item.
    ENDLOOP.
    LOOP AT it_zpatbh_pharma INTO DATA(ls_zpatbh_pharma).
      ls_billhead_item-ipd_bill     = lv_ipdbill.
      ls_billhead_item-patient_id   = is_admission-patient_id.
      ls_billhead_item-bill_head    = ls_zpatbh_pharma-billhead.
      ls_billhead_item-bill_subhead = ls_zpatbh_pharma-subbillhead.
      ls_billhead_item-amount       = ls_zpatbh_pharma-amount.
      ls_billhead_item-net_amount   = ls_zpatbh_pharma-amount.
      ls_billhead_item-cuky         = lc_currency.
      COLLECT ls_billhead_item INTO et_zbill_head_item.
      CLEAR: ls_billhead_item.
    ENDLOOP.
    LOOP AT it_zpatbh_pharrfnd INTO DATA(ls_zpatbh_pharrfnd).
      ls_billhead_item-ipd_bill     = lv_ipdbill.
      ls_billhead_item-patient_id   = is_admission-patient_id.
      ls_billhead_item-bill_head    = ls_zpatbh_pharrfnd-billhead.
      ls_billhead_item-bill_subhead = ls_zpatbh_pharrfnd-subbillhead.
      ls_billhead_item-amount       = ls_zpatbh_pharrfnd-amount.
      ls_billhead_item-net_amount   = ls_zpatbh_pharrfnd-amount.
      ls_billhead_item-cuky         = lc_currency.
      COLLECT ls_billhead_item INTO et_zbill_head_item.
      CLEAR: ls_billhead_item.
    ENDLOOP.
    LOOP AT it_zpatbh_ot INTO DATA(ls_zpatbh_ot).
      ls_billhead_item-ipd_bill     = lv_ipdbill.
      ls_billhead_item-patient_id   = is_admission-patient_id.
      ls_billhead_item-bill_head    = ls_zpatbh_ot-billhead.
      ls_billhead_item-bill_subhead = ls_zpatbh_ot-subbillhead.
      ls_billhead_item-amount       = ls_zpatbh_ot-amount.
      ls_billhead_item-net_amount   = ls_zpatbh_ot-amount.
      ls_billhead_item-cuky         = lc_currency.
      COLLECT ls_billhead_item INTO et_zbill_head_item.
      CLEAR: ls_billhead_item.
    ENDLOOP.
*    DATA lv_item TYPE zbill_head_item-itm_no.
    DATA lv_item_i TYPE i.
    lv_item_i = 1.
    LOOP AT et_zbill_head_item ASSIGNING FIELD-SYMBOL(<fs_zbill_head_item>).
      <fs_zbill_head_item>-itm_no = CONV #( lv_item_i ).
      SELECT SINGLE * FROM zbillhead_disc
      WHERE billhead = @<fs_zbill_head_item>-bill_head
      AND subbillhead = @<fs_zbill_head_item>-bill_subhead
      AND payer = @lv_payer
      AND payeruhid = @lv_payeruhid
      INTO @DATA(ls_billhead_discount).
      <fs_zbill_head_item>-discount_per = ls_billhead_discount-discount.
      <fs_zbill_head_item>-discount_rs = <fs_zbill_head_item>-amount * ( ls_billhead_discount-discount / 100 ).
      <fs_zbill_head_item>-net_amount = <fs_zbill_head_item>-amount - <fs_zbill_head_item>-discount_rs.
      lv_item_i += 1.
    ENDLOOP.
    get_amount_from_billhead(
    EXPORTING
    is_admission = is_admission
    it_zbill_head_item = et_zbill_head_item
    IMPORTING
    ls_ipd_bill_header = es_ipd_bill_header
     ).

  ENDMETHOD.


  METHOD get_old_data.
    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE patient_id = @is_admission-patient_id
    AND adm_id = @is_admission-adm_id
    INTO @DATA(ls_ipd_bill).
    " Bed
    SELECT * FROM zpatbh_bed WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_bed.
    " Doctor
    SELECT * FROM zpatbh_doc WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_doc.
    " SPR
    SELECT * FROM zpatbh_spr WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_spr.
    " Pharmacy
    SELECT * FROM zpatbh_pharma WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_pharma.
    " Pharmacy Refund
    SELECT * FROM zpatbh_pharrfnd WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_pharrfnd.
    " OT
    SELECT * FROM zpatbh_ot WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_ot.
    " Bill Head
    SELECT * FROM zbill_head_item WHERE ipd_bill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zbill_head_item.
    " Excluded I tem
    SELECT * FROM zpatbh_exclude WHERE ipdbill = @ls_ipd_bill-ipd_bill
    INTO TABLE @et_zpatbh_exclude.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.


  METHOD reset_data.
*  fetch all data from Bed, doc, spr, pharmacy, pharmacy refund, ot
*  Bed: ZIPD_BED_ITEM,
*  Doc: ZIPD_DOC_ITEM,
*  Spr: ZIPD_SPR_ITEM,
*  Pharmacy: ZHIMS_I_IPD_PHAR_DRUG,
*  Pharmacy Rfnd: Zphar_rfnd_item,
*  OT: zipd_surg_hdr, zipd_surg_drug_i, zipd_surg_mate_i

    DATA : es_zpatbh_bed      TYPE zpatbh_bed,
           es_zpatbh_doc      TYPE zpatbh_doc,
           es_zpatbh_spr      TYPE zpatbh_spr,
           es_zpatbh_pharma   TYPE zpatbh_pharma,
           es_zpatbh_pharrfnd TYPE zpatbh_pharrfnd,
           es_zpatbh_ot       TYPE zpatbh_ot,
           es_zbill_head_item TYPE zbill_head_item.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(today).

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id       = @is_admission-adm_id
    AND  patient_id    = @is_admission-patient_id
    INTO @DATA(ls_ipd_bill).
    DATA(lv_patient)   = is_admission-patient_id.
    DATA(lv_admid)     = is_admission-adm_id.
    DATA(lv_ipdbill)   =  ls_ipd_bill-ipd_bill.
    DATA(lv_payer_cat) = is_admission-payer.
    DATA(lv_payerid)   = is_admission-payerid.
    DATA(lv_payername) = is_admission-payeruhid.

    SELECT * FROM zipd_bed_item WHERE patient_id = @lv_patient
    AND adm_id = @lv_admid INTO TABLE @DATA(lt_bed). "**************************Bed***************************
    SELECT COUNT( sl_no ) FROM zipd_bed_item WHERE patient_id = @lv_patient
    AND adm_id = @lv_admid INTO @DATA(lv_bed_count).
    SELECT SINGLE * FROM zipd_bed_item WHERE patient_id = @lv_patient
    AND adm_id = @lv_admid
    AND sl_no = (  SELECT MAX( sl_no ) FROM zipd_bed_item
    WHERE  patient_id = @lv_patient AND adm_id = @lv_admid )
    INTO  @DATA(ls_last_bed).
    IF lv_bed_count GE 2.

      DATA(ls_bed_item) = ls_last_bed.
      ls_bed_item-sl_no = lv_bed_count + 1.
      ls_bed_item-presentbed = ls_last_bed-changablebed.
      ls_bed_item-presentbedid = ls_last_bed-changablebedid.
      ls_bed_item-changablebed = ''.
      ls_bed_item-changablebedid = ''.
      ls_bed_item-fromdt = ls_last_bed-todt.
      ls_bed_item-todt = today.
      IF lv_payer_cat  IS NOT INITIAL.
        SELECT SINGLE * FROM zi_payer_bed_item
       WHERE bedid = @ls_bed_item-presentbedid
       AND payer = @lv_payer_cat
       AND uhid = @lv_payerid
       INTO @DATA(ls_ratestruct).
      ENDIF.
      IF ls_ratestruct IS INITIAL.
        SELECT SINGLE * FROM zi_payer_bed_item
       WHERE bedid = @ls_bed_item-presentbedid
       AND payer = @lv_payer_cat
       AND uhid IS INITIAL
       INTO @ls_ratestruct.
      ENDIF.
      ls_bed_item-charge = ls_ratestruct-Rate.
      ls_bed_item-noofdays = today - ls_bed_item-fromdt.
      IF ls_bed_item-noofdays IS INITIAL.
        ls_bed_item-noofdays = 1.
      ENDIF.
      ls_bed_item-rate = ls_ratestruct-Rate * ls_bed_item-noofdays.
      APPEND ls_bed_item TO lt_bed.
      CLEAR: ls_bed_item.
      DELETE lt_bed WHERE sl_no = '3301'.
    ELSE.
      ls_bed_item = ls_last_bed.
      ls_bed_item-sl_no = lv_bed_count + 1.
      ls_bed_item-presentbed = ls_last_bed-changablebed.
      ls_bed_item-presentbedid = ls_last_bed-changablebedid.
      ls_bed_item-changablebed = ''.
      ls_bed_item-changablebedid = ''.
      ls_bed_item-fromdt = ls_last_bed-todt.
      ls_bed_item-todt = today.
      IF lv_payer_cat  IS NOT INITIAL.
        SELECT SINGLE * FROM zi_payer_bed_item
       WHERE bedid = @ls_bed_item-presentbedid
       AND payer = @lv_payer_cat
       AND uhid = @lv_payerid
       INTO @ls_ratestruct.
      ENDIF.
      IF ls_ratestruct IS INITIAL.
        SELECT SINGLE * FROM zi_payer_bed_item
       WHERE bedid = @ls_bed_item-presentbedid
       AND payer = @lv_payer_cat
       AND uhid IS INITIAL
       INTO @ls_ratestruct.
      ENDIF.
      ls_bed_item-charge = ls_ratestruct-Rate.
      ls_bed_item-noofdays = today - ls_bed_item-fromdt.
      IF ls_bed_item-noofdays IS INITIAL.
        ls_bed_item-noofdays = 1.
      ENDIF.
      ls_bed_item-rate = ls_ratestruct-Rate * ls_bed_item-noofdays.

      CLEAR: lt_bed[].
      APPEND ls_bed_item TO lt_bed.
      CLEAR: ls_bed_item.

    ENDIF.
    SELECT * FROM zipd_doc_item WHERE patient_id = @lv_patient
    AND adm_id = @lv_admid INTO TABLE @DATA(lt_doc). "**************************Doctor************************

    SELECT * FROM zipd_spr_item WHERE patientid = @lv_patient
    AND adm_id = @lv_admid INTO TABLE @DATA(lt_spr). "**************************Service Package Request*******************

    SELECT * FROM zhims_i_ipd_phar_drug WHERE zpatientid = @lv_patient
    AND admid = @lv_admid AND stlocation = 'KLIP' INTO TABLE @DATA(lt_pharma). "Pharmacy**************

    SELECT * FROM zphar_rfnd_item WHERE zpatient_id = @lv_admid
      INTO TABLE @DATA(lt_pharrfnd). "****************************************Pharmacy Refund*****************

    SELECT * FROM zipd_surg_drug_i WHERE admid = @lv_admid AND patientid = @lv_patient
         INTO TABLE @DATA(lt_surgdrug). "*************************************Surgery Drug*****************

    SELECT * FROM zipd_surg_mate_i WHERE admid = @lv_admid AND patientid = @lv_patient
    INTO TABLE @DATA(lt_surgmaterial). "**************************************Surgery Material*****************

*    SELECT * FROM zipd_surg_role_i WHERE admid = @lv_admid AND patientid = @lv_patient
*    INTO TABLE @DATA(lt_surgrole). "*******************************************Surgery Role*****************
    "***************************Surgery Header******************************
    "For Bed
    DATA(lv_bed_billhead) = 'BED CHARGES'.
    SELECT SINGLE * FROM zbillhead_disc
    WHERE billhead = @lv_bed_billhead
    AND payer = @lv_payer_cat
    AND payeruhid = @lv_payerid
     INTO @DATA(ls_billhead_discount).
    " Bed
    LOOP AT lt_bed INTO DATA(ls_bed).
      es_zpatbh_bed-patientid        = lv_patient        .
      es_zpatbh_bed-ipdbill          = lv_ipdbill        .
      es_zpatbh_bed-itmno            = ls_bed-sl_no        .
      es_zpatbh_bed-currentdate      = ls_bed-fromdt    .
      es_zpatbh_bed-matnr            = ls_bed-presentbedid        .

      es_zpatbh_bed-admid            = lv_admid        .
      es_zpatbh_bed-admissiondate    = is_admission-eff_date        .
      es_zpatbh_bed-matdesc          = ls_bed-presentbed        .
      es_zpatbh_bed-billhead         = lv_bed_billhead.
      es_zpatbh_bed-subbillhead      = lv_bed_billhead        .
      es_zpatbh_bed-discount         = ls_billhead_discount-discount        .
      es_zpatbh_bed-payercat         = lv_payer_cat        .
      es_zpatbh_bed-payeruhid        = lv_payerid       .
      es_zpatbh_bed-payername        = lv_payername        .
      es_zpatbh_bed-todt             = ls_bed-todt        .
      es_zpatbh_bed-efftime          = ls_bed-eff_time    .
      es_zpatbh_bed-noofdays         = ls_bed-noofdays        .
      es_zpatbh_bed-cukyfield        = lc_currency       .
      es_zpatbh_bed-rate             = ls_bed-charge        .
*      DATA(lv_charge) = CONV zamount( ls_bed-rate - ( ls_bed-rate *  ls_billhead_discount-discount / 100 ) ).
      DATA(lv_charge)                = ls_bed-rate .
      es_zpatbh_bed-amount           = ls_bed-charge * ls_bed-noofdays.
      APPEND es_zpatbh_bed TO et_zpatbh_bed   .
      CLEAR: es_zpatbh_bed.
    ENDLOOP.
    " Doctor
    DATA(lv_doc_billhead) = 'DOCTOR FEES'.
    LOOP AT lt_doc INTO DATA(ls_doc).
      es_zpatbh_doc-patientid        = lv_patient        .
      es_zpatbh_doc-ipdbill          = lv_ipdbill        .
      es_zpatbh_doc-admid            = lv_admid        .
      es_zpatbh_doc-admissiondate    = is_admission-eff_date .
      es_zpatbh_doc-payercat         = lv_payer_cat        .
      es_zpatbh_doc-payeruhid        = lv_payerid       .
      es_zpatbh_doc-payername        = lv_payername        .
      es_zpatbh_doc-cukyfield        = lc_currency        .
      es_zpatbh_doc-itmno            = ls_doc-itemno        .
      es_zpatbh_doc-currentdate      = ls_doc-vdate    .
      es_zpatbh_doc-matnr            = ls_doc-doc_visit_id.
      es_zpatbh_doc-matdesc          = ls_doc-doc_name.
      es_zpatbh_doc-rate             = ls_doc-charge.
      es_zpatbh_doc-billhead         = lv_doc_billhead.
      es_zpatbh_doc-subbillhead      = lv_doc_billhead.

      APPEND es_zpatbh_doc TO et_zpatbh_doc.
      CLEAR: es_zpatbh_doc.
    ENDLOOP.
    " SPR
    DATA(lv_SPR_billhead) = ''.
    LOOP AT lt_spr INTO DATA(ls_spr).
      SELECT SINGLE * FROM zfinalbillhead
      WHERE mtart = @ls_spr-matgrp
      INTO @DATA(ls_billhead).
      SELECT SINGLE * FROM zbillhead_disc
      WHERE billhead = @ls_billhead-billhead
      AND subbillhead = @ls_billhead-subbillhead
      AND payer = @lv_payer_cat
      AND payeruhid = @lv_payerid
       INTO @ls_billhead_discount.
      es_zpatbh_spr-patientid        = lv_patient        .
      es_zpatbh_spr-ipdbill          = lv_ipdbill        .
      es_zpatbh_spr-admid            = lv_admid        .
      es_zpatbh_spr-admissiondate    = is_admission-eff_date .
      es_zpatbh_spr-payercat         = lv_payer_cat        .
      es_zpatbh_spr-payeruhid        = lv_payerid       .
      es_zpatbh_spr-payername        = lv_payername        .
      es_zpatbh_spr-cukyfield        = lc_currency        .
      es_zpatbh_spr-itmno            = ls_spr-slno        .
      es_zpatbh_spr-currentdate      = ls_spr-zdate    .
      es_zpatbh_spr-discount         = ls_billhead_discount-discount.
      es_zpatbh_spr-matnr            = ls_spr-matnr.
      es_zpatbh_spr-matgrp           = ls_spr-matgrp.
      es_zpatbh_spr-matdesc          = ls_spr-sarvpackage.
      es_zpatbh_spr-rate             = ls_spr-charge.
      es_zpatbh_spr-billhead         = ls_billhead-billhead.
      es_zpatbh_spr-subbillhead      = ls_billhead-subbillhead.

      APPEND es_zpatbh_spr TO et_zpatbh_spr.
      CLEAR: es_zpatbh_spr.
    ENDLOOP.
    " Pharmacy

    LOOP AT lt_pharma INTO DATA(ls_pharma).
      DATA(lv_billhead_pharma) = 'PHARMACY'.
      SELECT SINGLE * FROM zbillhead_disc
      WHERE billhead = @lv_billhead_pharma
      AND payer = @lv_payer_cat
      AND payeruhid = @lv_payerid
       INTO @ls_billhead_discount.
      SELECT SINGLE * FROM zpharmacy_bill WHERE zphar_bill_no = @ls_pharma-ZpharBillNo
      INTO @DATA(ls_pharmacy_bill).
      es_zpatbh_pharma-patientid        = lv_patient.
      es_zpatbh_pharma-ipdbill          = lv_ipdbill.
      es_zpatbh_pharma-admid            = lv_admid.
      es_zpatbh_pharma-admissiondate    = is_admission-eff_date.
      es_zpatbh_pharrfnd-currentdate    = ls_pharmacy_bill-zdate.
      es_zpatbh_pharma-payercat         = lv_payer_cat.
      es_zpatbh_pharma-payeruhid        = lv_payerid.
      es_zpatbh_pharma-payername        = lv_payername.
      es_zpatbh_pharma-cukyfield        = lc_currency.
      es_zpatbh_pharma-itmno            = ls_pharma-ItmNo.
      es_zpatbh_pharma-matnr            = ls_pharma-DrugBatch.
      es_zpatbh_pharma-matdesc          = ls_pharma-Drugdes.
      es_zpatbh_pharma-rate             = ls_pharma-Zrate.
      es_zpatbh_pharma-amount           = ls_pharma-Zrate * ls_pharma-zqty .
      es_zpatbh_pharma-discount         = ls_billhead_discount-discount.
      es_zpatbh_pharma-billhead         = lv_billhead_pharma.
      es_zpatbh_pharma-subbillhead      = lv_billhead_pharma.

      APPEND es_zpatbh_pharma TO et_zpatbh_pharma.
      CLEAR: es_zpatbh_pharma.
    ENDLOOP.
    " Pharmacy Refund

    LOOP AT lt_pharrfnd INTO DATA(ls_pharrfnd).
      DATA(lv_billhead_pharrfnd) = 'PHARMACY REFUND'.
      SELECT SINGLE * FROM zbillhead_disc
      WHERE billhead = @lv_billhead_pharrfnd
      AND payer = @lv_payer_cat
      AND payeruhid = @lv_payerid
       INTO @ls_billhead_discount.
      SELECT SINGLE * FROM zphar_rfnd WHERE zrfnd_bill_no = @ls_pharrfnd-zrfnd_bill_no
      INTO @DATA(ls_pharrfnd_bill).
      es_zpatbh_pharrfnd-patientid        = lv_patient.
      es_zpatbh_pharrfnd-ipdbill          = lv_ipdbill.
      es_zpatbh_pharrfnd-admid            = lv_admid.
      es_zpatbh_pharrfnd-admissiondate    = is_admission-eff_date.
      es_zpatbh_pharrfnd-currentdate      = ls_pharrfnd_bill-zdate.
      es_zpatbh_pharrfnd-payercat         = lv_payer_cat.
      es_zpatbh_pharrfnd-payeruhid        = lv_payerid.
      es_zpatbh_pharrfnd-payername        = lv_payername.
      es_zpatbh_pharrfnd-cukyfield        = lc_currency.
      es_zpatbh_pharrfnd-itmno            = ls_pharrfnd-item_no.
      es_zpatbh_pharrfnd-matnr            = ls_pharrfnd-drug.
      es_zpatbh_pharrfnd-matdesc          = ls_pharrfnd-Drugdes.
      es_zpatbh_pharrfnd-rate             = ls_pharrfnd-Zrate.
      es_zpatbh_pharrfnd-amount           = ls_pharrfnd-Zrate * ls_pharrfnd-rfnd_qty .
      es_zpatbh_pharrfnd-discount         = ls_billhead_discount-discount.
      es_zpatbh_pharrfnd-billhead         = lv_billhead_pharrfnd.
      es_zpatbh_pharrfnd-subbillhead      = lv_billhead_pharrfnd.
      APPEND es_zpatbh_pharrfnd TO et_zpatbh_pharrfnd.
      CLEAR: es_zpatbh_pharrfnd.
    ENDLOOP.
    " OT Surgery Drug
    CLEAR: ls_billhead_discount.
    LOOP AT lt_surgdrug INTO DATA(ls_surgdrug).
      DATA(lv_billhead_ot) = 'OPERATION CHARGES'.
      DATA(lv_subbillhead_ot) = 'CON/DIS/MEDICINES'.
      SELECT SINGLE * FROM zbillhead_disc
      WHERE billhead = @ls_billhead-billhead
      AND subbillhead = @ls_billhead-subbillhead
      AND payer = @lv_payer_cat
      AND payeruhid = @lv_payerid
       INTO @ls_billhead_discount.
      es_zpatbh_ot-patientid        = lv_patient.
      es_zpatbh_ot-ipdbill          = lv_ipdbill.
      es_zpatbh_ot-admid            = lv_admid.
      es_zpatbh_ot-admissiondate    = is_admission-eff_date.
      es_zpatbh_ot-currentdate      = ls_surgdrug-sydate.
      es_zpatbh_ot-payercat         = lv_payer_cat.
      es_zpatbh_ot-payeruhid        = lv_payerid.
      es_zpatbh_ot-payername        = lv_payername.
      es_zpatbh_ot-cukyfield        = lc_currency.
      es_zpatbh_ot-itmno            = ls_surgdrug-itemno.
      es_zpatbh_ot-matnr            = ls_surgdrug-material.
      es_zpatbh_ot-matdesc          = ls_surgdrug-drug.
      es_zpatbh_ot-rate             = ls_surgdrug-rate.
      es_zpatbh_ot-amount           = es_zpatbh_ot-rate.
*      es_zpatbh_ot-discount         = ls_billhead_discount-discount.
      es_zpatbh_ot-billhead         = lv_billhead_ot.
      es_zpatbh_ot-subbillhead      = lv_subbillhead_ot.
      APPEND es_zpatbh_ot TO et_zpatbh_ot.
      CLEAR: es_zpatbh_ot.
    ENDLOOP.
    " OT Surgery Material

    LOOP AT lt_surgmaterial INTO DATA(ls_surgmaterial).
*      DATA(lv_billhead_pharrfnd) = 'PHARMACY REFUND'.
      SELECT SINGLE * FROM zfinalbillhead
      WHERE mtart = @ls_surgmaterial-matgrp
      INTO @DATA(ls_billhead_ot).
      SELECT SINGLE * FROM zbillhead_disc
      WHERE billhead = @ls_billhead_ot-billhead
      AND subbillhead = @ls_billhead_ot-subbillhead
      AND payer = @lv_payer_cat
      AND payeruhid = @lv_payerid
      INTO @ls_billhead_discount.
      es_zpatbh_ot-patientid        = lv_patient.
      es_zpatbh_ot-ipdbill          = lv_ipdbill.
      es_zpatbh_ot-admid            = lv_admid.
      es_zpatbh_ot-admissiondate    = is_admission-eff_date.
      es_zpatbh_ot-currentdate      = ls_surgmaterial-suredat.
      es_zpatbh_ot-payercat         = lv_payer_cat.
      es_zpatbh_ot-payeruhid        = lv_payerid.
      es_zpatbh_ot-payername        = lv_payername.
      es_zpatbh_ot-cukyfield        = lc_currency.
      es_zpatbh_ot-itmno            = ls_surgmaterial-itemno.
      es_zpatbh_ot-matnr            = ls_surgmaterial-matnr.
      es_zpatbh_ot-matgrp            = ls_surgmaterial-matgrp.
      es_zpatbh_ot-matdesc          = ls_surgmaterial-material.
      es_zpatbh_ot-rate             = ls_surgmaterial-rate.
      es_zpatbh_ot-amount           = es_zpatbh_ot-rate.
      es_zpatbh_ot-discount         = ls_billhead_discount-discount.
      es_zpatbh_ot-billhead         = ls_billhead_ot-billhead.
      es_zpatbh_ot-subbillhead      = ls_billhead_ot-subbillhead.
      APPEND es_zpatbh_ot TO et_zpatbh_ot.
      CLEAR: es_zpatbh_ot.
    ENDLOOP.
    " OT Surgery Header Surgeon Fees

    SELECT * FROM zipd_surg_hdr WHERE admid = @lv_admid AND patientid = @lv_patient
    INTO TABLE @DATA(lt_surghdr).
    LOOP AT lt_surghdr INTO DATA(ls_surghdr).
      DATA(lv_ot_billhead) = |OPERATION CHARGES|.
      DATA(lv_ot_subbillhead) = |SURGEON FEES|.
      es_zpatbh_ot-patientid        = lv_patient.
      es_zpatbh_ot-ipdbill          = lv_ipdbill.
      es_zpatbh_ot-admid            = lv_admid.
      es_zpatbh_ot-admissiondate    = is_admission-eff_date.
      es_zpatbh_ot-currentdate      = ls_surghdr-sydate.
      es_zpatbh_ot-payercat         = lv_payer_cat.
      es_zpatbh_ot-payeruhid        = lv_payerid.
      es_zpatbh_ot-payername        = lv_payername.
      es_zpatbh_ot-cukyfield        = lc_currency.
      es_zpatbh_ot-rate             = ls_surghdr-surgeon.
      es_zpatbh_ot-amount           = es_zpatbh_ot-rate.
*    es_zpatbh_ot-discount         = ls_billhead_discount-discount.
      es_zpatbh_ot-billhead         = lv_ot_billhead.
      es_zpatbh_ot-subbillhead      = lv_ot_subbillhead.
      APPEND es_zpatbh_ot TO et_zpatbh_ot.
      CLEAR: es_zpatbh_ot, lv_ot_subbillhead.
      " OT Surgery Header Anaesthesist Fees

      lv_ot_subbillhead = |ANAESTHESIST FEES|.

      es_zpatbh_ot-patientid        = lv_patient.
      es_zpatbh_ot-ipdbill          = lv_ipdbill.
      es_zpatbh_ot-admid            = lv_admid.
      es_zpatbh_ot-admissiondate    = is_admission-eff_date.
      es_zpatbh_ot-currentdate      = ls_surghdr-sydate.
      es_zpatbh_ot-payercat         = lv_payer_cat.
      es_zpatbh_ot-payeruhid        = lv_payerid.
      es_zpatbh_ot-payername        = lv_payername.
      es_zpatbh_ot-cukyfield        = lc_currency.
      es_zpatbh_ot-rate             = ls_surghdr-anesthetist.
      es_zpatbh_ot-amount           = es_zpatbh_ot-rate.
*    es_zpatbh_ot-discount         = ls_billhead_discount-discount.
      es_zpatbh_ot-billhead         = lv_ot_billhead.
      es_zpatbh_ot-subbillhead      = lv_ot_subbillhead.
      APPEND es_zpatbh_ot TO et_zpatbh_ot.
      CLEAR: es_zpatbh_ot, lv_ot_subbillhead.
      " OT Surgery Header Assistant Fees

      lv_ot_subbillhead = |ASSISTANT FEES|.

      es_zpatbh_ot-patientid        = lv_patient.
      es_zpatbh_ot-ipdbill          = lv_ipdbill.
      es_zpatbh_ot-admid            = lv_admid.
      es_zpatbh_ot-admissiondate    = is_admission-eff_date.
      es_zpatbh_ot-currentdate      = ls_surghdr-sydate.
      es_zpatbh_ot-payercat         = lv_payer_cat.
      es_zpatbh_ot-payeruhid        = lv_payerid.
      es_zpatbh_ot-payername        = lv_payername.
      es_zpatbh_ot-cukyfield        = lc_currency.
      es_zpatbh_ot-rate             = ls_surghdr-assistant.
      es_zpatbh_ot-amount           = es_zpatbh_ot-rate.
*    es_zpatbh_ot-discount         = ls_billhead_discount-discount.
      es_zpatbh_ot-billhead         = lv_ot_billhead.
      es_zpatbh_ot-subbillhead      = lv_ot_subbillhead.
      APPEND es_zpatbh_ot TO et_zpatbh_ot.
      CLEAR: es_zpatbh_ot, lv_ot_subbillhead.
      " OT Surgery Header Assistant Fees

      lv_ot_subbillhead = |OTHER SPECIALIST FEE|.

      es_zpatbh_ot-patientid        = lv_patient.
      es_zpatbh_ot-ipdbill          = lv_ipdbill.
      es_zpatbh_ot-admid            = lv_admid.
      es_zpatbh_ot-admissiondate    = is_admission-eff_date.
      es_zpatbh_ot-currentdate      = ls_surghdr-sydate.
      es_zpatbh_ot-payercat         = lv_payer_cat.
      es_zpatbh_ot-payeruhid        = lv_payerid.
      es_zpatbh_ot-payername        = lv_payername.
      es_zpatbh_ot-cukyfield        = lc_currency.
      es_zpatbh_ot-rate             = ls_surghdr-othspc.
      es_zpatbh_ot-amount           = es_zpatbh_ot-rate.

*    es_zpatbh_ot-discount         = ls_billhead_discount-discount.
      es_zpatbh_ot-billhead         = lv_ot_billhead.
      es_zpatbh_ot-subbillhead      = lv_ot_subbillhead.
      APPEND es_zpatbh_ot TO et_zpatbh_ot.
      CLEAR: es_zpatbh_ot, lv_ot_subbillhead.
    ENDLOOP.
    DELETE et_zpatbh_bed WHERE currentdate IS INITIAL.
    DELETE et_zpatbh_doc WHERE currentdate IS INITIAL.
    DELETE et_zpatbh_spr WHERE currentdate IS INITIAL.
    DELETE et_zpatbh_pharma WHERE currentdate IS INITIAL.
    DELETE et_zpatbh_pharrfnd WHERE currentdate IS INITIAL.
    DELETE et_zpatbh_ot WHERE currentdate IS INITIAL.
    SORT et_zpatbh_bed BY currentdate.
    SORT et_zpatbh_doc BY currentdate.
    SORT et_zpatbh_spr BY currentdate.
    SORT et_zpatbh_pharma BY currentdate .
    SORT et_zpatbh_pharrfnd BY currentdate.
    SORT et_zpatbh_ot BY currentdate .
    DATA(lv_item_i) = 1.
    LOOP AT et_zpatbh_ot ASSIGNING FIELD-SYMBOL(<fs_surg>).
      <fs_surg>-itmno = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.
    lv_item_i = 1.
    LOOP AT et_zpatbh_pharrfnd ASSIGNING FIELD-SYMBOL(<fs_pharrfnd>).
      <fs_pharrfnd>-itmno = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.
    lv_item_i = 1.
    LOOP AT et_zpatbh_pharma ASSIGNING FIELD-SYMBOL(<fs_pharma>).
      <fs_pharma>-itmno = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.
    lv_item_i = 1.
    LOOP AT et_zpatbh_spr ASSIGNING FIELD-SYMBOL(<fs_spr>).
      <fs_spr>-itmno = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.
    lv_item_i = 1.
    LOOP AT et_zpatbh_doc ASSIGNING FIELD-SYMBOL(<fs_doc>).
      <fs_doc>-itmno = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.
    lv_item_i = 1.
    LOOP AT et_zpatbh_bed ASSIGNING FIELD-SYMBOL(<fs_bed>).
      <fs_bed>-itmno = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.


    get_billhead_data(
    EXPORTING
    is_admission  = is_admission
    it_zpatbh_bed = et_zpatbh_bed
    it_zpatbh_doc = et_zpatbh_doc
    it_zpatbh_spr = et_zpatbh_spr
    it_zpatbh_pharma = et_zpatbh_pharma
    it_zpatbh_pharrfnd = et_zpatbh_pharrfnd
    it_zpatbh_ot = et_zpatbh_ot
    IMPORTING
    et_zbill_head_item = et_zbill_head_item
    es_ipd_bill_header = es_ipd_bill_header
     ).
    lv_item_i = 1.
    LOOP AT et_zbill_head_item ASSIGNING FIELD-SYMBOL(<fs_bill_head>).
      <fs_bill_head>-itm_no = CONV #( lv_item_i ).
      lv_item_i += 1.
    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
