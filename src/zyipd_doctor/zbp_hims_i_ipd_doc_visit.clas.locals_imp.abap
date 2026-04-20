CLASS lsc_zhims_i_ipd_doc_visit DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_doc_visit IMPLEMENTATION.

  METHOD save_modified.
    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: lt_bill_head_item TYPE TABLE OF zbill_head_item.
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen(  ).
    DATA: lt_doc_hdr  TYPE STANDARD TABLE OF zipd_doctor,
*          lt_doc_hdr_upd  TYPE STANDARD TABLE OF zipd_doctor,
          lt_doc_item TYPE STANDARD TABLE OF zipd_doc_item.
*          lt_doc_item_upd TYPE STANDARD TABLE OF zipd_doc_item.
    IF  create-zhims_i_ipd_doc_visit IS NOT INITIAL.
      lt_doc_hdr = CORRESPONDING #( create-zhims_i_ipd_doc_visit ).
    ENDIF.
    IF create-zhims_i_ipd_doc_visit_itm IS NOT INITIAL.
      lt_doc_item = CORRESPONDING #( create-zhims_i_ipd_doc_visit_itm ).
    ENDIF.
    IF  update-zhims_i_ipd_doc_visit IS NOT INITIAL.
      lt_doc_hdr = CORRESPONDING #( update-zhims_i_ipd_doc_visit ).
    ENDIF.
    IF  update-zhims_i_ipd_doc_visit_itm IS NOT INITIAL.
      lt_doc_item = CORRESPONDING #( update-zhims_i_ipd_doc_visit_itm ).
    ENDIF.

    IF lt_doc_item IS NOT INITIAL.
      DATA(ls_doc_single) = lt_doc_item[ 1 ].
      DATA(lv_adm_id) = ls_doc_single-adm_id.

      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
      WHERE patient_id = @ls_doc_single-patient_id
      AND adm_id = @ls_doc_single-adm_id
      INTO @DATA(lv_bill_no).


      SELECT SINGLE * FROM zipd_adm
      WHERE patient_id = @ls_doc_single-patient_id
      AND adm_id = @lv_adm_id
      INTO @DATA(ls_admission).

      SELECT SINGLE * FROM zipd_discharge
      WHERE zpatientid = @ls_doc_single-patient_id
      AND zadmissionid = @lv_adm_id
      INTO @DATA(lv_discharge).

      DATA(today) = cl_abap_context_info=>get_system_date( ).

      DATA: lv_admdt TYPE zipd_adm_pack_hd-dbillfrom,
            lv_enddt TYPE zipd_adm_pack_hd-dbillfrom.

      lv_admdt = ls_admission-eff_date.
      IF lv_discharge-zeffectdt IS NOT INITIAL.
        lv_enddt = lv_discharge-zeffectdt.
      ELSE.
        lv_enddt = today.
      ENDIF.

      SELECT * FROM zipd_adm_pack_hd            "Admission Package
      WHERE patient_id = @ls_doc_single-patient_id
      AND adm_id = @lv_adm_id
      INTO TABLE @DATA(lt_adm_pack).

      DATA: low_date  TYPE zipd_adm_pack_hd-dbillfrom,
            high_date TYPE zipd_adm_pack_hd-dbillfrom.

      IF lt_adm_pack IS NOT INITIAL.
        LOOP AT lt_adm_pack INTO DATA(ls_adm_pack).
          IF low_date IS INITIAL.
            low_date = lv_enddt.
          ELSEIF high_date IS INITIAL.
            high_date = lv_admdt.
          ENDIF.

          IF  ls_adm_pack-dbillfrom LT low_date.
            low_date = ls_adm_pack-dbillfrom.
          ENDIF.
          IF  ls_adm_pack-dbillto GT high_date.
            high_date = ls_adm_pack-dbillto.
          ENDIF.

        ENDLOOP.
      ELSE.
        low_date = lv_enddt.
        high_date = lv_admdt.

      ENDIF.
      IF  ls_admission-adm_date IS NOT INITIAL.
        SELECT * FROM zipd_doc_item
        WHERE patient_id = @ls_doc_single-patient_id
        AND adm_id = @ls_doc_single-adm_id
        INTO TABLE @DATA(lt_old_doc_item).
        DATA(lt_excl_dates) = lo_billhead->collectdate(
                                                         adm_date = lv_admdt
                                                         discharge_date = lv_enddt
                                                         low_date = low_date
                                                         high_date = high_date ).
        DELETE ADJACENT DUPLICATES FROM lt_excl_dates.
        DATA ls_excl_date LIKE LINE OF lt_excl_dates.
        IF lt_excl_dates IS INITIAL.
          IF low_date = high_date AND lv_admdt = lv_enddt AND low_date = lv_admdt.
            APPEND low_date TO lt_excl_dates.
          ENDIF.
        ENDIF.
        DATA: lt_ipd_table_dump TYPE TABLE OF zipd_table_dump,
              ls_ipd_table_dump TYPE zipd_table_dump.
        DATA: lt_pobh_doc TYPE TABLE OF zpobh_doc,
              ls_pobh_doc TYPE zpobh_doc.
        DATA: lt_patbh_doc TYPE TABLE OF zpatbh_doc,
              ls_patbh_doc TYPE zpatbh_doc.
        LOOP AT lt_excl_dates INTO ls_excl_date.
          LOOP AT lt_doc_item INTO DATA(ls_doc_item) WHERE sdate = ls_excl_date.
            DATA(lv_amt) = CONV zamount( ls_doc_item-charge ).
            DELETE lt_old_doc_item
            WHERE itemno   = ls_doc_item-itemno
            AND patient_id = ls_doc_item-patient_id
            AND adm_id     = ls_doc_item-adm_id.
            lo_billhead->create_bill_head(
            EXPORTING
            iv_adm_id = lv_adm_id " ls_spr_item-adm_id
            iv_amount = lv_amt
            iv_billhead  = 'DOCTOR FEES'
            iv_subbillhead  = 'DOCTOR FEES'
            IMPORTING
            es_bill_head_item = ls_bill_head_item
             ).
            IF  ls_admission-adm_id IS NOT INITIAL.
              ls_ipd_table_dump-admid          = ls_admission-adm_id.
              ls_ipd_table_dump-patientid      = ls_doc_item-patient_id.
              ls_ipd_table_dump-extrakey       = ls_doc_item-itemno.
              ls_ipd_table_dump-currentdate    = ls_doc_item-vdate.
              ls_ipd_table_dump-admissiondate  = ls_admission-eff_date.
*              ls_ipd_table_dump-matnr          = ls_doc_item-vdate.
*              ls_ipd_table_dump-matdesc        = ls_doc_item-vdate.
*              ls_ipd_table_dump-matgrp         = ls_doc_item-vdate.
              ls_ipd_table_dump-billhead       = 'DOCTOR FEES'.
              ls_ipd_table_dump-subbillhead    = 'DOCTOR FEES'.
              ls_ipd_table_dump-payer          = ls_admission-payer_cat.
              ls_ipd_table_dump-payeruhid      = ls_admission-payeruhid.
              ls_ipd_table_dump-payername      = ls_admission-payer.
              ls_ipd_table_dump-rate           = ls_doc_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
              APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
              CLEAR : ls_ipd_table_dump.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Doctor fees for Posting Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_pobh_doc-patientid      = ls_doc_item-patient_id.
              ls_pobh_doc-ipdbill        = ''.
              ls_pobh_doc-itmno          = ls_doc_item-itemno.
              ls_pobh_doc-currentdate    = ls_doc_item-sdate.
              ls_pobh_doc-matnr          = ls_doc_item-doc_visit_id.

              ls_pobh_doc-admid          = ls_admission-adm_id.
              ls_pobh_doc-admissiondate  = ls_admission-eff_date.
              ls_pobh_doc-matnr          = ls_doc_item-doc_visit_id.
              ls_pobh_doc-matdesc        = ls_doc_item-doc_name.
              ls_pobh_doc-matgrp         = ls_doc_item-doctype.
              ls_pobh_doc-billhead       = 'DOCTOR FEES'.
              ls_pobh_doc-subbillhead    = 'DOCTOR FEES'.
              ls_pobh_doc-payercat       = ls_admission-payer_cat.
              ls_pobh_doc-payeruhid      = ls_admission-payeruhid.
              ls_pobh_doc-payername      = ls_admission-payer.
              ls_pobh_doc-cancelrsn      = ls_doc_item-cancel_rsn.
              ls_pobh_doc-rate           = ls_doc_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
              APPEND ls_pobh_doc TO lt_pobh_doc.
              CLEAR : ls_pobh_doc.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Doctor fees for Patient Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_patbh_doc-patientid      = ls_doc_item-patient_id.
              ls_patbh_doc-ipdbill        = ''.
              ls_patbh_doc-itmno          = ls_doc_item-itemno.
              ls_patbh_doc-currentdate    = ls_doc_item-sdate.
              ls_patbh_doc-matnr          = ls_doc_item-doc_visit_id.

              ls_patbh_doc-admid          = ls_admission-adm_id.
              ls_patbh_doc-admissiondate  = ls_admission-eff_date.
              ls_patbh_doc-matnr          = ls_doc_item-doc_visit_id.
              ls_patbh_doc-matdesc        = ls_doc_item-doc_name.
              ls_patbh_doc-matgrp         = ls_doc_item-doctype.
              ls_patbh_doc-billhead       = 'DOCTOR FEES'.
              ls_patbh_doc-subbillhead    = 'DOCTOR FEES'.
              ls_patbh_doc-payercat       = ls_admission-payer_cat.
              ls_patbh_doc-payeruhid      = ls_admission-payeruhid.
              ls_patbh_doc-payername      = ls_admission-payer.
              ls_patbh_doc-cancelrsn      = ls_doc_item-cancel_rsn.
              ls_patbh_doc-rate           = ls_doc_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
              APPEND ls_patbh_doc TO lt_patbh_doc.
              CLEAR : ls_patbh_doc.
            ENDIF.
            COLLECT ls_bill_head_item INTO lt_bill_head_item.
            CLEAR: ls_bill_head_item.
          ENDLOOP.
        ENDLOOP.
      ENDIF.

*      Old Doctor Data
      LOOP AT lt_excl_dates INTO ls_excl_date.
        LOOP AT lt_old_doc_item INTO DATA(ls_old_doc_item) WHERE sdate = ls_excl_date.
          DATA(lv_amt_temp) = CONV zamount( ls_old_doc_item-charge ).
          lo_billhead->create_bill_head(
          EXPORTING
          iv_adm_id       = lv_adm_id " ls_spr_item-adm_id
          iv_amount       = lv_amt_temp
          iv_billhead     = 'DOCTOR FEES'
          iv_subbillhead  = 'DOCTOR FEES'
          IMPORTING
          es_bill_head_item = ls_bill_head_item
           ).

          IF  ls_admission-adm_id IS NOT INITIAL.
            ls_ipd_table_dump-admid     = ls_admission-adm_id.
            ls_ipd_table_dump-patientid = ls_old_doc_item-patient_id.
            ls_ipd_table_dump-extrakey  = ls_old_doc_item-itemno.
            ls_ipd_table_dump-currentdate = ls_old_doc_item-vdate.
            ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
*              ls_ipd_table_dump-matnr = ls_doc_item-vdate.
*              ls_ipd_table_dump-matdesc   = ls_doc_item-vdate.
*              ls_ipd_table_dump-matgrp    = ls_doc_item-vdate.
            ls_ipd_table_dump-billhead  = 'DOCTOR FEES'.
            ls_ipd_table_dump-subbillhead = 'DOCTOR FEES'.
            ls_ipd_table_dump-payer     = ls_admission-payer_cat.
            ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
            ls_ipd_table_dump-payername = ls_admission-payer.
            ls_ipd_table_dump-rate      = ls_old_doc_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
            APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
            CLEAR : ls_ipd_table_dump.
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            " Doctor fees for Posting Bill
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            "key
            ls_pobh_doc-patientid      = ls_doc_item-patient_id.
            ls_pobh_doc-ipdbill        = ''.
            ls_pobh_doc-itmno          = ls_doc_item-itemno.
            ls_pobh_doc-currentdate    = ls_doc_item-sdate.
            ls_pobh_doc-matnr          = ls_doc_item-doc_visit_id.

            ls_pobh_doc-admid          = ls_admission-adm_id.
            ls_pobh_doc-admissiondate  = ls_admission-eff_date.
            ls_pobh_doc-matnr          = ls_doc_item-doc_visit_id.
            ls_pobh_doc-matdesc        = ls_doc_item-doc_name.
            ls_pobh_doc-matgrp         = ls_doc_item-doctype.

            ls_pobh_doc-billhead       = 'DOCTOR FEES'.
            ls_pobh_doc-subbillhead    = 'DOCTOR FEES'.
            ls_pobh_doc-payercat       = ls_admission-payer_cat.
            ls_pobh_doc-payeruhid      = ls_admission-payeruhid.
            ls_pobh_doc-payername      = ls_admission-payer.
            ls_pobh_doc-cancelrsn      = ls_doc_item-cancel_rsn.
            ls_pobh_doc-rate           = ls_doc_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
            APPEND ls_pobh_doc TO lt_pobh_doc.
            CLEAR : ls_pobh_doc.
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            " Doctor fees for Patient Bill Old
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            "key
            ls_patbh_doc-patientid      = ls_doc_item-patient_id.
            ls_patbh_doc-ipdbill        = ''.
            ls_patbh_doc-itmno          = ls_doc_item-itemno.
            ls_patbh_doc-currentdate    = ls_doc_item-sdate.
            ls_patbh_doc-matnr          = ls_doc_item-doc_visit_id.

            ls_patbh_doc-admid          = ls_admission-adm_id.
            ls_patbh_doc-admissiondate  = ls_admission-eff_date.
            ls_patbh_doc-matnr          = ls_doc_item-doc_visit_id.
            ls_patbh_doc-matdesc        = ls_doc_item-doc_name.
            ls_patbh_doc-matgrp         = ls_doc_item-doctype.
            ls_patbh_doc-billhead       = 'DOCTOR FEES'.
            ls_patbh_doc-subbillhead    = 'DOCTOR FEES'.
            ls_patbh_doc-payercat       = ls_admission-payer_cat.
            ls_patbh_doc-payeruhid      = ls_admission-payeruhid.
            ls_patbh_doc-payername      = ls_admission-payer.
            ls_patbh_doc-cancelrsn      = ls_doc_item-cancel_rsn.
            ls_patbh_doc-rate           = ls_doc_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
            APPEND ls_patbh_doc TO lt_patbh_doc.
            CLEAR : ls_patbh_doc.
          ENDIF.
          COLLECT ls_bill_head_item INTO lt_bill_head_item.
          CLEAR: ls_bill_head_item.
        ENDLOOP.
      ENDLOOP.
      DATA(lv_item) = CONV zitm_no( '' ).
      LOOP AT lt_bill_head_item ASSIGNING FIELD-SYMBOL(<fs_billhead_item>).
        SELECT SINGLE * FROM zbill_head_item
        WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
        AND bill_head = @<fs_billhead_item>-bill_head
        AND bill_subhead = @<fs_billhead_item>-bill_subhead
        INTO @DATA(ls_bill_head_item_exist).
        SELECT SINGLE discount FROM zbillhead_disc
          WHERE payer = @ls_admission-payer
           AND payeruhid = @ls_admission-payerid
           AND mtart = 'ZDOCTOR'
           INTO @DATA(lv_discount).
        IF lv_discount IS INITIAL.
          SELECT SINGLE discount FROM zbillhead_disc
         WHERE payer = @ls_admission-payer
          AND payeruhid IS INITIAL
          AND mtart = 'ZDOCTOR'
          INTO @lv_discount.
        ENDIF.
        DATA dis_amount TYPE zamount.
        IF sy-subrc IS INITIAL.
*        this is for update scenario



          <fs_billhead_item>-itm_no = ls_bill_head_item_exist-itm_no.
          <fs_billhead_item>-discount_per = lv_discount.
          <fs_billhead_item>-discount_rs = ( <fs_billhead_item>-amount * ( lv_discount / 100 ) ).
          <fs_billhead_item>-net_amount = <fs_billhead_item>-amount - <fs_billhead_item>-discount_rs.

        ELSE.
*        this is for create scenario
          IF lv_item IS INITIAL.
            SELECT MAX( itm_no ) FROM zbill_head_item
            WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
            AND patient_id = @<fs_billhead_item>-patient_id INTO @lv_item.
          ENDIF.
          DATA(lv_item_i) = CONV i( lv_item ).
          lv_item_i += 1.
          lv_item = CONV #( lv_item_i ).

          <fs_billhead_item>-itm_no = lv_item.
          <fs_billhead_item>-discount_per = lv_discount.
          <fs_billhead_item>-discount_rs = ( <fs_billhead_item>-amount * ( lv_discount / 100 ) ).
          <fs_billhead_item>-net_amount = <fs_billhead_item>-amount - <fs_billhead_item>-discount_rs.
        ENDIF.
      ENDLOOP.
      MODIFY zbill_head_item FROM TABLE @lt_bill_head_item.
      MODIFY zipd_pobill_head FROM TABLE @lt_bill_head_item.
      MODIFY zipd_table_dump FROM TABLE @lt_ipd_table_dump.

      " Calculating Gross Amount
      SELECT SUM( net_amount ) FROM zbill_head_item
      WHERE ipd_bill = @lv_bill_no
      AND patient_id = @ls_admission-patient_id
      INTO @DATA(lv_gross_amount).
      DATA : lt_ipd_bill TYPE TABLE OF zipd_fbill_hdr.
      SELECT SINGLE * FROM zipd_fbill_hdr
        WHERE ipd_bill EQ @lv_bill_no
        INTO @DATA(ls_ipd_bill).
      ls_ipd_bill-gross_amount =  lv_gross_amount .
      ls_ipd_bill-befr_gross_amount =  lv_gross_amount .
      APPEND ls_ipd_bill TO lt_ipd_bill.
      CLEAR: ls_ipd_bill.
      MODIFY zipd_fbill_hdr FROM TABLE @lt_ipd_bill.

      " Calculating Gross Amount Posting Bill
      SELECT SINGLE ipd_bill FROM zipd_postingbill
        WHERE patient_id = @ls_doc_single-patient_id
        AND adm_id = @ls_doc_single-adm_id
        INTO @DATA(lv_pobill_no).
      SELECT SUM( net_amount ) FROM zipd_pobill_head
      WHERE ipd_bill = @lv_pobill_no
      AND patient_id = @ls_admission-patient_id
      INTO @DATA(lv_pogross_amount).
      DATA : lt_ipd_pobill TYPE TABLE OF zipd_postingbill.
      SELECT SINGLE * FROM zipd_postingbill
        WHERE ipd_bill EQ @lv_pobill_no
        INTO @DATA(ls_ipd_pobill).
      ls_ipd_bill-gross_amount =  lv_pogross_amount .
      ls_ipd_bill-befr_gross_amount =  lv_pogross_amount .
      APPEND ls_ipd_pobill TO lt_ipd_pobill.
      CLEAR: ls_ipd_pobill.
      MODIFY zipd_postingbill FROM TABLE @lt_ipd_pobill.
      LOOP AT lt_pobh_doc ASSIGNING FIELD-SYMBOL(<fs_pobh_doc>).
        <fs_pobh_doc>-ipdbill = lv_pobill_no.
      ENDLOOP.
      MODIFY zpobh_doc FROM TABLE @lt_pobh_doc.

      " Calculating Gross Amount Patient Bill
      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
        WHERE patient_id = @ls_doc_single-patient_id
        AND adm_id = @ls_doc_single-adm_id
        INTO @DATA(lv_patbill_no).
      SELECT SUM( net_amount ) FROM zbill_head_item
      WHERE ipd_bill = @lv_patbill_no
      AND patient_id = @ls_admission-patient_id
      INTO @DATA(lv_patgross_amount).
      DATA : lt_ipd_patbill TYPE TABLE OF zipd_fbill_hdr.
      SELECT SINGLE * FROM zipd_fbill_hdr
        WHERE ipd_bill EQ @lv_patbill_no
        INTO @DATA(ls_ipd_patbill).
      ls_ipd_bill-gross_amount =  lv_patgross_amount .
      ls_ipd_bill-befr_gross_amount =  lv_patgross_amount .
      APPEND ls_ipd_patbill TO lt_ipd_patbill.
      CLEAR: ls_ipd_patbill.
      MODIFY zipd_fbill_hdr FROM TABLE @lt_ipd_patbill.
      LOOP AT lt_patbh_doc ASSIGNING FIELD-SYMBOL(<fs_patbh_doc>).
        <fs_patbh_doc>-ipdbill = lv_patbill_no.
      ENDLOOP.
      MODIFY zpatbh_doc FROM TABLE @lt_patbh_doc.
    ENDIF.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Bed correction
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF lv_adm_id IS NOT INITIAL.
      SELECT SINGLE * FROM zipd_bed_item
      WHERE adm_id = @lv_adm_id
      AND sl_no = ( SELECT MAX( sl_no ) FROM zipd_bed_item WHERE adm_id = @lv_adm_id )
      INTO @DATA(ls_ipd_bed).

      DATA: lv_bed_date TYPE zdate.
      IF ls_ipd_bed-todt IS NOT INITIAL.
        IF ls_ipd_bed-sl_no = 3301.
          lv_bed_date = ls_ipd_bed-fromdt.
        ELSE.
          lv_bed_date = ls_ipd_bed-todt.
        ENDIF.

      ELSE.
        lv_bed_date = ls_ipd_bed-fromdt.
      ENDIF.

*    IF ls_admission-alloc_bed = ls_ipd_bed-changablebedid.
      DATA lv_excluded_days LIKE ls_ipd_bed-noofdays.
      lv_excluded_days = 0.
      DATA lt_collbed_dt LIKE lt_excl_dates.
      DATA ls_collbed_dt LIKE LINE OF lt_excl_dates.
      LOOP AT lt_excl_dates INTO ls_excl_date.
        IF ls_excl_date GE lv_bed_date AND ls_excl_date LE today.
          lv_excluded_days += 1.
          ls_collbed_dt = ls_excl_date.
          APPEND ls_collbed_dt TO lt_collbed_dt.
          CLEAR: ls_collbed_dt.
        ENDIF.
      ENDLOOP.
*    IF ls_ipd_bed-presentbedid IS NOT INITIAL AND lv_excluded_days > 0. " commented by Rajib changle bed id
      IF ls_ipd_bed-changablebedid IS NOT INITIAL AND lv_excluded_days > 0.
        DATA ls_ratestruct TYPE zi_payer_bed_item.


        IF ls_admission-payerid  IS NOT INITIAL.
          SELECT SINGLE * FROM zi_payer_bed_item
          WHERE bedid = @ls_ipd_bed-changablebedid
          AND payer = @ls_admission-payer
          AND uhid = @ls_admission-payerid
          INTO @ls_ratestruct.
        ENDIF.
        IF ls_ratestruct IS INITIAL.
          SELECT SINGLE * FROM zi_payer_bed_item
            WHERE bedid = @ls_ipd_bed-changablebedid
            AND payer = @ls_admission-payer
            AND uhid IS INITIAL
            INTO @ls_ratestruct.
        ENDIF.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Adding One line to ZPATBH_BED Table
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: lt_zpatbh_bed TYPE TABLE OF zpatbh_bed,
              ls_zpatbh_bed TYPE zpatbh_bed.
        ls_zpatbh_bed-itmno         = 1.
        ls_zpatbh_bed-ipdbill       = lv_bill_no.
        ls_zpatbh_bed-matnr         = ls_ipd_bed-changablebedid.
        ls_zpatbh_bed-patientid     = ls_admission-patient_id.
        ls_zpatbh_bed-admid         = ls_admission-adm_id.
        ls_zpatbh_bed-admissiondate = ls_admission-eff_date.
*        ls_zpatbh_bed-currentdate   = ls_ipd_bed-fromdt.
        ls_zpatbh_bed-currentdate   = lv_bed_date.
        ls_zpatbh_bed-billhead      = 'BED CHARGES'.
        ls_zpatbh_bed-subbillhead   = 'BED CHARGES'..
        ls_zpatbh_bed-cukyfield     = 'INR'.

        ls_zpatbh_bed-noofdays      = lv_excluded_days.
        IF ls_zpatbh_bed-noofdays IS INITIAL.
          ls_zpatbh_bed-noofdays = 1.
        ENDIF.
        ls_zpatbh_bed-matdesc       = ls_ipd_bed-changablebed.
        ls_zpatbh_bed-rate          = ls_ratestruct-rate.
        ls_zpatbh_bed-amount        = ls_ratestruct-rate * ls_zpatbh_bed-noofdays.
        ls_zpatbh_bed-cukyfield     = 'INR'.

        APPEND ls_zpatbh_bed TO lt_zpatbh_bed.
        CLEAR: ls_zpatbh_bed.
        SELECT * FROM zpatbh_bed
          WHERE patientid = @ls_admission-patient_id
          AND admid = @ls_admission-adm_id
          AND currentdate GE @lv_bed_date
          INTO TABLE @DATA(lt_patbh_bed_del).
        DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_del.
        MODIFY zpatbh_bed FROM TABLE @lt_zpatbh_bed .


        DATA: lt_zpobh_bed TYPE TABLE OF zpobh_bed,
              ls_zpobh_bed TYPE zpobh_bed.
        ls_zpobh_bed-itmno = 1.
        ls_zpobh_bed-ipdbill = lv_bill_no.
        ls_zpobh_bed-matnr = ls_ipd_bed-changablebedid.
        ls_zpobh_bed-patientid = ls_admission-patient_id.
        ls_zpobh_bed-admid = ls_admission-adm_id.
*        ls_zpobh_bed-ipdbill = ls_patbillhead-ipd_bill.
        ls_zpobh_bed-admissiondate = ls_admission-eff_date.
*        ls_zpobh_bed-currentdate = ls_ipd_bed-fromdt. " changed by Rajib 17-03-2025
        ls_zpobh_bed-currentdate   = lv_bed_date.
        ls_zpobh_bed-billhead = 'BED CHARGES'.
        ls_zpobh_bed-subbillhead = 'BED CHARGES'.
        ls_zpobh_bed-cukyfield = 'INR'.
        ls_zpobh_bed-noofdays = lv_excluded_days.
        IF ls_zpobh_bed-noofdays IS INITIAL.
          ls_zpobh_bed-noofdays = 1.
        ENDIF.
        ls_zpobh_bed-matdesc = ls_ipd_bed-changablebed.
        ls_zpobh_bed-rate = ls_ratestruct-rate.
        ls_zpobh_bed-amount = ls_ratestruct-rate * ls_zpobh_bed-noofdays.
        ls_zpobh_bed-cukyfield = 'INR'.
        APPEND ls_zpobh_bed TO lt_zpobh_bed.
        CLEAR: ls_zpobh_bed.
        SELECT * FROM zpobh_bed
        WHERE patientid = @ls_admission-patient_id
        AND admid = @ls_admission-adm_id
        AND currentdate GE @lv_bed_date
        INTO TABLE @DATA(lt_pobh_bed_del).
        DELETE zpobh_bed FROM TABLE @lt_pobh_bed_del.
        MODIFY zpobh_bed FROM TABLE @lt_zpobh_bed .

        " Bill Head Item Patient """""""""""""""""""""""""""""""
        DATA : lt_patbill TYPE STANDARD TABLE OF zipd_fbill_hdr.
        DATA : lt_patbillhead TYPE STANDARD TABLE OF zbill_head_item.
        DATA : lt_patbillhead_del TYPE STANDARD TABLE OF zbill_head_item.
        DATA : lt_pobill TYPE STANDARD TABLE OF zipd_postingbill.
        DATA : lt_pobillhead TYPE STANDARD TABLE OF zipd_pobill_head.
        DATA : lt_pobillhead_del TYPE STANDARD TABLE OF zipd_pobill_head.
*      DATA : ls_pobillhead TYPE  zipd_pobill_head.
*      ls_patbillhead-itm_no = 1.
        SELECT SINGLE * FROM zbill_head_item
        WHERE bill_head = 'BED CHARGES'
        AND ipd_bill = @lv_bill_no
        AND patient_id = @ls_admission-patient_id
        INTO @DATA(ls_patbillhead).
        APPEND ls_patbillhead TO lt_patbillhead.
        DATA(lv_oldbedcharges) = ls_patbillhead-net_amount.
        ls_patbillhead-ipd_bill = lv_bill_no.
        ls_patbillhead-patient_id = ls_admission-patient_id.
        ls_patbillhead-bill_head = 'BED CHARGES'.
        ls_patbillhead-bill_subhead = 'BED CHARGES'.
        ls_patbillhead-cuky = 'INR'.

        IF ls_ratestruct IS NOT INITIAL.
          ls_patbillhead-amount     = ls_ratestruct-rate * lv_excluded_days.
          ls_patbillhead-net_amount = ls_ratestruct-rate  * lv_excluded_days.
        ENDIF.
        "create billhead patient / posting bill
*        COLLECT ls_patbillhead INTO lt_patbillhead.

        " Bill Head Item Post """""""""""""""""""""""""""""""

        SELECT SINGLE * FROM zipd_pobill_head
          WHERE bill_head = 'BED CHARGES'
          AND ipd_bill = @lv_bill_no
          AND patient_id = @ls_admission-patient_id
          INTO @DATA(ls_pobillhead).
        APPEND ls_pobillhead TO lt_pobillhead.

        ls_pobillhead-ipd_bill = lv_bill_no.
        ls_pobillhead-patient_id = ls_admission-patient_id.

        ls_pobillhead-bill_head = 'BED CHARGES'.
        ls_pobillhead-bill_subhead = 'BED CHARGES'.
        ls_pobillhead-cuky = 'INR'.

        IF ls_ratestruct IS NOT INITIAL.
          ls_pobillhead-amount = ls_ratestruct-rate  * lv_excluded_days.
          ls_pobillhead-net_amount = ls_ratestruct-rate * lv_excluded_days.
        ENDIF.

*        COLLECT ls_pobillhead INTO lt_pobillhead.

*        DELETE zbill_head_item FROM TABLE @lt_patbillhead_del.
*        DELETE zipd_pobill_head FROM TABLE @lt_pobillhead_del.
        MODIFY zbill_head_item FROM TABLE @lt_patbillhead.
        MODIFY zipd_pobill_head FROM TABLE @lt_pobillhead.
        MODIFY zipd_fbill_hdr FROM TABLE @lt_patbill .
        MODIFY zipd_postingbill FROM TABLE @lt_pobill .
        SELECT SUM( net_amount ) FROM zbill_head_item
          WHERE ipd_bill = @lv_bill_no
          AND patient_id = @ls_admission-patient_id
          INTO @DATA(lv_gross_amt).
        lv_gross_amt = lv_gross_amt + ls_patbillhead-net_amount - lv_oldbedcharges.
        SELECT SINGLE * FROM zipd_fbill_hdr
          WHERE ipd_bill EQ @lv_bill_no
          INTO @DATA(ls_patbill).
        SELECT SINGLE * FROM zipd_postingbill
          WHERE ipd_bill EQ @lv_bill_no
          INTO @DATA(ls_pobill).
        ls_patbill-gross_amount =  lv_gross_amt .
        ls_patbill-befr_gross_amount =  lv_gross_amt .
        APPEND ls_patbill TO lt_ipd_patbill.
        CLEAR: ls_patbill.
        ls_pobill-gross_amount =  lv_gross_amt .
        ls_pobill-befr_gross_amount =  lv_gross_amt .
        APPEND ls_pobill TO lt_ipd_pobill.
        CLEAR: ls_pobill.
        MODIFY zipd_fbill_hdr FROM TABLE @lt_ipd_patbill.
        MODIFY zipd_postingbill FROM TABLE @lt_ipd_pobill.
        SELECT SINGLE * FROM zipd_bed
        WHERE adm_id = @ls_admission-adm_id
        AND patient_id = @ls_admission-patient_id
        INTO @DATA(ls_ipd_bed_hdr).

        ls_ipd_bed_hdr-bednetamount += ls_patbillhead-net_amount.
        MODIFY zipd_bed FROM @ls_ipd_bed_hdr.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

      ENDIF.
      CLEAR: lv_excluded_days.
    ELSE.
      DATA reported_doctor LIKE LINE OF reported-zhims_i_ipd_doc_visit_itm.
*      reported_doctor-%msg = new_message_with_text(
*                                                          severity = if_abap_behv_message=>severity-information
**                                                 severity = if_abap_behv_message=>severity-success
*                                         text       = |Bed calculation depends on doctor| ).
*      APPEND reported_doctor  TO reported-zhims_i_ipd_doc_visit_itm.
*      CLEAR: reported_doctor.
    ENDIF.

    "*********************************************************************************************
    SELECT * FROM zipd_doctor WHERE patient_id IS INITIAL OR adm_id IS INITIAL OR vdate IS INITIAL
     INTO TABLE @DATA(it_doc).
    DELETE zipd_doctor FROM TABLE @it_doc.

    SELECT * FROM zipd_doc_item WHERE patient_id IS INITIAL OR adm_id IS INITIAL OR vdate IS INITIAL
    INTO TABLE @DATA(it_item).
    DELETE zipd_doc_item FROM TABLE @it_item.

    "*********************************************************************************************


  ENDMETHOD.

ENDCLASS.


CLASS lhc_zhims_i_ipd_doc_visit_itm DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS sys_fields_item FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_doc_visit_itm~sys_fields_item.
    METHODS docfeesclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_doc_visit_itm~docfeesclassify.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_doc_visit_itm~calculatenetamt.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_doc_visit_itm~mandatory_field_check.
    METHODS canceldoctor FOR MODIFY
*      IMPORTING keys FOR ACTION zhims_i_ipd_doc_visit_itm~canceldoctor RESULT result.
      IMPORTING keys FOR ACTION zhims_i_ipd_doc_visit_itm~canceldoctor. " RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_doc_visit_itm RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_doc_visit_itm RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_doc_visit_itm RESULT result.
    METHODS docvisitfeesempty FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_doc_visit_itm~docvisitfeesempty.

ENDCLASS.

CLASS lhc_zhims_i_ipd_doc_visit_itm IMPLEMENTATION.

  METHOD sys_fields_item.



    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    DATA(lv_app) = 'NO'.


    READ ENTITY  IN LOCAL MODE zhims_i_ipd_doc_visit_itm
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(doc_visit)
    FAILED DATA(doc_visit_read_failed).


    MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit_itm
    UPDATE FIELDS ( vtime appvd ) WITH
    VALUE #( FOR visit IN doc_visit (

                   %key = visit-%key
                   %is_draft = visit-%is_draft
                   doc_visit_id = visit-doc_visit_id
*                   sdate = sys_date
                   vtime = systime_local
                   appvd = lv_app
                %control = VALUE #(

*                   sdate    = if_abap_behv=>mk-on
                   vtime    = if_abap_behv=>mk-on
                   appvd    = if_abap_behv=>mk-on
                  ) ) ).



*    DATA lt_adm TYPE TABLE OF zipd_adm.
*    SELECT SINGLE * FROM zipd_adm INTO @DATA(ls_adm).
*    ls_adm-adm_id = '999'.
*    lt_adm = VALUE #(  ( ls_adm ) ).
*    MODIFY zipd_adm FROM TABLE @lt_adm.



  ENDMETHOD.

  METHOD docfeesclassify.
*  DATA(obj_fees) = NEW zcl_billhead_api_handler(  ).

    DATA: lv_charge   TYPE zhims_i_ipd_doc_visit_itm-charge,
          lv_cuky     TYPE zhims_i_ipd_doc_visit_itm-cuky,
          lv_bed      TYPE zalloc_bed,
          lv_bedty    TYPE zchgbl_bed_typ,
          lv_ratetype TYPE zi_payer_bed_item-ratetype.
    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).

    DATA: lv_stime TYPE timezone,
          lv_etime TYPE zhims_i_ipd_doc_visit_itm-vtime.

*    GET TIME STAMP FIELD DATA(systime).
*    CONVERT TIME STAMP systime TIME ZONE stime INTO TIME DATA(lv_stime).
*    CONVERT TIME STAMP systime TIME ZONE etime INTO TIME DATA(lv_etime).

    lv_stime = '220000'.
    lv_etime = '060000'.

    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY  zhims_i_ipd_doc_visit_itm
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_item)
    ENTITY zhims_i_ipd_doc_visit ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_header).

    LOOP AT it_header INTO DATA(wa_header).
      LOOP AT it_item INTO DATA(wa_item).

*        SELECT * FROM zdoc_payer_rate
*        WHERE payer = @wa_header-payer
*        AND docid = @wa_item-doc_visit_id
*        INTO TABLE @DATA(it_doctor).
*
*        LOOP AT it_doctor INTO DATA(wa_mat).
*
*          IF wa_item-vtime GE lv_stime OR wa_item-vtime LE lv_etime.
*            wa_item-charge = wa_mat-rate * 2.
*            wa_item-cuky = wa_mat-cuky_field.
*          ELSE.
*            wa_item-charge = wa_mat-rate.
*            wa_item-cuky = wa_mat-cuky_field.
*          ENDIF.
*        ENDLOOP.

*****************************************change by Sudipta**********************************************************

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @wa_item-patient_id
        INTO @DATA(lv_location).

        SELECT SINGLE * FROM zipd_bed
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
        INTO @DATA(ls_bhdr).

*      SELECT MAX( sl_no ) FROM zipd_bed_item
*      WHERE adm_id = @wa_item-adm_id
*      AND patient_id = @wa_item-patient_id
**        AND todt GE @wa_header-vdate
*      AND todt GE @wa_item-vdate
*      AND todt LE @lv_date
*      INTO @DATA(max_sl).

        SELECT MAX( sl_no ) FROM zipd_bed_item   " changed on 09.04.25
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
*        AND todt GE @wa_header-vdate
        AND fromdt LE @wa_item-sdate
        AND ( todt GE @wa_item-sdate OR todt LT @wa_item-sdate )
        INTO @DATA(max_sl).

        SELECT SINGLE * FROM zipd_bed_item
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
*        AND todt GE @wa_header-vdate
*      AND todt GE @wa_item-vdate
*      AND todt LE @lv_date
        AND sl_no = @max_sl
        INTO @DATA(ls_bed).

        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @wa_item-adm_id
        AND patient_id = @wa_item-patient_id
        INTO @DATA(ls_payer). " payer fetching from Admission there Payer Uhid =  Payer Name, Payer id  = Payer Uhid

        SELECT SINGLE * FROM zpayer_rate_hd
         WHERE payer = @ls_payer-payer
         AND uhid = @ls_payer-payerid
*        AND name = @ls_payer-payeruhid
         INTO @DATA(ls_payhd).

        SELECT SINGLE * FROM zdoc_payer_rate
        WHERE payer = @ls_payhd-payer
        AND uhid = @ls_payhd-uhid
        AND docid = @wa_item-doc_visit_id
        AND validfo <= @wa_item-sdate             "changed for validate date range on 28.08.25
        AND validto >= @wa_item-sdate
        And location = @lv_location                    "Add location for Siliguri and Kolkata
        INTO @DATA(ls_doc_rate).

*****************************************************************************

*      SELECT SINGLE * FROM zbed_master
*       WHERE payer = @ls_payhd-payer
*       AND uhid = @ls_payhd-uhid
*       AND bedid = @ls_bed-changablebedid
*       INTO @DATA(ls_ratetype).

        IF ls_doc_rate IS INITIAL.
          SELECT SINGLE * FROM zdoc_payer_rate
          WHERE payer = @ls_payer-payer
          AND uhid IS INITIAL
          AND docid = @wa_item-doc_visit_id
          AND validfo <= @wa_item-sdate             "changed for validate date range on 28.08.25
          AND validto >= @wa_item-sdate
          And location = @lv_location                    "Add location for Siliguri and Kolkata
          INTO @ls_doc_rate.
        ENDIF.

**********************************************************************************

*     IF ls_bed-changablebedid IS NOT INITIAL.
*        lv_bed = ls_bed-changablebedid.
*        lv_bedty = ls_bed-changablebed.
        IF  ls_bed-todt LE wa_item-sdate .
*          OR ls_bed-todt LT wa_item-sdate .
          IF ls_bed-changablebedid IS NOT INITIAL. " change bed type on 07-04-25
            lv_bed = ls_bed-changablebedid.
            lv_bedty = ls_bed-changablebed.

            IF ls_bed-chgbl_rate_typ IS NOT INITIAL.
              lv_ratetype = to_upper( ls_bed-chgbl_rate_typ ).  "changed by sudipta on 30.07.25

            ELSE.
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payhd-payer
              AND uhid = @ls_payhd-uhid
              AND bedid = @ls_bed-changablebedid
              INTO @DATA(ls_ratetype).

              IF ls_ratetype IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
                SELECT SINGLE * FROM zbed_master
                WHERE payer = @ls_payer-payer
                AND uhid IS INITIAL
                AND bedid = @ls_bed-changablebedid
                INTO @ls_ratetype.
              ENDIF.

              lv_ratetype = to_upper( ls_ratetype-ratetype ).

            ENDIF.
            IF  lv_ratetype = 'ICU'.
              lv_charge = ls_doc_rate-icurate.
            ELSEIF lv_ratetype = 'GENERAL'.
              lv_charge = ls_doc_rate-rate.
            ELSEIF lv_ratetype = 'GENERAL CRIB'.
              lv_charge = ls_doc_rate-rate.
            ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
              lv_charge = ls_doc_rate-rate.
            ELSEIF lv_ratetype = 'DAY CARE'.
              lv_charge = ls_doc_rate-exerate.
            ELSEIF lv_ratetype = 'DOUBLE ROOM'.
              lv_charge = ls_doc_rate-dourate.
            ELSEIF lv_ratetype = 'SINGLE ROOM'.
              lv_charge = ls_doc_rate-sinrate.
            ELSEIF lv_ratetype = 'SUITE'.
              lv_charge = ls_doc_rate-suirate.
            ELSEIF lv_ratetype = 'ISOLATED WARD'.
              lv_charge = ls_doc_rate-isorate.
              """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
            ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
              lv_charge = ls_doc_rate-geisorate.
            ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
              lv_charge = ls_doc_rate-pvtisorate.
            ELSEIF lv_ratetype = 'NURSERY'.
              lv_charge = ls_doc_rate-nursrate.
            ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
              lv_charge = ls_doc_rate-paedwrdrate.
            ELSEIF lv_ratetype = 'PICU'.
              lv_charge = ls_doc_rate-picurate.
            ELSEIF lv_ratetype = 'NICU'.
              lv_charge = ls_doc_rate-nicurate.
            ELSEIF lv_ratetype = 'ICU LEVEL 1'.
              lv_charge = ls_doc_rate-iculrate.
            ELSEIF lv_ratetype = 'BURN UNIT'.
              lv_charge = ls_doc_rate-burnrate.
            ENDIF.
          ENDIF.

        ELSEIF ls_bed-presentbedid IS NOT INITIAL.
          lv_bed = ls_bed-presentbedid.
          lv_bedty = ls_bed-presentbed.

          IF ls_bed-pre_rate_typ IS NOT INITIAL.
            lv_ratetype = to_upper( ls_bed-pre_rate_typ ).  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payhd-payer
              AND uhid = @ls_payhd-uhid
              AND bedid = @ls_bed-presentbedid
              INTO @DATA(ls_ratetype2).

            IF ls_ratetype2 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_bed-presentbedid
              INTO @ls_ratetype2.
            ENDIF.

            lv_ratetype = to_upper( ls_ratetype2-ratetype ).

          ENDIF.

          IF  lv_ratetype = 'ICU'.
            lv_charge = ls_doc_rate-icurate.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'GENERAL CRIB'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'DAY CARE'.
            lv_charge = ls_doc_rate-exerate.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_doc_rate-dourate.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_doc_rate-sinrate.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_doc_rate-suirate.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_doc_rate-isorate.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_doc_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_doc_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_doc_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_doc_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_doc_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_doc_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_doc_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_doc_rate-burnrate.

          ENDIF.

*        ELSEIF ls_payer-chgbl_bed_typ IS NOT INITIAL.
***************************************************************************************************
        ELSEIF ls_payer-alloc_bed IS NOT INITIAL.
          lv_bed = ls_bhdr-bed_id.
          lv_bedty = ls_bhdr-bed_type.

          IF ls_payer-chgbl_rate_typ IS NOT INITIAL.
            lv_ratetype = to_upper( ls_payer-chgbl_rate_typ ).  "changed by sudipta on 30.07.25

          ELSE.
            SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payhd-payer
              AND uhid = @ls_payhd-uhid
              AND bedid = @ls_payer-alloc_bed
              INTO @DATA(ls_ratetype3).

            IF ls_ratetype3 IS INITIAL.           "Fetch rate type when bed is not maintain in child payer (08.05.25)
              SELECT SINGLE * FROM zbed_master
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND bedid = @ls_payer-alloc_bed
              INTO @ls_ratetype3.
            ENDIF.

*          lv_ratetype = to_upper( ls_payer-chgbl_bed_typ ).
            lv_ratetype = to_upper( ls_ratetype3-ratetype ).
**********************************************************************************************************8888
          ENDIF.

          IF  lv_ratetype = 'ICU'.
            lv_charge = ls_doc_rate-icurate.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'GENERAL CRIB'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
            lv_charge = ls_doc_rate-rate.
          ELSEIF lv_ratetype = 'DAY CARE'.
            lv_charge = ls_doc_rate-exerate.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_doc_rate-dourate.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_doc_rate-sinrate.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_doc_rate-suirate.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_doc_rate-isorate.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_doc_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_doc_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_doc_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_doc_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_doc_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_doc_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_doc_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_doc_rate-burnrate.
          ENDIF.

        ENDIF.

        IF wa_header-payer = 'ZTPC'         "Changed on 29.04.25
        OR wa_header-payer = 'ZTPA'
        OR wa_header-payer = 'ZPPN'
        OR wa_header-payer = 'ZIND'
        OR wa_header-payer = 'ZINS'.
          IF wa_item-vtime GE lv_stime OR wa_item-vtime LE lv_etime.
            wa_item-charge = lv_charge * 2.
            wa_item-cuky = 'INR'.
          ELSE.
            wa_item-charge = lv_charge.
            wa_item-cuky = 'INR'.
          ENDIF.
        ELSE.
          wa_item-charge = lv_charge.
          wa_item-cuky = 'INR'.
        ENDIF.

********************************************************************************************************************

        MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
        ENTITY zhims_i_ipd_doc_visit_itm
        UPDATE FIELDS ( charge cuky )
        WITH VALUE #( (         %key = wa_item-%key
                                %is_draft = wa_item-%is_draft

                                charge = wa_item-charge
                                cuky = 'INR'
                            %control = VALUE #(
                                charge    = if_abap_behv=>mk-on
                                cuky = if_abap_behv=>mk-on

                          ) ) ) .

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculatenetamt.

    DATA : it_doctor TYPE STANDARD TABLE OF zhims_i_ipd_doc_visit WITH UNIQUE SORTED KEY key COMPONENTS patient_id adm_id vdate.
    it_doctor = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING patient_id = patient_id adm_id = adm_id vdate = vdate  ).

    MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
      ENTITY zhims_i_ipd_doc_visit

      EXECUTE recalcnetamt
*      FROM CORRESPONDING #( keys ).
      FROM VALUE #( ( patient_id = keys[ 1 ]-patient_id ) ( adm_id = keys[ 1 ]-adm_id ) ( vdate = keys[ 1 ]-vdate )   ).

  ENDMETHOD.

  METHOD mandatory_field_check.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_doc_visit_itm.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_doc_visit_itm.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit_itm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_doc_visit_itm
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_doc_visit_itm.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_ipd_doc_visit_itm.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD canceldoctor.

    TYPES: BEGIN OF ty_total,
*             netprice  TYPE zhims_i_ipd_doc_visit-netamount,
             cancelamt TYPE zhims_i_ipd_doc_visit-cancelamt,
             cuky      TYPE zhims_i_ipd_doc_visit-cuky_field,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total.
    DATA : cancel TYPE zhims_i_ipd_doc_visit_itm-cancle.
    DATA : cancel_rsn TYPE zhims_i_ipd_doc_visit_itm-cancel_rsn.
    DATA : remarks TYPE zhims_i_ipd_doc_visit_itm-calremarks.

    DATA: lv_net    TYPE   zhims_i_ipd_doc_visit-netamount,
          lv_cancel TYPE zhims_i_ipd_doc_visit-cancelamt.

    DATA: wa_cancel TYPE zhims_i_ipd_doc_visit-cancelamt.

    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY  zhims_i_ipd_doc_visit
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_hdr).

    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY  zhims_i_ipd_doc_visit_itm
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_doctor).

    DATA(lt_keys) = keys.

    IF lt_keys IS NOT INITIAL.
      DATA(ls_key) = lt_keys[ 1 ].
      cancel = 'CANCEL'.
      cancel_rsn = ls_key-%param-cancel_reson.
      remarks    = ls_key-%param-remarks.

*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
      TRY.
          DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime1).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).
      TRY.
          DATA(username)   = cl_abap_context_info=>get_user_description( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
*    LOOP AT lt_keys INTO DATA(wa_doctor).
*      cancel_rsn = wa_doctor-%param-cancel_reson.
*      remarks = wa_doctor-%param-remarks.

      MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
      ENTITY zhims_i_ipd_doc_visit_itm
      UPDATE FIELDS ( cancle cancel_rsn calremarks candt cancelby )
         WITH VALUE #( FOR ls_item IN it_doctor (
                         %key         = ls_item-%key
                         %is_draft    = ls_item-%is_draft
                         cancle       =  cancel
                         cancel_rsn   = cancel_rsn
                         calremarks   = remarks
                         candt        = valid_date
                         cancelby     = username
                     %control = VALUE #(
                    cancle       = if_abap_behv=>mk-on
                    cancel_rsn   = if_abap_behv=>mk-on
                    calremarks   = if_abap_behv=>mk-on
                    candt        = if_abap_behv=>mk-on
                    cancelby     = if_abap_behv=>mk-on

                   ) ) )

                   FAILED DATA(can_failed)
                   REPORTED DATA(can_reported) .
*    ENDLOOP.
    ENDIF.
*    result = CORRESPONDING #( it_doctor ).

    LOOP AT it_hdr INTO DATA(ls_hdr).
      LOOP AT it_doctor INTO DATA(ls_doc).
*        IF ls_doc-cancle = 'CANCEL'.
        IF cancel IS NOT INITIAL.
          lv_cancel = ls_doc-charge.
        ELSE.
          lv_cancel = 0.
        ENDIF.
        APPEND VALUE #(
                          cancelamt = lv_cancel
                          cuky = 'INR'  )
            TO lt_total.

        CLEAR: lv_cancel.

        LOOP AT lt_total INTO DATA(ls_total).
          wa_cancel += ls_total-cancelamt.

        ENDLOOP.

        lv_net = ls_hdr-netamount - wa_cancel.

      ENDLOOP.
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit
    UPDATE FIELDS ( netamount cancelamt )
    WITH VALUE #(  (
                         %key         = ls_hdr-%key
                         %is_draft    = ls_hdr-%is_draft
                         netamount    =  lv_net
                         cancelamt   = wa_cancel

                     %control = VALUE #(
                    netamount       = if_abap_behv=>mk-on
                    cancelamt   = if_abap_behv=>mk-on

                    ) ) )

                   FAILED DATA(failed_error)
                   REPORTED DATA(reported_error) .

*    EXECUTE recalcNetAmt
*    FROM VALUE #( ( patient_id = keys[ 1 ]-patient_id ) ( adm_id = keys[ 1 ]-adm_id ) ( vdate = keys[ 1 ]-vdate )  ).
*    FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
          ENTITY  zhims_i_ipd_doc_visit_itm
          ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_doctor).
    LOOP AT it_doctor INTO DATA(wa_doctor).
      SELECT SINGLE * FROM zipd_discharge
       WHERE zpatientid = @wa_doctor-patient_id
       AND zadmissionid = @wa_doctor-adm_id
       INTO @DATA(ls_discharge).

      APPEND VALUE #(
        %tky = wa_doctor-%tky

         %action-canceldoctor  = COND #( WHEN wa_doctor-cancle IS INITIAL
                                        AND ls_discharge-zdischargeid IS INITIAL
                                        AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )

         %delete = COND #(  WHEN wa_doctor-cancle IS INITIAL
*                                   AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

         %update = COND #(  WHEN wa_doctor-cancle IS INITIAL
*                                   AND wa_doctor-%is_draft = if_abap_behv=>mk-off
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )


                  ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.

  ENDMETHOD.

  METHOD docvisitfeesempty.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_doc_visit_itm.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_doc_visit_itm.
    DATA lv_exqty TYPE i.
    DATA it_doctor TYPE STANDARD TABLE OF zipd_doc_item .
    DATA error_name TYPE sxco_ad_object_name.
    READ ENTITY IN LOCAL MODE
       zhims_i_ipd_doc_visit_itm ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_doctor).
    MOVE-CORRESPONDING lt_doctor TO it_doctor.
    SORT lt_doctor BY doc_visit_id.


    LOOP AT lt_doctor INTO DATA(ls_item)  .
      IF ls_item-charge LE 0.
        error_name =  'Amount'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = | Maintain the { ls_item-doc_visit_id } price | ).

        APPEND report_error  TO reported-zhims_i_ipd_doc_visit_itm.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_ipd_doc_visit_itm.
        CLEAR: failed_error.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_doc_visit DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_doc_visit RESULT result.
    METHODS payerfetch FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_doc_visit~payerfetch.
    METHODS recalcnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_doc_visit~recalcnetamt.
    METHODS createdoctorfees FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_doc_visit~createdoctorfees.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_doc_visit~mandatory_field.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_doc_visit RESULT result.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_doc_visit~calculatenetamt.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_doc_visit RESULT result.
    METHODS setsystemtime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_doc_visit~setsystemtime.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_doc_visit.
    METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_doc_visit\_item.

ENDCLASS.

CLASS lhc_zhims_i_ipd_doc_visit IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.


  METHOD earlynumbering_child.
    SELECT itemno, patient_id, adm_id, vdate FROM zipd_doc_itemdt
    FOR ALL ENTRIES IN @entities
    WHERE patient_id = @entities-patient_id
    AND adm_id = @entities-adm_id
    AND vdate = @entities-vdate
    INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE patient_id = @ls_final_key-patient_id
       AND adm_id = @ls_final_key-adm_id
       AND vdate = @ls_final_key-vdate
       INTO @DATA(lv_itemno).
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-itemno = lv_itemno.
        ls_item-adm_id = ls_final_key-adm_id.
        ls_item-patient_id = ls_final_key-patient_id.
        ls_item-vdate      = ls_final_key-vdate.

        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft  %key = ls_item-%key ) TO mapped-zhims_i_ipd_doc_visit_itm.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zipd_doctordt FIELDS vdate  INTO @DATA(vdate).
    SELECT SINGLE FROM zipd_doctor FIELDS vdate INTO @DATA(vdatedt).

    LOOP AT entities INTO DATA(entity).

      SELECT * FROM zipd_adm
      WHERE adm_id = @entity-adm_id
      INTO TABLE @DATA(lt_date).
      LOOP AT lt_date INTO DATA(ls_date).

*      DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
*      entity-vdate = sys_date.

        entity-vdate = ls_date-adm_date .
        IF entity-vdate IS INITIAL.
          entity-vdate = cl_abap_context_info=>get_system_date( ).
        ENDIF.
        APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
         TO mapped-zhims_i_ipd_doc_visit.

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD payerfetch.
    READ ENTITY  IN LOCAL MODE
      zhims_i_ipd_doc_visit
        ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(doc_visit)
       FAILED DATA(doc_visit_read_failed).
    LOOP AT doc_visit INTO DATA(wa_doc) .
      SELECT * FROM zipd_adm
           WHERE adm_id  = @wa_doc-adm_id
           AND patient_id = @wa_doc-patient_id
           INTO @DATA(lv_payer).

      ENDSELECT.
      MODIFY ENTITY IN LOCAL MODE
    zhims_i_ipd_doc_visit

   UPDATE
   FIELDS ( payer payeruhid ) WITH
     VALUE #( (

                   %key = wa_doc-%key
                   %is_draft = wa_doc-%is_draft
                   payer = lv_payer-payer
                   payeruhid = lv_payer-payeruhid
*                   vdate = lv_payer-eff_date
                %control = VALUE #(

                   payer    = if_abap_behv=>mk-on
                   payeruhid    = if_abap_behv=>mk-on
                  ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD recalcnetamt.

    TYPES: BEGIN OF ty_total,
             netprice  TYPE zhims_i_ipd_doc_visit-netamount,
             cancelamt TYPE zhims_i_ipd_doc_visit-cancelamt,
             cuky      TYPE zhims_i_ipd_doc_visit-cuky_field,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total.

    DATA: lv_net    TYPE   zhims_i_ipd_doc_visit-netamount,
          lv_cancel TYPE zhims_i_ipd_doc_visit-cancelamt.

    DATA: wa_net    TYPE   zhims_i_ipd_doc_visit-netamount,
          wa_cancel TYPE zhims_i_ipd_doc_visit-cancelamt.

    DATA temp_keys LIKE keys.
*    IF keys[ 1 ]-patient_id IS INITIAL AND keys[ 1 ]-adm_id IS INITIAL.
    IF keys IS NOT INITIAL.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on patient_id = keys[ 1 ]-patient_id adm_id = keys[ 2 ]-adm_id vdate = keys[ 3 ]-vdate ) ).
*    ELSE.
*      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on patient_id = keys[ 1 ]-patient_id adm_id = keys[ 1 ]-adm_id vdate = keys[ 1 ]-vdate ) ).
    ENDIF.

    READ ENTITY IN LOCAL MODE zhims_i_ipd_doc_visit ALL FIELDS WITH
    CORRESPONDING #( temp_keys )
    RESULT DATA(it_header).

    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit BY \_item  ALL FIELDS WITH
    CORRESPONDING #( it_header )
    RESULT DATA(it_item).


    LOOP AT it_header ASSIGNING FIELD-SYMBOL(<wa_header>).
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>) USING KEY entity
       WHERE patient_id = <wa_header>-patient_id
       AND adm_id = <wa_header>-adm_id
       AND vdate = <wa_header>-vdate
       AND charge IS NOT INITIAL.

        IF <wa_item>-cancle = 'CANCEL'.
          lv_cancel = <wa_item>-charge.
        ELSE.
          lv_net = <wa_item>-charge.
        ENDIF.

        APPEND VALUE #(   netprice = lv_net
                          cancelamt = lv_cancel
                          cuky = 'INR'  )
            TO lt_total.

        CLEAR: lv_net, lv_cancel.
      ENDLOOP.

      LOOP AT lt_total INTO DATA(ls_total).
        wa_net += ls_total-netprice.
        wa_cancel += ls_total-cancelamt.
        <wa_header>-cuky_field = 'INR'.
      ENDLOOP.

      <wa_header>-netamount = wa_net.
      <wa_header>-cancelamt = wa_cancel.

    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit
    UPDATE FIELDS ( netamount cancelamt cuky_field )
    WITH CORRESPONDING #( it_header ).

*   ENDLOOP.
  ENDMETHOD.

  METHOD createdoctorfees.
    DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_doc)
    ENTITY zhims_i_ipd_doc_visit_itm ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_doc_item).
    LOOP AT lt_doc INTO DATA(ls_doc_item).

      DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
            lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
            ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.

      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @ls_doc_item-adm_id INTO @DATA(ls_billhdr).
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = 'ZINV'  INTO @DATA(ls_spr_billhead).
      SELECT SINGLE * FROM zbill_head_item
       WHERE bill_head = @ls_spr_billhead-billhead
       AND bill_subhead = @ls_spr_billhead-subbillhead
       AND patient_id = @ls_billhdr-patient_id
      INTO @DATA(ls_bill_head_item).

      ls_bill_head-patient_id = ls_doc_item-patient_id.
      ls_bill_head-ipd_bill = ls_billhdr-ipd_bill.
      ls_bill_head-itm_no = ls_bill_head_item-itm_no.
      ls_bill_head-bill_head = ls_bill_head_item-bill_head.
      ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead    .
      ls_bill_head-amount =  ls_doc_item-netamount.
      ls_bill_head-net_amount =  ls_doc_item-netamount.
      CLEAR ls_bill_head-discount_per.
      ls_bill_head-cuky = 'INR'.
      IF ls_bill_head-bill_head IS NOT INITIAL.
        TRY.
            DATA(result) = obj_bill->billheadupdate( ls_bill_head = ls_bill_head  ).
          CATCH cx_static_check.
            "handle exception
        ENDTRY.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_field.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_doc_visit.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_doc_visit.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_doc_visit
                FROM VALUE #( ( %key = entity-%key  ) )
                REQUEST permission_request
                RESULT DATA(permission_result)
                FAILED DATA(failed_permission_result)
                REPORTED DATA(reported_permission_result).

      LOOP AT components_permission_request INTO component_permission_request.

        "permission result for instances (field ( features : instance ) MandFieldInstfeat;) is stored in an internal table.
        "So we have to retrieve the information for the current entity
        "whereas the global information (field ( mandatory ) MandFieldBdef;) is stored in a structure

        IF ( permission_result-instances[ KEY entity %key = entity-%key  ]-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory OR
             permission_result-global-%field-(component_permission_request-name) = if_abap_behv=>fc-f-mandatory ) AND
             entity-(component_permission_request-name) IS INITIAL.

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_doc_visit.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_ipd_doc_visit.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDDRVIST'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
*    IF requested_authorizations-%action-receipt = if_abap_behv=>mk-on.
    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
*    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
*      IF ls_auth-updateflag = abap_true.
*        result-%update =  if_abap_behv=>auth-allowed.
*      ELSE.
*        result-%update =  if_abap_behv=>auth-unauthorized .
*      ENDIF.
*    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD calculatenetamt.

*  MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
*    ENTITY zhims_i_ipd_doc_visit
*    EXECUTE recalcNetAmt
*    FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDDRVIST'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
      ENTITY zhims_i_ipd_doc_visit ALL FIELDS WITH
      CORRESPONDING #( keys ) RESULT DATA(lt_doc).
    IF lt_doc IS NOT INITIAL.

      DATA(ls_doc) = lt_doc[ 1 ].
      SELECT SINGLE * FROM zipd_discharge
      WHERE zpatientid = @ls_doc-patient_id
      AND zadmissionid = @ls_doc-adm_id
      INTO @DATA(ls_discharge).

      SELECT SINGLE * FROM zipd_doctor
      WHERE patient_id = @ls_doc-patient_id
      AND adm_id = @ls_doc-adm_id
      AND vdate = @ls_doc-vdate
      INTO @DATA(doc_db).

      APPEND VALUE #(
    %tky = ls_doc-%tky


   %action-edit  = COND #( WHEN (   ls_discharge-zdischargeid IS INITIAL
                                  AND ls_auth-updateflag = abap_true ) OR doc_db IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN (   ls_discharge-zdischargeid IS INITIAL
                                  AND ls_auth-updateflag = abap_true ) OR doc_db IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN (   ls_discharge-zdischargeid IS INITIAL
                                  AND ls_auth-deleteflag = abap_true ) OR doc_db IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    ) TO result.
    ENDIF.

  ENDMETHOD.

  METHOD setsystemtime.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_doc_visit, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_doc_visit,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_doc_visit.

*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
 ENTITY zhims_i_ipd_doc_visit  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(ipdoc)
 FAILED DATA(ipdoc_read_failed).


    MODIFY ENTITIES OF zhims_i_ipd_doc_visit IN LOCAL MODE
    ENTITY zhims_i_ipd_doc_visit
     UPDATE
     FIELDS ( sydate ) WITH
       VALUE #(  FOR ipddochd  IN ipdoc (
                     %key     = ipddochd-%key
                     %is_draft = ipddochd-%is_draft
                     patient_id = ipddochd-patient_id
                     sydate = sys_date
*                     sytime   = valid_time

                  %control = VALUE #(
*
                     sydate    = if_abap_behv=>mk-on
*                     sytime    = if_abap_behv=>mk-on

                    ) ) )
       MAPPED mapped_resp
       FAILED failed_resp
       REPORTED  reported_resp.
  ENDMETHOD.

ENDCLASS.
