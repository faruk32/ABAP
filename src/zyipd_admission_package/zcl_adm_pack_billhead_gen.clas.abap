CLASS zcl_adm_pack_billhead_gen DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_remain,
             patientid   TYPE zipd_fbill_hdr-patient_id,
             admid       TYPE zipd_fbill_hdr-adm_id,
             ipdbill     TYPE zipd_fbill_hdr-ipd_bill,
             itmno       TYPE zbill_head_item-itm_no,
             matnr       TYPE matnr,
             sarvpackage TYPE zsarvice_pack,
             qty         TYPE zipd_bed_item-noofdays,
             matgrp      TYPE zipd_spr_item-matgrp,
             date        TYPE zdate,
             amount      TYPE  zamount,
             cuky        TYPE  zbill_head_item-cuky,
           END OF ty_remain.
    TYPES: BEGIN OF ty_billhead,
             patient_id  TYPE zipd_fbill_hdr-patient_id,
             adm_id      TYPE zipd_fbill_hdr-adm_id,
             ipd_bill    TYPE zipd_fbill_hdr-ipd_bill,
             itm_no      TYPE zbill_head_item-itm_no,
             matnr       TYPE matnr,
             qty         TYPE zipd_bed_item-noofdays,
             sarvpackage TYPE zsarvice_pack,
             matgrp      TYPE zipd_spr_item-matgrp,
             date        TYPE zdate,
             billhead    TYPE zfinalbillhead-billhead,
             subbillhead TYPE zfinalbillhead-subbillhead,
             amount      TYPE  zamount,
             cuky        TYPE  zbill_head_item-cuky,
           END OF ty_billhead.
    TYPES: BEGIN OF ty_collected_billhead,
             patient_id  TYPE zipd_fbill_hdr-patient_id,
             ipd_bill    TYPE zipd_fbill_hdr-ipd_bill,
             itm_no      TYPE zbill_head_item-itm_no, " For identifying item no of ZBILL_HEAD_ITEM table
             billhead    TYPE zfinalbillhead-billhead,
             subbillhead TYPE zfinalbillhead-subbillhead,
             amount      TYPE  zamount,
             cuky        TYPE  zbill_head_item-cuky,
           END OF ty_collected_billhead.
    TYPES: tt_billhead          TYPE STANDARD TABLE OF ty_billhead,
           tt_remain            TYPE STANDARD TABLE OF ty_remain,
           tt_billheadcollected TYPE STANDARD TABLE OF ty_collected_billhead.
    TYPES: tt_date TYPE STANDARD TABLE OF zipd_adm_pack_hd-dbillfrom WITH NON-UNIQUE DEFAULT KEY.
    METHODS: collect_pack_bill_head
      IMPORTING
        it_remain            TYPE tt_remain
        lv_update            TYPE abap_boolean OPTIONAL
      EXPORTING
        et_bill_head         TYPE tt_billhead
        et_bill_head_collect TYPE tt_billheadcollected.
    METHODS: create_bill_head
      IMPORTING
        iv_adm_id         TYPE zipd_spr-adm_id
        iv_mtart          TYPE zmat_code OPTIONAL
        iv_billhead       TYPE zbill_head OPTIONAL
        iv_subbillhead    TYPE zbill_subhead OPTIONAL
        iv_amount         TYPE zamount
        iv_updflag        TYPE abap_boolean DEFAULT ''

      EXPORTING
        es_bill_head_item TYPE zbill_head_item .


    CLASS-METHODS: collectdate
      IMPORTING low_date       TYPE zipd_adm_pack_hd-dbillfrom
                high_date      TYPE zipd_adm_pack_hd-dbillfrom
                adm_date       TYPE zipd_adm_pack_hd-dbillfrom
                discharge_date TYPE zipd_adm_pack_hd-dbillfrom
      RETURNING VALUE(result)  TYPE tt_date.
    METHODS: excludedbillheaddate
      IMPORTING adm_date       TYPE zipd_adm_pack_hd-dbillfrom
                discharge_date TYPE zipd_adm_pack_hd-dbillfrom
      RETURNING VALUE(result)  TYPE tt_date.
    INTERFACES if_oo_adt_classrun .
  PROTECTED SECTION.
  PRIVATE SECTION.


ENDCLASS.



CLASS ZCL_ADM_PACK_BILLHEAD_GEN IMPLEMENTATION.


  METHOD collectdate.

    DATA lt_dates TYPE STANDARD TABLE OF zipd_adm_pack_hd-dbillfrom.
    DATA ls_date TYPE zipd_adm_pack_hd-dbillfrom.
    DATA temp_date TYPE zipd_adm_pack_hd-dbillfrom.
    ls_date = adm_date.
    IF low_date GE adm_date.
      DATA(date_gap_low) =  low_date - adm_date .
      DO date_gap_low TIMES.

        APPEND ls_date TO lt_dates.
        ls_date += 1.

      ENDDO.

    ENDIF.
    temp_date = ls_date.
    CLEAR: ls_date.

    IF high_date LT discharge_date.
      ls_date = high_date + 1.
      DATA(date_gap_high) =  discharge_date - high_date .
      DO date_gap_high TIMES.

        APPEND ls_date TO lt_dates.
        ls_date += 1.

      ENDDO.

    ELSE.

    ENDIF.
    CLEAR: ls_date.

    DELETE lt_dates WHERE table_line LT adm_date OR table_line GT discharge_date .
    SORT lt_dates .
    DELETE ADJACENT DUPLICATES FROM lt_dates COMPARING ALL FIELDS." WHERE table_line LT adm_date OR table_line GT discharge_date .
    result = lt_dates.
  ENDMETHOD.


  METHOD collect_pack_bill_head.
    DATA: ls_billhead        TYPE ty_billhead,
          ls_billheadcollect TYPE ty_collected_billhead.
    DATA: lt_billhead        TYPE TABLE OF ty_billhead,
          lt_billheadcollect TYPE TABLE OF ty_collected_billhead.
    LOOP AT it_remain INTO DATA(ls_remain).

      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @ls_remain-admid INTO @DATA(ls_billhdr).
      ls_remain-ipdbill = ls_billhdr-ipd_bill.
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = @ls_remain-matgrp INTO @DATA(ls_finalbillhead).
*      IF ls_finalbillhead IS NOT INITIAL.
*      ENDIF.
      SELECT SINGLE * FROM zbill_head_item
         WHERE bill_head = @ls_finalbillhead-billhead
         AND bill_subhead = @ls_finalbillhead-subbillhead
         AND patient_id = @ls_remain-patientid
         INTO @DATA(ls_bill_head_item).

*      IF ls_bill_head_item-bill_head IS NOT INITIAL. " Update
      ls_billhead-patient_id           =  ls_remain-patientid.
      ls_billhead-adm_id               =  ls_remain-admid.
      ls_billhead-ipd_bill             =  ls_remain-ipdbill.
      ls_billhead-matnr                =  ls_remain-matnr.
      ls_billhead-matgrp               =  ls_remain-matgrp.
      ls_billhead-sarvpackage          =  ls_remain-sarvpackage.
      ls_billhead-itm_no               =  ls_remain-itmno.
      ls_billhead-qty               =  ls_remain-qty.
      ls_billhead-billhead             =  ls_finalbillhead-billhead.
      ls_billhead-subbillhead          =  ls_finalbillhead-subbillhead.
      ls_billhead-itm_no               =  ls_bill_head_item-itm_no.
*        ls_billhead-amount               =  ls_bill_head_item-amount + ls_remain-amount.
      ls_billhead-amount               =   ls_remain-amount.
      ls_billhead-date                 =  ls_remain-date.
      ls_billhead-cuky                 = 'INR'.
      ls_billheadcollect-patient_id    = ls_billhead-patient_id.
      ls_billheadcollect-ipd_bill      = ls_billhead-ipd_bill.
*        ls_billheadcollect-itm_no        = ls_billhead-itm_no.
      ls_billheadcollect-billhead      = ls_billhead-billhead.
      ls_billheadcollect-subbillhead   = ls_billhead-subbillhead.
      ls_billheadcollect-amount        = ls_billhead-amount.
      ls_billheadcollect-cuky          = ls_billhead-cuky.
      APPEND ls_billhead TO lt_billhead.
      COLLECT ls_billheadcollect INTO lt_billheadcollect.
      CLEAR: ls_billhead, ls_billheadcollect.

      et_bill_head = lt_billhead.
      et_bill_head_collect = lt_billheadcollect.
    ENDLOOP.

  ENDMETHOD.


  METHOD create_bill_head.
    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: ls_finalbillhead TYPE zfinalbillhead.
    SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @iv_adm_id INTO @DATA(ls_billhdr). " Final Bill Header
    IF iv_mtart IS NOT INITIAL.
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = @iv_mtart INTO @ls_finalbillhead. " Final Billhead

    ENDIF.
    IF iv_billhead IS NOT INITIAL.
      SELECT SINGLE * FROM zfinalbillhead
      WHERE billhead = @iv_billhead
      AND subbillhead = @iv_subbillhead
       INTO @ls_finalbillhead. " Final Billhead
    ENDIF.

    ls_bill_head_item-amount =  iv_amount.
    ls_bill_head_item-patient_id = ls_billhdr-patient_id.
    ls_bill_head_item-ipd_bill = ls_billhdr-ipd_bill.
    ls_bill_head_item-bill_head = ls_finalbillhead-billhead.
    ls_bill_head_item-bill_subhead = ls_finalbillhead-subbillhead.
    IF ls_bill_head_item-bill_head IS INITIAL.
      ls_bill_head_item-bill_head = iv_billhead.
      ls_bill_head_item-bill_subhead = iv_subbillhead.
    ENDIF.
*    SELECT MAX( itm_no ) FROM zbill_head_item
*    WHERE ipd_bill = @ls_bill_head_item-ipd_bill
*    AND patient_id = @ls_bill_head_item-patient_id INTO @DATA(lv_item).
*    DATA(lv_item_i) = CONV i( lv_item ).
*    lv_item_i += 1.
*    lv_item = CONV #( lv_item_i ).
*      ************************
*      Need to calculate discount here later, it is maintained in rate structure
*      ************************
*    ls_bill_head_item-itm_no = lv_item.
    ls_bill_head_item-net_amount = ls_bill_head_item-amount.
    ls_bill_head_item-cuky = 'INR'.


    es_bill_head_item = ls_bill_head_item.

  ENDMETHOD.


  METHOD excludedbillheaddate.
    DATA lt_dates TYPE STANDARD TABLE OF zipd_adm_pack_hd-dbillfrom.
    DATA ls_date TYPE zipd_adm_pack_hd-dbillfrom.
    DATA temp_date TYPE zipd_adm_pack_hd-dbillfrom.
    ls_date = adm_date.
    IF discharge_date GT adm_date.
      DATA(date_gap_low) = (  discharge_date - adm_date ) + 1.
      DO date_gap_low TIMES.

        APPEND ls_date TO lt_dates.
        ls_date += 1.
*        CLEAR: ls_date.
      ENDDO.
    ELSE.
      APPEND ls_date TO lt_dates.
      CLEAR: ls_date.
    ENDIF.

    DELETE lt_dates WHERE table_line LT adm_date OR table_line GT discharge_date .
    DELETE ADJACENT DUPLICATES FROM lt_dates." WHERE table_line LT adm_date OR table_line GT discharge_date .
    result = lt_dates.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    DATA : lt_spr_hdr_crt TYPE STANDARD TABLE OF zipd_spr.
    DATA : lt_spr_item_crt TYPE STANDARD TABLE OF zipd_spr_item.
    DATA : lv_admid     TYPE zipd_adm-adm_id,
           lv_discharge TYPE zipd_discharge-zdischargeid,
           lv_patient   TYPE zpatient_id,
           lv_adm_dt    TYPE zipd_spr-zdate,
           lv_disc_dt   TYPE zipd_spr-zdate,
           es_bill_head TYPE zbill_head_item.
    DATA(lv_amount)   = CONV zamount( '20241201' ).
    lv_adm_dt   = '20241201'.
    lv_disc_dt  = '20241207'.
    lv_admid    = 'IPA4000022'.
    lv_patient  = '1000000006'.
    SELECT * FROM zipd_spr
    WHERE adm_id  = @lv_admid
    AND patientid = @lv_patient
    AND zdate GE @lv_adm_dt
    AND zdate LE @lv_disc_dt
    INTO TABLE @lt_spr_hdr_crt.

  ENDMETHOD.
ENDCLASS.
