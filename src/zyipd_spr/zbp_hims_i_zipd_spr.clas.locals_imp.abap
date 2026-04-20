CLASS lsc_zhims_i_zipd_spr DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.


ENDCLASS.

CLASS lsc_zhims_i_zipd_spr IMPLEMENTATION.

  METHOD save_modified.
    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: lt_bill_head_item TYPE TABLE OF zbill_head_item.

    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).
    DATA : lt_spr_hdr_final TYPE STANDARD TABLE OF zipd_spr.
    DATA : ls_spr_hdr_final TYPE zipd_spr.
    DATA : lt_spr_item_final TYPE STANDARD TABLE OF zipd_spr_item.
    DATA : ls_spr_item_final TYPE  zipd_spr_item.
    DATA :  lv_crtupd_flag TYPE c LENGTH 3.
    lv_crtupd_flag = 'CRT'.

    IF create-zhims_i_zipd_spr IS NOT INITIAL.
      LOOP AT create-zhims_i_zipd_spr INTO DATA(ls_crt_hdr).
        ls_spr_hdr_final-admissionid     = ls_crt_hdr-admid.
        ls_spr_hdr_final-adm_id          = ls_crt_hdr-admid.
        ls_spr_hdr_final-patientid       = ls_crt_hdr-patientid.
        ls_spr_hdr_final-manualrefno     = ls_crt_hdr-manualrefno.
        ls_spr_hdr_final-name            = ls_crt_hdr-name.
        ls_spr_hdr_final-payer           = ls_crt_hdr-payer.
        ls_spr_hdr_final-payeruhid       = ls_crt_hdr-payeruhid.
        ls_spr_hdr_final-prepareby       = ls_crt_hdr-prepareby.
        ls_spr_hdr_final-refby           = ls_crt_hdr-refby.
        ls_spr_hdr_final-sprno           = ls_crt_hdr-sprno.
        ls_spr_hdr_final-zdate           = ls_crt_hdr-zdate.
        ls_spr_hdr_final-zlastchanged    = ls_crt_hdr-zlastchanged.
        ls_spr_hdr_final-zlcllastchanged = ls_crt_hdr-zlcllastchanged.
        ls_spr_hdr_final-zsystdate       = ls_crt_hdr-zsystdate.
        ls_spr_hdr_final-zsysttime       = ls_crt_hdr-zsysttime.
        APPEND ls_spr_hdr_final TO lt_spr_hdr_final.
        CLEAR ls_spr_hdr_final.
      ENDLOOP.
    ENDIF.
    IF create-zhims_i_zipd_spr_item IS NOT INITIAL.
      lv_crtupd_flag = 'CRT'.
*      lt_spr_item_final = CORRESPONDING #( create-zhims_i_zipd_spr_item ).
      LOOP AT create-zhims_i_zipd_spr_item INTO DATA(ls_crt_item).
        ls_spr_item_final-adm_id           = ls_crt_item-admid.
        ls_spr_item_final-patientid        = ls_crt_item-patientid.
        ls_spr_item_final-payer            = ls_crt_item-payer.
        ls_spr_item_final-payeruhid        = ls_crt_item-payeruhid.
        ls_spr_item_final-amt              = ls_crt_item-amt.
        ls_spr_item_final-charge           = ls_crt_item-charge.
        ls_spr_item_final-cuky_field       = ls_crt_item-cukyfield.
        ls_spr_item_final-apprv            = ls_crt_item-apprv.
        ls_spr_item_final-boolean          = ls_crt_item-boolean.
        ls_spr_item_final-sprno            = ls_crt_item-sprno.
        ls_spr_item_final-slno             = ls_crt_item-slno.
        ls_spr_item_final-sarvpackage      = ls_crt_item-sarvpackage.
        ls_spr_item_final-zdate            = ls_crt_item-zdate.
        ls_spr_item_final-matgrp           = ls_crt_item-matgrp.
        ls_spr_item_final-matnr            = ls_crt_item-matnr.
        ls_spr_item_final-zqty             = ls_crt_item-zqty.
        ls_spr_item_final-remark           = ls_crt_item-remark.
        ls_spr_item_final-zlastchanged     = ls_crt_item-zlastchanged.
        ls_spr_item_final-zlcllastchanged  = ls_crt_item-zlcllastchanged.
        APPEND ls_spr_item_final TO lt_spr_item_final.
        CLEAR: ls_spr_item_final.
      ENDLOOP.
    ENDIF.
    IF update-zhims_i_zipd_spr IS NOT INITIAL.
      lv_crtupd_flag = 'UPD'.
      LOOP AT update-zhims_i_zipd_spr INTO DATA(ls_upd_hdr).
        ls_spr_hdr_final-admissionid     = ls_upd_hdr-admid.
        ls_spr_hdr_final-adm_id          = ls_upd_hdr-admid.
        ls_spr_hdr_final-patientid       = ls_upd_hdr-patientid.
        ls_spr_hdr_final-manualrefno     = ls_upd_hdr-manualrefno.
        ls_spr_hdr_final-name            = ls_upd_hdr-name.
        ls_spr_hdr_final-payer           = ls_upd_hdr-payer.
        ls_spr_hdr_final-payeruhid       = ls_upd_hdr-payeruhid.
        ls_spr_hdr_final-prepareby       = ls_upd_hdr-prepareby.
        ls_spr_hdr_final-refby           = ls_upd_hdr-refby.
        ls_spr_hdr_final-sprno           = ls_upd_hdr-sprno.
        ls_spr_hdr_final-zdate           = ls_upd_hdr-zdate.
        ls_spr_hdr_final-zlastchanged    = ls_upd_hdr-zlastchanged.
        ls_spr_hdr_final-zlcllastchanged = ls_upd_hdr-zlcllastchanged.
        ls_spr_hdr_final-zsystdate       = ls_upd_hdr-zsystdate.
        ls_spr_hdr_final-zsysttime       = ls_upd_hdr-zsysttime.
        APPEND ls_spr_hdr_final TO lt_spr_hdr_final.
        CLEAR ls_spr_hdr_final.
      ENDLOOP.
    ENDIF.
    IF update-zhims_i_zipd_spr_item IS NOT INITIAL.
*      lt_spr_item_final = CORRESPONDING #( update-zhims_i_zipd_spr_item ).
      LOOP AT update-zhims_i_zipd_spr_item INTO DATA(ls_upd_item).
        ls_spr_item_final-adm_id           = ls_upd_item-admid.
        ls_spr_item_final-patientid        = ls_upd_item-patientid.
        ls_spr_item_final-payer            = ls_upd_item-payer.
        ls_spr_item_final-payeruhid        = ls_upd_item-payeruhid.
        ls_spr_item_final-amt              = ls_upd_item-amt.
        ls_spr_item_final-charge           = ls_upd_item-charge.
        ls_spr_item_final-cuky_field       = ls_upd_item-cukyfield.
        ls_spr_item_final-apprv            = ls_upd_item-apprv.
        ls_spr_item_final-boolean          = ls_upd_item-boolean.
        ls_spr_item_final-sprno            = ls_upd_item-sprno.
        ls_spr_item_final-slno             = ls_upd_item-slno.
        ls_spr_item_final-sarvpackage      = ls_upd_item-sarvpackage.
        ls_spr_item_final-zdate            = ls_upd_item-zdate.
        ls_spr_item_final-matgrp           = ls_upd_item-matgrp.
        ls_spr_item_final-matnr            = ls_upd_item-matnr.
        ls_spr_item_final-zqty             = ls_upd_item-zqty.
        ls_spr_item_final-cancel_rsn       = ls_upd_item-cancelrsn.

        ls_spr_item_final-remark           = ls_upd_item-remark.
        ls_spr_item_final-zlastchanged     = ls_upd_item-zlastchanged.
        ls_spr_item_final-zlcllastchanged  = ls_upd_item-zlcllastchanged.
        APPEND ls_spr_item_final TO lt_spr_item_final.
        CLEAR: ls_spr_item_final.
      ENDLOOP.
    ENDIF.

*    lt_spr_item_upd = CORRESPONDING #( update-zhims_i_zipd_spr_item ).
    IF lt_spr_item_final IS NOT INITIAL.
      DATA(ls_spr_single) = lt_spr_item_final[ 1 ].
*     Fetching Admission Id & Bill No
*      SELECT SINGLE adm_id FROM zipd_spr_item WHERE
*      patientid = @ls_spr_single-patientid
*      AND sprno = @ls_spr_single-sprno
*      AND zdate = @ls_spr_single-zdate
*      INTO @DATA(lv_admid).
      DATA(lv_admid) = ls_spr_single-adm_id.
      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
      WHERE
      patient_id = @ls_spr_single-patientid
      AND adm_id = @lv_admid
*      AND zdate = @ls_spr_single-zdate
      INTO @DATA(lv_billno).

      SELECT SINGLE * FROM zipd_adm " Whole admission work area
      WHERE adm_id = @lv_admid
      AND patient_id = @ls_spr_single-patientid
      INTO @DATA(ls_admission).
      SELECT SINGLE * FROM zipd_discharge " Whole Discharge work area
      WHERE zadmissionid = @lv_admid
      AND zpatientid = @ls_spr_single-patientid
      INTO @DATA(ls_discharge).

*      SELECT SUM( amt ) FROM zipd_spr_item
*      WHERE patientid = @ls_spr_single-patientid
*      AND adm_id = @ls_spr_single-adm_id
*      INTO @DATA(lv_old_spr_amount).

*      DATA admitted_days TYPE i.
      DATA(today) = cl_abap_context_info=>get_system_date( ).
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      "   Admission Package  details:
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
      DATA lv_adm_dt TYPE zipd_adm_pack_hd-dbillfrom.
      DATA lv_end_dt TYPE zipd_adm_pack_hd-dbillfrom.
      lv_adm_dt =  ls_admission-eff_date .
      IF ls_discharge-zeffectdt IS NOT INITIAL.
        lv_end_dt = ls_discharge-zeffectdt .
      ELSE.
        lv_end_dt = today .
      ENDIF.

*     Fetching spr and dates Without Ipd Adm Package
      SELECT SINGLE * FROM zbill_head_item
      WHERE itm_no = ( SELECT MAX( itm_no ) FROM zbill_head_item
                       WHERE ipd_bill = @lv_billno
                       AND patient_id = @ls_spr_single-patientid
                       AND ipd_pack IS NOT INITIAL
                      )
      AND patient_id = @ls_spr_single-patientid
      AND ipd_bill = @lv_billno
      INTO @DATA(ls_billhead_itm).

      DATA lt_dates TYPE zcl_adm_pack_billhead_gen=>tt_date.
      DATA lt_excl_srvc_dates TYPE zcl_adm_pack_billhead_gen=>tt_date. " dates of excluded service
      DATA lt_dates_del TYPE zcl_adm_pack_billhead_gen=>tt_date.
      DATA lt_dates_exclude TYPE zcl_adm_pack_billhead_gen=>tt_date.

      DATA : lt_ipdadm_billhead TYPE STANDARD TABLE OF zipd_adm_pack_dt. " Final bill head for decidng create or update

      DATA : lt_ipdadm_subbillhead TYPE STANDARD TABLE OF zipd_adm_bill_sh. " Final Sub Bill Head for decidng create or update

      DATA : lt_ipdadm_service TYPE STANDARD TABLE OF zipd_adm_pck_srv.


      SELECT  * FROM zipd_adm_pack_hd
      WHERE patient_id = @ls_spr_single-patientid
      AND   adm_id = @lv_admid
      AND   admpack = @ls_billhead_itm-ipd_pack
      INTO TABLE @DATA(lt_adm_pack).
      DATA low_date TYPE zipd_adm_pack_hd-dbillfrom.
      DATA high_date TYPE zipd_adm_pack_hd-dbillfrom.
      IF lt_adm_pack IS NOT INITIAL.
        SELECT * FROM zipd_adm_bill_sh
          FOR ALL ENTRIES IN @lt_adm_pack
          WHERE patient_id = @lt_adm_pack-patient_id
          AND adm_id = @lt_adm_pack-adm_id
          APPENDING TABLE @lt_ipdadm_subbillhead.

        SELECT * FROM zipd_adm_pack_dt
        FOR ALL ENTRIES IN @lt_adm_pack
        WHERE patient_id = @lt_adm_pack-patient_id
        AND adm_id = @lt_adm_pack-adm_id
        APPENDING TABLE @lt_ipdadm_billhead.

        SELECT * FROM zipd_adm_pck_srv
        FOR ALL ENTRIES IN @lt_adm_pack
        WHERE patient_id = @lt_adm_pack-patient_id
        AND adm_id = @lt_adm_pack-adm_id
        APPENDING TABLE @lt_ipdadm_service.
        LOOP AT lt_adm_pack INTO DATA(ls_adm_pack).
          IF low_date IS INITIAL.
            low_date = lv_end_dt.
          ENDIF.
          IF high_date IS INITIAL.
            high_date = lv_adm_dt.
          ENDIF.

          IF ls_adm_pack IS NOT INITIAL.
*          DATA(ls_header) = ls_ipdadm_pack.
            IF  ls_adm_pack-validfrom LT low_date.
              low_date = ls_adm_pack-validfrom.
            ENDIF.
            IF  ls_adm_pack-validto GT high_date.
              high_date = ls_adm_pack-validto.
            ENDIF.

            """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
            " Remaining dates with out package
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
            IF low_date IS NOT INITIAL AND high_date IS NOT INITIAL.
              DATA(lt_dates_temp) = lo_billhead->collectdate(
                      adm_date = lv_adm_dt
                      discharge_date = lv_end_dt
                      low_date = low_date
                      high_date = high_date
                              ).
              IF lt_dates_temp IS NOT INITIAL.
                APPEND LINES OF lt_dates_temp TO lt_dates.
              ENDIF.
              CLEAR: lt_dates_temp[].
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Package included dates
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
              DATA(lt_dates_exclude_temp) = lo_billhead->excludedbillheaddate(
                      adm_date = low_date
                      discharge_date = high_date
                              ).
              IF lt_dates_exclude_temp IS NOT INITIAL.
                APPEND LINES OF lt_dates_exclude_temp TO lt_dates_exclude.
              ENDIF.
              CLEAR: lt_dates_exclude_temp[].
            ENDIF.
          ENDIF.
          CLEAR: low_date, high_date.
        ENDLOOP.
        SORT: lt_dates, lt_dates_exclude.
        DELETE ADJACENT DUPLICATES FROM lt_dates.
        DELETE ADJACENT DUPLICATES FROM lt_dates_exclude.
        DATA ls_date LIKE LINE OF lt_dates.
        LOOP AT lt_dates_exclude INTO DATA(ls_date_excl_del).
          ls_date = ls_date_excl_del.
          DELETE lt_dates WHERE table_line = ls_date.
          CLEAR: ls_date.
        ENDLOOP.

      ELSE.
        low_date = lv_end_dt.
        high_date = lv_adm_dt.

        lt_dates = lo_billhead->collectdate(
                                                          adm_date = lv_adm_dt
                                                          discharge_date = lv_end_dt
                                                          low_date = low_date
                                                          high_date = high_date ).
      ENDIF.
      IF ls_admission-adm_date IS NOT INITIAL.

        SELECT * FROM zipd_spr_item
        WHERE patientid = @ls_spr_single-patientid
        AND adm_id = @ls_spr_single-adm_id
        INTO TABLE @DATA(lt_old_spr_item).

        DATA ls_incl_dates LIKE LINE OF lt_dates.
        DATA: lt_ipd_table_dump TYPE TABLE OF zipd_table_dump,
              ls_ipd_table_dump TYPE zipd_table_dump.
        DATA: lt_pobh_spr TYPE TABLE OF zpobh_spr,
              ls_pobh_spr TYPE zpobh_spr.
        DATA: lt_patbh_spr TYPE TABLE OF zpatbh_spr,
              ls_patbh_spr TYPE zpatbh_spr.
*        DATA: lt_spr_item_expand TYPE TABLE OF zipd_spr_item,
*              ls_spr_item_expand TYPE zipd_spr_item.
        CLEAR: ls_date.

        LOOP AT lt_dates INTO ls_incl_dates.
          LOOP AT lt_spr_item_final INTO DATA(ls_spr_item) WHERE zdate = ls_incl_dates.
*     Creating BillHead Excl. IPD Package if Exists
            DELETE lt_old_spr_item
            WHERE slno = ls_spr_item-slno
            AND sprno = ls_spr_item-sprno
            AND adm_id = ls_spr_item-adm_id.
            IF ls_spr_item-matgrp IS INITIAL.
              SELECT SINGLE * FROM zvh_ser_mat
              WHERE material = @ls_spr_item-matnr
              INTO @DATA(ls_ser_mat1).
              IF ls_ser_mat1 IS NOT INITIAL.
                ls_spr_item-matgrp = CONV #( ls_ser_mat1-productgroup ).
              ELSE.
                SELECT SINGLE * FROM zvh_ser_mat
                  WHERE upper( materialdescription ) = @ls_spr_item-sarvpackage
                  INTO @ls_ser_mat1.
                ls_spr_item-matgrp = CONV #( ls_ser_mat1-productgroup ).
              ENDIF.

              ls_spr_item-matgrp = CONV #( ls_ser_mat1-productgroup ).
            ENDIF.
            lo_billhead->create_bill_head(
            EXPORTING
            iv_adm_id = lv_admid " ls_spr_item-adm_id
            iv_amount = ls_spr_item-amt
            iv_mtart  = ls_spr_item-matgrp
            IMPORTING
            es_bill_head_item = ls_bill_head_item

             ).
            IF ls_admission-adm_id IS NOT INITIAL.
              ls_ipd_table_dump-admid = ls_admission-adm_id.
              ls_ipd_table_dump-patientid = ls_spr_item-patientid.
              ls_ipd_table_dump-extrakey = ls_spr_item-sprno && '|' && ls_spr_item-slno.
              ls_ipd_table_dump-currentdate = ls_spr_item-zdate.
              ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
              ls_ipd_table_dump-matnr = ls_spr_item-matnr.
              ls_ipd_table_dump-matdesc = ls_spr_item-sarvpackage.
              ls_ipd_table_dump-matgrp = ls_spr_item-matgrp.
*            ls_ipd_table_dump-billhead = 'BED CHARGES'.
*            ls_ipd_table_dump-subbillhead = 'BED CHARGES'.
              ls_ipd_table_dump-payer = ls_admission-payer_cat.
              ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
              ls_ipd_table_dump-payername = ls_admission-payer.
              ls_ipd_table_dump-rate = ls_spr_item-amt.
*            ls_patbh_spr-cukyfield           = 'INR'.
* ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
              APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
              CLEAR : ls_ipd_table_dump.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Service Request for Posting Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_pobh_spr-patientid      = ls_spr_item-patientid.
              ls_pobh_spr-ipdbill        = ''.
              ls_pobh_spr-itmno          = ls_spr_item-slno.
              ls_pobh_spr-currentdate    = ls_spr_item-zdate.
              ls_pobh_spr-matnr          = ls_spr_item-matnr.
*            SELECT SINGLE * FROM zbm_serp_alias_i WHERE matnr = @ls_old_spr_item-matnr
*            INTO @DATA(ls_alias).
*            ls_patbh_spr-matalias       = ls_alias-spalias.
              ls_pobh_spr-admid          = ls_admission-adm_id.
              ls_pobh_spr-admissiondate  = ls_admission-eff_date.
              ls_pobh_spr-matdesc        = ls_spr_item-sarvpackage.
              ls_pobh_spr-matgrp         = ls_spr_item-matgrp.
              ls_pobh_spr-billhead       = ls_bill_head_item-bill_head.
              ls_pobh_spr-subbillhead    = ls_bill_head_item-bill_subhead.
              ls_pobh_spr-payercat       = ls_admission-payer_cat.
              ls_pobh_spr-payeruhid      = ls_admission-payeruhid.
              ls_pobh_spr-payername      = ls_admission-payer.
              ls_pobh_spr-cancelrsn      = ls_spr_item-cancel_rsn.
              ls_pobh_spr-rate           = ls_spr_item-charge.
              ls_pobh_spr-cukyfield           = 'INR'.
*              ls_ipd_table_dump-consumflag = ls_spr_item-vdate.
              APPEND ls_pobh_spr TO lt_pobh_spr.
              CLEAR : ls_pobh_spr.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Service Request for Patient Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_patbh_spr-patientid      = ls_spr_item-patientid.
              ls_patbh_spr-ipdbill        = ''.
              ls_patbh_spr-itmno          = ls_spr_item-slno.
              ls_patbh_spr-currentdate    = ls_spr_item-zdate.
              ls_patbh_spr-matnr          = ls_spr_item-matnr.
*              SELECT SINGLE * FROM zbm_serp_alias_i WHERE matnr = @ls_spr_item-matnr
*              INTO @DATA(ls_alias1). "comment by Anannya Halder 30.04.2025
              SELECT SINGLE payer FROM zbm_serp_alias WHERE payer = @ls_admission-payeruhid INTO @DATA(lv_payername).

              IF lv_payername IS NOT INITIAL.
                SELECT SINGLE spalias FROM zbm_serp_alias_i WHERE payer = @ls_admission-payeruhid AND matnr = @ls_spr_item-matnr
                INTO @DATA(alias).

              ELSE.
                SELECT SINGLE name FROM zpayer_rate_hd WHERE payer = @ls_admission-payer AND uhid IS INITIAL INTO @DATA(ratepayername).
                SELECT SINGLE spalias FROM zbm_serp_alias_i WHERE payer = @ratepayername AND matnr = @ls_spr_item-matnr
                INTO @alias.

              ENDIF.
              ls_patbh_spr-matalias       = alias.
              ls_patbh_spr-admid          = ls_admission-adm_id.
              ls_patbh_spr-admissiondate  = ls_admission-eff_date.
              ls_patbh_spr-matdesc        = ls_spr_item-sarvpackage.
              ls_patbh_spr-matgrp         = ls_spr_item-matgrp.
              ls_patbh_spr-billhead       = ls_bill_head_item-bill_head.
              ls_patbh_spr-subbillhead    = ls_bill_head_item-bill_subhead.
              ls_patbh_spr-payercat       = ls_admission-payer_cat.
              ls_patbh_spr-payeruhid      = ls_admission-payeruhid.
              ls_patbh_spr-payername      = ls_admission-payer.
              ls_patbh_spr-cancelrsn      = ls_spr_item-cancel_rsn.
              ls_patbh_spr-rate           = ls_spr_item-charge.
              ls_patbh_spr-cukyfield           = 'INR'.
*              ls_ipd_table_dump-consumflag = ls_spr_item-vdate.
              APPEND ls_patbh_spr TO lt_patbh_spr.
              CLEAR : ls_patbh_spr, alias.
            ENDIF.

            COLLECT ls_bill_head_item INTO lt_bill_head_item.
            CLEAR: ls_bill_head_item.
          ENDLOOP.

        ENDLOOP.

*      Old SPR Data

        LOOP AT lt_dates INTO ls_incl_dates.
          LOOP AT lt_old_spr_item INTO DATA(ls_old_spr_item) WHERE zdate = ls_incl_dates.
            IF ls_old_spr_item-matgrp IS INITIAL.
              SELECT SINGLE * FROM zvh_ser_mat
              WHERE material = @ls_old_spr_item-matnr
              INTO @DATA(ls_ser_mat).
              IF ls_ser_mat IS NOT INITIAL.
                ls_old_spr_item-matgrp = CONV #( ls_ser_mat-productgroup ).
              ELSE.
                SELECT SINGLE * FROM zvh_ser_mat
                  WHERE upper( materialdescription ) = @ls_old_spr_item-sarvpackage
                  INTO @ls_ser_mat.
                ls_old_spr_item-matgrp = CONV #( ls_ser_mat-productgroup ).
              ENDIF.
            ENDIF.

            lo_billhead->create_bill_head(
            EXPORTING
            iv_adm_id = lv_admid " ls_spr_item-adm_id
            iv_amount = ls_old_spr_item-amt
            iv_mtart  =  ls_old_spr_item-matgrp
            IMPORTING
            es_bill_head_item = ls_bill_head_item

             ).
            IF ls_admission-adm_id IS NOT INITIAL.
              ls_ipd_table_dump-admid = ls_admission-adm_id.
              ls_ipd_table_dump-patientid = ls_old_spr_item-patientid.
              ls_ipd_table_dump-extrakey = ls_old_spr_item-sprno && '|' && ls_old_spr_item-slno.
              ls_ipd_table_dump-currentdate = ls_old_spr_item-zdate.
              ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
              ls_ipd_table_dump-matnr = ls_old_spr_item-matnr.
              ls_ipd_table_dump-matdesc = ls_old_spr_item-sarvpackage.
              ls_ipd_table_dump-matgrp = ls_old_spr_item-matgrp.
              ls_ipd_table_dump-billhead = ls_bill_head_item-bill_head.
              ls_ipd_table_dump-subbillhead = ls_bill_head_item-bill_subhead.
              ls_ipd_table_dump-payer = ls_admission-payer_cat.
              ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
              ls_ipd_table_dump-payername = ls_admission-payer.
              ls_ipd_table_dump-rate = ls_old_spr_item-amt.

              APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
              CLEAR : ls_ipd_table_dump.

              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Service Request for Posting Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_pobh_spr-patientid      = ls_old_spr_item-patientid.
              ls_pobh_spr-ipdbill        = ''.
              ls_pobh_spr-itmno          = ls_old_spr_item-slno.
              ls_pobh_spr-currentdate    = ls_old_spr_item-zdate.
              ls_pobh_spr-matnr          = ls_old_spr_item-matnr.
*            SELECT SINGLE * FROM zbm_serp_alias_i WHERE matnr = @ls_old_spr_item-matnr
*            INTO @DATA(ls_alias).
*            ls_pobh_spr-alias = ls_alias-spalias.
              ls_pobh_spr-admid          = ls_admission-adm_id.
              ls_pobh_spr-admissiondate  = ls_admission-eff_date.
              ls_pobh_spr-matdesc        = ls_old_spr_item-sarvpackage.
              ls_pobh_spr-matgrp         = ls_old_spr_item-matgrp.
              ls_pobh_spr-billhead       = ls_bill_head_item-bill_head.
              ls_pobh_spr-subbillhead    = ls_bill_head_item-bill_subhead.
              ls_pobh_spr-payercat       = ls_admission-payer_cat.
              ls_pobh_spr-payeruhid      = ls_admission-payeruhid.
              ls_pobh_spr-payername      = ls_admission-payer.
              ls_pobh_spr-rate           = ls_old_spr_item-charge.
              ls_pobh_spr-cancelrsn           = ls_old_spr_item-cancel_rsn.
              ls_pobh_spr-cukyfield           = 'INR'.
*              ls_ipd_table_dump-consumflag = ls_spr_item-vdate.
              APPEND ls_pobh_spr TO lt_pobh_spr.
              CLEAR : ls_pobh_spr.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Service Request for Patient Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_patbh_spr-patientid      = ls_old_spr_item-patientid.
              ls_patbh_spr-ipdbill        = ''.
              ls_patbh_spr-itmno          = ls_old_spr_item-slno.
              ls_patbh_spr-currentdate    = ls_old_spr_item-zdate.
              ls_patbh_spr-matnr          = ls_old_spr_item-matnr.
              SELECT SINGLE * FROM zbm_serp_alias_i WHERE matnr = @ls_old_spr_item-matnr
              INTO @DATA(ls_alias).
              ls_patbh_spr-matalias       = ls_alias-spalias.
              ls_patbh_spr-admid          = ls_admission-adm_id.
              ls_patbh_spr-admissiondate  = ls_admission-eff_date.
              ls_patbh_spr-matdesc        = ls_old_spr_item-sarvpackage.
              ls_patbh_spr-matgrp         = ls_old_spr_item-matgrp.
              ls_patbh_spr-billhead       = ls_bill_head_item-bill_head.
              ls_patbh_spr-subbillhead    = ls_bill_head_item-bill_subhead.
              ls_patbh_spr-payercat       = ls_admission-payer_cat.
              ls_patbh_spr-payeruhid      = ls_admission-payeruhid.
              ls_patbh_spr-payername      = ls_admission-payer.
              ls_patbh_spr-rate           = ls_old_spr_item-charge.
              ls_patbh_spr-cancelrsn           = ls_old_spr_item-cancel_rsn.
              ls_patbh_spr-cukyfield           = 'INR'.
*              ls_ipd_table_dump-consumflag = ls_spr_item-vdate.
              APPEND ls_patbh_spr TO lt_patbh_spr.
              CLEAR : ls_patbh_spr.
            ENDIF.
            COLLECT ls_bill_head_item INTO lt_bill_head_item.
            CLEAR: ls_bill_head_item, ls_old_spr_item.
          ENDLOOP.
        ENDLOOP.
        DELETE ADJACENT DUPLICATES FROM lt_patbh_spr.
        DATA(lv_item) = CONV zitm_no( '' ).


        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded BillHead of Bed in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: lt_patbh_exclude TYPE TABLE OF zpatbh_exclude,
              ls_patbh_exclude TYPE zpatbh_exclude.
        DATA: lt_pobh_exclude TYPE TABLE OF zpobh_exclude,
              ls_pobh_exclude TYPE zpobh_exclude.
*                if lt_spr_item_final
        DATA: billhead_flg          TYPE abap_boolean,
              ls_ipd_final_billhead TYPE zfinalbillhead.
        billhead_flg = abap_false.
        SELECT * FROM zpatbh_exclude
        WHERE patientid = @ls_admission-patient_id
        AND ipdbill = @lv_billno
        INTO TABLE @DATA(lt_patbh_exclude_old).
        SELECT * FROM zpobh_exclude
        WHERE patientid = @ls_admission-patient_id
        AND ipdbill = @lv_billno
        INTO TABLE @DATA(lt_pobh_exclude_old).

        IF  lt_ipdadm_billhead IS NOT INITIAL.
          LOOP AT lt_ipdadm_billhead INTO DATA(ls_ipdadm_billhead).
            SELECT SINGLE * FROM zfinalbillhead
            WHERE billhead = @ls_ipdadm_billhead-bill_head
            INTO @ls_ipd_final_billhead.
            IF sy-subrc = 0.
              DELETE lt_patbh_exclude_old WHERE billhead = ls_ipdadm_billhead-bill_head.
              DELETE lt_pobh_exclude_old WHERE billhead = ls_ipdadm_billhead-bill_head.
              LOOP AT lt_spr_item_final INTO ls_spr_item_final.
                IF ls_spr_item_final-matgrp = ls_ipd_final_billhead-mtart.
                  ls_patbh_exclude-admid = lv_admid.
                  ls_patbh_exclude-ipdbill = lv_billno.
                  ls_patbh_exclude-itmno = ls_spr_item_final-slno.
                  ls_patbh_exclude-currentdate = ls_spr_item_final-zdate.
                  ls_patbh_exclude-matnr = ls_spr_item_final-matnr.
                  ls_patbh_exclude-matgrp = ls_spr_item_final-matgrp.
                  ls_patbh_exclude-matdesc = ls_spr_item_final-sarvpackage.
                  ls_patbh_exclude-admissiondate = ls_admission-adm_date.
                  ls_patbh_exclude-billhead = ls_ipd_final_billhead-billhead.
                  ls_patbh_exclude-subbillhead = ls_ipd_final_billhead-subbillhead.
                  ls_patbh_exclude-payercat = ls_admission-payer.
                  ls_patbh_exclude-payername = ls_admission-payeruhid.
                  ls_patbh_exclude-payeruhid = ls_admission-payerid.
                  ls_patbh_exclude-quan = 'EA'.
                  ls_patbh_exclude-cukyfield = 'INR'.
                  ls_patbh_exclude-zqty = ls_spr_item_final-zqty.
                  ls_patbh_exclude-rate = ls_spr_item_final-charge.
                  ls_patbh_exclude-amount = ls_spr_item_final-amt.
                  ls_patbh_exclude-cancelrsn      = ls_spr_item_final-cancel_rsn.
*                  ls_patbh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND ls_patbh_exclude TO lt_patbh_exclude.
                  CLEAR: ls_patbh_exclude.
                  ls_pobh_exclude-admid = lv_admid.
                  ls_pobh_exclude-ipdbill = lv_billno.
                  ls_pobh_exclude-itmno = ls_spr_item_final-slno.
                  ls_pobh_exclude-currentdate = ls_spr_item_final-zdate.
                  ls_pobh_exclude-matnr = ls_spr_item_final-matnr.
                  ls_pobh_exclude-matgrp = ls_spr_item_final-matgrp.
                  ls_pobh_exclude-matdesc = ls_spr_item_final-sarvpackage.
                  ls_pobh_exclude-admissiondate = ls_admission-adm_date.
                  ls_pobh_exclude-billhead = ls_ipd_final_billhead-billhead.
                  ls_pobh_exclude-subbillhead = ls_ipd_final_billhead-subbillhead.
                  ls_pobh_exclude-payercat = ls_admission-payer.
                  ls_pobh_exclude-payername = ls_admission-payeruhid.
                  ls_pobh_exclude-payeruhid = ls_admission-payerid.
                  ls_pobh_exclude-quan = 'EA'.
                  ls_pobh_exclude-cukyfield = 'INR'.
                  ls_pobh_exclude-zqty = ls_spr_item_final-zqty.
                  ls_pobh_exclude-rate = ls_spr_item_final-charge.
                  ls_pobh_exclude-amount = ls_spr_item_final-amt.
                  ls_pobh_exclude-cancelrsn = ls_spr_item_final-cancel_rsn.
*                  ls_patbh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND ls_pobh_exclude TO lt_pobh_exclude.
                  CLEAR: ls_pobh_exclude.
                ENDIF.
              ENDLOOP.
            ENDIF.
          ENDLOOP.
        ENDIF.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded Sub BillHead of Bed in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: subbillhead_flg TYPE abap_boolean.
        subbillhead_flg = abap_false.
        IF  lt_ipdadm_subbillhead IS NOT INITIAL.
          LOOP AT lt_ipdadm_subbillhead INTO DATA(ls_ipdadm_subbillhead).
            SELECT SINGLE * FROM zfinalbillhead
            WHERE subbillhead = @ls_ipdadm_subbillhead-bill_subhead
            INTO @ls_ipd_final_billhead.
            IF sy-subrc = 0.
              DELETE lt_patbh_exclude_old WHERE subbillhead = ls_ipdadm_subbillhead-bill_subhead.
              DELETE lt_pobh_exclude_old WHERE subbillhead = ls_ipdadm_subbillhead-bill_subhead.
              LOOP AT lt_spr_item_final INTO ls_spr_item_final.
                IF ls_spr_item_final-matgrp = ls_ipd_final_billhead-mtart.
                  ls_pobh_exclude-admid       = lv_admid.
                  ls_pobh_exclude-ipdbill     = lv_billno.
                  ls_pobh_exclude-itmno       = ls_spr_item_final-slno.
                  ls_pobh_exclude-currentdate = ls_spr_item_final-zdate.
                  ls_pobh_exclude-matnr       = ls_spr_item_final-matnr.
                  ls_pobh_exclude-matgrp      = ls_spr_item_final-matgrp.
                  ls_pobh_exclude-matdesc     = ls_spr_item_final-sarvpackage.
                  ls_pobh_exclude-admissiondate = ls_admission-adm_date.
                  ls_pobh_exclude-billhead    = ls_ipd_final_billhead-billhead.
                  ls_pobh_exclude-subbillhead = ls_ipd_final_billhead-subbillhead.
                  ls_pobh_exclude-payercat  = ls_admission-payer.
                  ls_pobh_exclude-payername = ls_admission-payeruhid.
                  ls_pobh_exclude-payeruhid = ls_admission-payerid.
                  ls_pobh_exclude-quan = 'EA'.
                  ls_pobh_exclude-cukyfield      = 'INR'.
                  ls_pobh_exclude-zqty      = ls_spr_item_final-zqty.
                  ls_pobh_exclude-rate      = ls_spr_item_final-charge.
                  ls_pobh_exclude-amount    = ls_spr_item_final-amt.
                  ls_pobh_exclude-cancelrsn    = ls_spr_item_final-cancel_rsn.
*                  ls_pobh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND ls_pobh_exclude TO lt_pobh_exclude.
                  CLEAR: ls_patbh_exclude.
                  ls_patbh_exclude-admid       = lv_admid.
                  ls_patbh_exclude-ipdbill     = lv_billno.
                  ls_patbh_exclude-itmno       = ls_spr_item_final-slno.
                  ls_patbh_exclude-currentdate = ls_spr_item_final-zdate.
                  ls_patbh_exclude-matnr       = ls_spr_item_final-matnr.
                  ls_patbh_exclude-matgrp      = ls_spr_item_final-matgrp.
                  ls_patbh_exclude-matdesc     = ls_spr_item_final-sarvpackage.
                  ls_patbh_exclude-admissiondate = ls_admission-adm_date.
                  ls_patbh_exclude-billhead    = ls_ipd_final_billhead-billhead.
                  ls_patbh_exclude-subbillhead = ls_ipd_final_billhead-subbillhead.
                  ls_patbh_exclude-payercat  = ls_admission-payer.
                  ls_patbh_exclude-payername = ls_admission-payeruhid.
                  ls_patbh_exclude-payeruhid = ls_admission-payerid.
                  ls_patbh_exclude-quan = 'EA'.
                  ls_patbh_exclude-cukyfield      = 'INR'.
                  ls_patbh_exclude-zqty      = ls_spr_item_final-zqty.
                  ls_patbh_exclude-rate      = ls_spr_item_final-charge.
                  ls_patbh_exclude-amount    = ls_spr_item_final-amt.
                  ls_patbh_exclude-cancelrsn    = ls_spr_item_final-cancel_rsn.
*                  ls_patbh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND ls_patbh_exclude TO lt_patbh_exclude.
                  CLEAR: ls_patbh_exclude.
                ENDIF.
              ENDLOOP.
            ENDIF.

          ENDLOOP.

        ENDIF.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded Service of Bed in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

        DATA: lv_excludesrv_dt TYPE zdate.
        IF  lt_ipdadm_service IS NOT INITIAL.
          LOOP AT lt_ipdadm_service INTO DATA(ls_ipdadm_service).
            SELECT SINGLE * FROM zfinalbillhead
            WHERE mtart = @ls_ipdadm_service-matgrp
            INTO @ls_ipd_final_billhead.
            IF sy-subrc = 0.
              DELETE lt_patbh_exclude_old WHERE matdesc = ls_ipdadm_service-service.
              DELETE lt_pobh_exclude_old WHERE matdesc = ls_ipdadm_service-service.
              LOOP AT lt_spr_item_final INTO ls_spr_item_final.
                IF ls_spr_item_final-matgrp    = ls_ipd_final_billhead-mtart.
                  ls_patbh_exclude-admid       = lv_admid.
                  ls_patbh_exclude-ipdbill     = lv_billno.
                  ls_patbh_exclude-itmno       = ls_spr_item_final-slno.
                  ls_patbh_exclude-currentdate = ls_spr_item_final-zdate.
                  ls_patbh_exclude-matnr       = ls_spr_item_final-matnr.
                  ls_patbh_exclude-matgrp      = ls_spr_item_final-matgrp.
                  ls_patbh_exclude-matdesc     = ls_spr_item_final-sarvpackage.
                  ls_patbh_exclude-admissiondate = ls_admission-adm_date.
                  ls_patbh_exclude-billhead    = ls_ipd_final_billhead-billhead.
                  ls_patbh_exclude-subbillhead = ls_ipd_final_billhead-subbillhead.
                  ls_patbh_exclude-payercat  = ls_admission-payer.
                  ls_patbh_exclude-payername = ls_admission-payeruhid.
                  ls_patbh_exclude-payeruhid = ls_admission-payerid.
                  ls_patbh_exclude-quan = 'EA'.
                  ls_patbh_exclude-cukyfield      = 'INR'.
                  ls_patbh_exclude-zqty      = ls_spr_item_final-zqty.
                  ls_patbh_exclude-rate      = ls_spr_item_final-charge.
                  ls_patbh_exclude-amount    = ls_spr_item_final-amt.
                  ls_patbh_exclude-cancelrsn    = ls_spr_item_final-cancel_rsn.
*                  ls_patbh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND ls_patbh_exclude TO lt_patbh_exclude.
                  CLEAR: ls_patbh_exclude.
                  ls_pobh_exclude-admid       = lv_admid.
                  ls_pobh_exclude-ipdbill     = lv_billno.
                  ls_pobh_exclude-itmno       = ls_spr_item_final-slno.
                  ls_pobh_exclude-currentdate = ls_spr_item_final-zdate.
                  ls_pobh_exclude-matnr       = ls_spr_item_final-matnr.
                  ls_pobh_exclude-matgrp      = ls_spr_item_final-matgrp.
                  ls_pobh_exclude-matdesc     = ls_spr_item_final-sarvpackage.
                  ls_pobh_exclude-admissiondate = ls_admission-adm_date.
                  ls_pobh_exclude-billhead    = ls_ipd_final_billhead-billhead.
                  ls_pobh_exclude-subbillhead = ls_ipd_final_billhead-subbillhead.
                  ls_pobh_exclude-payercat  = ls_admission-payer.
                  ls_pobh_exclude-payername = ls_admission-payeruhid.
                  ls_pobh_exclude-payeruhid = ls_admission-payerid.
                  ls_pobh_exclude-quan = 'EA'.
                  ls_pobh_exclude-cukyfield      = 'INR'.
                  ls_pobh_exclude-zqty      = ls_spr_item_final-zqty.
                  ls_pobh_exclude-rate      = ls_spr_item_final-charge.
                  ls_pobh_exclude-amount    = ls_spr_item_final-amt.
                  ls_pobh_exclude-cancelrsn    = ls_spr_item_final-cancel_rsn.
*                  ls_pobh_exclude-consumflag = ls_spr_item_final-c.
                  APPEND ls_pobh_exclude TO lt_pobh_exclude.
                  CLEAR: ls_pobh_exclude.
                ENDIF.
              ENDLOOP.
            ENDIF.
          ENDLOOP.
        ENDIF.

        CLEAR: ls_billhead_itm.
        LOOP AT lt_patbh_exclude INTO ls_patbh_exclude.
          ls_billhead_itm-patient_id = ls_patbh_exclude-patientid.
          ls_billhead_itm-ipd_bill = ls_patbh_exclude-ipdbill.
*          ls_billhead_itm-itm_no = ls_patbh_exclude-itmno.
          ls_billhead_itm-amount = ls_patbh_exclude-amount.
          IF ls_billhead_itm-amount IS INITIAL.
            ls_billhead_itm-amount = ls_patbh_exclude-rate * ls_patbh_exclude-zqty.
          ENDIF.
          ls_billhead_itm-bill_head = ls_patbh_exclude-billhead.
          ls_billhead_itm-bill_subhead = ls_patbh_exclude-subbillhead.
          ls_billhead_itm-net_amount = ls_billhead_itm-amount.
*          ls_billhead_itm-ipd_pack = ls_patbh_exclude-ipd_pack.
          COLLECT ls_billhead_itm INTO lt_bill_head_item.
          CLEAR: ls_billhead_itm.
        ENDLOOP.


        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " BillHead calculation
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

        LOOP AT lt_bill_head_item ASSIGNING FIELD-SYMBOL(<fs_billhead_item>).
*          **** Discount
          SELECT SINGLE * FROM zbillhead_disc
          WHERE billhead = @<fs_billhead_item>-bill_head
          AND subbillhead = @<fs_billhead_item>-bill_subhead
          AND payer = @ls_admission-payer
          AND payeruhid = @ls_admission-payerid
          INTO @DATA(ls_billhead_disc).

          IF ls_billhead_disc-discount IS INITIAL.
            SELECT SINGLE * FROM zbillhead_disc WHERE
            billhead = @<fs_billhead_item>-bill_head
            AND subbillhead = @<fs_billhead_item>-bill_subhead
            AND payer = @ls_admission-payer
            AND payeruhid IS INITIAL
            INTO @ls_billhead_disc.
          ENDIF.

          SELECT SINGLE * FROM zbill_head_item
          WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
          AND bill_head = @<fs_billhead_item>-bill_head
          AND bill_subhead = @<fs_billhead_item>-bill_subhead
          INTO @DATA(ls_bill_head_item_exist).

          IF sy-subrc IS INITIAL.
*        this is for update scenario
            <fs_billhead_item>-itm_no = ls_bill_head_item_exist-itm_no.
            <fs_billhead_item>-discount_per = ls_billhead_disc-discount.
            <fs_billhead_item>-discount_rs = <fs_billhead_item>-amount * ( ls_billhead_disc-discount / 100 ).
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
            <fs_billhead_item>-discount_per = ls_billhead_disc-discount.
            <fs_billhead_item>-discount_rs = <fs_billhead_item>-amount * ( ls_billhead_disc-discount / 100 ).
            <fs_billhead_item>-net_amount  = <fs_billhead_item>-amount - <fs_billhead_item>-discount_rs.
          ENDIF.
        ENDLOOP.

        MODIFY zbill_head_item FROM TABLE @lt_bill_head_item.
        MODIFY zipd_pobill_head FROM TABLE @lt_bill_head_item.
        MODIFY zipd_table_dump FROM TABLE @lt_ipd_table_dump.

        " Calculating Gross Amount
        SELECT SUM( net_amount ) FROM zbill_head_item
        WHERE ipd_bill = @lv_billno
        AND patient_id = @ls_admission-patient_id
        INTO @DATA(lv_gross_amount).
        DATA : lt_ipd_bill TYPE TABLE OF zipd_fbill_hdr.
        SELECT SINGLE * FROM zipd_fbill_hdr
          WHERE ipd_bill EQ @lv_billno
          INTO @DATA(ls_ipd_bill).
        ls_ipd_bill-gross_amount =  lv_gross_amount .
        ls_ipd_bill-befr_gross_amount =  lv_gross_amount .
        APPEND ls_ipd_bill TO lt_ipd_bill.
        CLEAR: ls_ipd_bill.
        MODIFY zipd_fbill_hdr FROM TABLE @lt_ipd_bill.
        " Calculating Gross Amount Posting Bill
        SELECT SINGLE ipd_bill FROM zipd_postingbill
          WHERE patient_id = @ls_spr_single-patientid
          AND adm_id = @ls_spr_single-adm_id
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
        LOOP AT lt_pobh_spr ASSIGNING FIELD-SYMBOL(<fs_pobh_spr>).
          <fs_pobh_spr>-ipdbill = lv_pobill_no.
        ENDLOOP.
        SORT: lt_pobh_spr BY currentdate DESCENDING.
        MODIFY zpobh_spr FROM TABLE @lt_pobh_spr.


        " Calculating Gross Amount Patient Bill
        SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
          WHERE patient_id = @ls_spr_single-patientid
          AND adm_id = @ls_spr_single-adm_id
          INTO @DATA(lv_patbill_no).
        SELECT SUM( net_amount ) FROM zbill_head_item
        WHERE ipd_bill = @lv_pobill_no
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
        LOOP AT lt_patbh_spr ASSIGNING FIELD-SYMBOL(<fs_patbh_spr>).
          <fs_patbh_spr>-ipdbill = lv_patbill_no.
          <fs_patbh_spr>-cukyfield = 'INR'.
        ENDLOOP.
        SORT lt_patbh_spr BY currentdate.
        SELECT * FROM zpatbh_spr
        WHERE ipdbill = @ls_ipd_patbill-ipd_bill
        INTO TABLE @DATA(lt_patbh_spr_del).
        DELETE zpatbh_spr FROM TABLE @lt_patbh_spr_del.
        MODIFY zpatbh_spr FROM TABLE @lt_patbh_spr.

        " Change Patient bill
        SELECT * FROM zpatbh_exclude
        WHERE ipdbill = @ls_ipd_patbill-ipd_bill
        INTO TABLE @DATA(lt_patbh_exclude_del).
        DELETE zpatbh_exclude FROM TABLE @lt_patbh_exclude_del.
        " Adding old data
        IF lt_patbh_exclude_old IS NOT INITIAL.
          APPEND LINES OF lt_patbh_exclude_old TO lt_patbh_exclude.
        ENDIF.
        SORT : lt_patbh_exclude BY currentdate DESCENDING.
        MODIFY zpatbh_exclude FROM TABLE @lt_patbh_exclude.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Change Posting Bill
        SELECT * FROM zpobh_exclude
        WHERE ipdbill = @ls_ipd_pobill-ipd_bill
        INTO TABLE @DATA(lt_pobh_exclude_del).
        DELETE zpobh_exclude FROM TABLE @lt_pobh_exclude_del.
        " Adding old data
        IF lt_pobh_exclude_old IS NOT INITIAL.
          APPEND LINES OF lt_pobh_exclude_old TO lt_pobh_exclude.
        ENDIF.
        SORT : lt_pobh_exclude BY currentdate DESCENDING.
        MODIFY zpobh_exclude FROM TABLE @lt_pobh_exclude.

      ENDIF.
    ENDIF.

    "----------------------------------------------------------------------
    " Start : Log Mechanism | Pritam Chattopadhyay
    "----------------------------------------------------------------------

    DATA: lt_zipd_spr_hdr  TYPE STANDARD TABLE OF zipd_spr,
          ls_zipd_spr_hdr  TYPE zipd_spr,
          lt_spr_hd_log    TYPE STANDARD TABLE OF zipd_spr_hd_log,
          ls_spr_hd_log    TYPE zipd_spr_hd_log,
          lt_zipd_spr_item TYPE STANDARD TABLE OF zipd_spr_item,
          ls_zipd_spr_item TYPE zipd_spr_item,
          lt_spr_itm_log   TYPE STANDARD TABLE OF zipd_spr_itm_log,
          ls_spr_itm_log   TYPE zipd_spr_itm_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_SPRLOG',      " Number range object as per rule (max 10 chars)
          lv_interval          TYPE c LENGTH 2 VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4 VALUE 2025,               " Set current year
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.
    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.

    lo_get_number = cl_numberrange_buffer=>get_instance( ).

    "---------------------------- CREATE -------------------------------
    " Handle creation of header logs
    IF create-zhims_i_zipd_spr IS NOT INITIAL.
      lt_zipd_spr_hdr = CORRESPONDING #( create-zhims_i_zipd_spr
                                        MAPPING
*                                        CLIENT         = CLIENT
                                        adm_id         = admid
                                        patientid      = patientid
                                        sprno          = sprno
                                        zdate          = zdate
                                        payerdes       = payerdes
                                        payer          = payer
                                        payeruhid      = payeruhid
*                                        ADMISSIONID    = ADMISSIONID
                                        name           = name
                                        manualrefno    = manualrefno
                                        ztime          = ztime
                                        zsystdate      = zsystdate
                                        zsysttime      = zsysttime
                                        refby          = refby
                                        prepareby      = prepareby
                                        attachment     = attachment
                                        mimetype       = mimetype
                                        filename       = filename
                                        clinicalhist   = clinicalhist
                                        zcreatedby     = zcreatedby
                                        zcreatedat     = zcreatedat
                                        zchngdby        = zchngdby
                                        zlcllastchanged = zlcllastchanged
                                        zlastchanged   = zlastchanged
                                      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error).
      ENDTRY.

      LOOP AT lt_zipd_spr_hdr INTO ls_zipd_spr_hdr.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_spr_hd_log.
        MOVE-CORRESPONDING ls_zipd_spr_hdr TO ls_spr_hd_log.
        ls_spr_hd_log-logid              = lv_number.
        ls_spr_hd_log-zchangedby         = sy-uname.
        ls_spr_hd_log-zchangeat          = ztime.
        ls_spr_hd_log-changing_operation = 'CREATE'.
        APPEND ls_spr_hd_log TO lt_spr_hd_log.
      ENDLOOP.

      IF lt_spr_hd_log IS NOT INITIAL.
        INSERT zipd_spr_hd_log FROM TABLE @lt_spr_hd_log.
      ENDIF.

      " Handle creation of item logs
      IF create-zhims_i_zipd_spr_item IS NOT INITIAL.
        lt_zipd_spr_item = CORRESPONDING #( create-zhims_i_zipd_spr_item
                                        MAPPING
*                                        CLIENT         = CLIENT
                                        patientid      = patientid
                                        adm_id         = admid
                                        sprno          = sprno
                                        zdate          = zdate
                                        slno           = slno
                                        bedno          = bedno
                                        bedtyp         = bedtyp
                                        payer          = payer
                                        payeruhid      = payeruhid
                                        payerdes       = payerdes
                                        quan_field     = quanfield
                                        matnr          = matnr
                                        sarvpackage    = sarvpackage
                                        matgrp         = matgrp
*                                        FORM           = FORM
                                        zqty           = zqty
                                        cuky_field     = cukyfield
                                        charge         = charge
                                        amt            = amt
                                        remark         = remark
                                        cancle         = cancle
                                        cancel_rsn     = cancelrsn
                                        calremarks     = calremarks
                                        candt          = candt
                                        cancelby       = cancelby
                                        boolean        = boolean
                                        apprv          = apprv
*                                        DISPLAY        = DISPLAY
*                                        ZADD           = ZADD
                                        doctorname     = doctorname
                                        doctorid       = doctorid
                                        zcreatedby     = zcreatedby
                                        zcreatedat     = zcreatedat
                                        zchngdby        = zchngdby
                                        zlcllastchanged = zlcllastchanged
                                        zlastchanged   = zlastchanged
                                      ).

        LOOP AT lt_zipd_spr_item INTO ls_zipd_spr_item.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_spr_itm_log.
          MOVE-CORRESPONDING ls_zipd_spr_item TO ls_spr_itm_log.
          ls_spr_itm_log-logid              = lv_number.
          ls_spr_itm_log-zchangedby         = sy-uname.
          ls_spr_itm_log-zchangeat          = ztime.
          ls_spr_itm_log-changing_operation = 'CREATE'.
          APPEND ls_spr_itm_log TO lt_spr_itm_log.
        ENDLOOP.

        IF lt_spr_itm_log IS NOT INITIAL.
          INSERT zipd_spr_itm_log FROM TABLE @lt_spr_itm_log.
        ENDIF.
      ENDIF.
    ENDIF.

    "---------------------------- UPDATE -------------------------------
    IF update-zhims_i_zipd_spr IS NOT INITIAL.
      lt_zipd_spr_hdr = CORRESPONDING #( update-zhims_i_zipd_spr
                                      MAPPING
*                                      CLIENT         = CLIENT
                                      adm_id         = admid
                                      patientid      = patientid
                                      sprno          = sprno
                                      zdate          = zdate
                                      payerdes       = payerdes
                                      payer          = payer
                                      payeruhid      = payeruhid
*                                      ADMISSIONID    = ADMISSIONID
                                      name           = name
                                      manualrefno    = manualrefno
                                      ztime          = ztime
                                      zsystdate      = zsystdate
                                      zsysttime      = zsysttime
                                      refby          = refby
                                      prepareby      = prepareby
                                      attachment     = attachment
                                      mimetype       = mimetype
                                      filename       = filename
                                      clinicalhist   = clinicalhist
                                      zcreatedby     = zcreatedby
                                      zcreatedat     = zcreatedat
                                      zchngdby        = zchngdby
                                      zlcllastchanged = zlcllastchanged
                                      zlastchanged   = zlastchanged
                                    ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_upd).
      ENDTRY.

      LOOP AT lt_zipd_spr_hdr INTO ls_zipd_spr_hdr.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_spr_hd_log.
        MOVE-CORRESPONDING ls_zipd_spr_hdr TO ls_spr_hd_log.
        ls_spr_hd_log-logid              = lv_number.
        ls_spr_hd_log-zchangedby         = sy-uname.
        ls_spr_hd_log-zchangeat          = ztime.
        ls_spr_hd_log-changing_operation = 'UPDATE'.
        APPEND ls_spr_hd_log TO lt_spr_hd_log.
      ENDLOOP.

      IF lt_spr_hd_log IS NOT INITIAL.
        INSERT zipd_spr_hd_log FROM TABLE @lt_spr_hd_log.
      ENDIF.

      IF update-zhims_i_zipd_spr_item IS NOT INITIAL.
        lt_zipd_spr_item = CORRESPONDING #( update-zhims_i_zipd_spr_item
                                      MAPPING
*                                      CLIENT         = CLIENT
                                      patientid      = patientid
                                      adm_id         = admid
                                      sprno          = sprno
                                      zdate          = zdate
                                      slno           = slno
                                      bedno          = bedno
                                      bedtyp         = bedtyp
                                      payer          = payer
                                      payeruhid      = payeruhid
                                      payerdes       = payerdes
                                      quan_field     = quanfield
                                      matnr          = matnr
                                      sarvpackage    = sarvpackage
                                      matgrp         = matgrp
*                                      FORM           = FORM
                                      zqty           = zqty
                                      cuky_field     = cukyfield
                                      charge         = charge
                                      amt            = amt
                                      remark         = remark
                                      cancle         = cancle
                                      cancel_rsn     = cancelrsn
                                      calremarks     = calremarks
                                      candt          = candt
                                      cancelby       = cancelby
                                      boolean        = boolean
                                      apprv          = apprv
*                                      DISPLAY        = DISPLAY
*                                      ZADD           = ZADD
                                      doctorname     = doctorname
                                      doctorid       = doctorid
                                      zcreatedby     = zcreatedby
                                      zcreatedat     = zcreatedat
                                      zchngdby        = zchngdby
                                      zlcllastchanged = zlcllastchanged
                                      zlastchanged   = zlastchanged
                                    ).

        LOOP AT lt_zipd_spr_item INTO ls_zipd_spr_item.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_spr_itm_log.
          MOVE-CORRESPONDING ls_zipd_spr_item TO ls_spr_itm_log.
          ls_spr_itm_log-logid              = lv_number.
          ls_spr_itm_log-zchangedby         = sy-uname.
          ls_spr_itm_log-zchangeat          = ztime.
          ls_spr_itm_log-changing_operation = 'UPDATE'.
          APPEND ls_spr_itm_log TO lt_spr_itm_log.
        ENDLOOP.

        IF lt_spr_itm_log IS NOT INITIAL.
          INSERT zipd_spr_itm_log FROM TABLE @lt_spr_itm_log.
        ENDIF.
      ENDIF.
    ENDIF.

    "---------------------------- DELETE -------------------------------
    IF delete-zhims_i_zipd_spr IS NOT INITIAL.
      lt_zipd_spr_hdr = CORRESPONDING #( delete-zhims_i_zipd_spr
                                      MAPPING
*                                      CLIENT         = CLIENT
                                      adm_id         = admid
                                      patientid      = patientid
                                      sprno          = sprno
                                      zdate          = zdate
*                                      PAYERDES       = PAYERDES
*                                      PAYER          = PAYER
*                                      PAYERUHID      = PAYERUHID
*                                      ADMISSIONID    = ADMISSIONID
*                                      NAME           = NAME
*                                      MANUALREFNO    = MANUALREFNO
*                                      ZTIME          = ZTIME
*                                      ZSYSTDATE      = ZSYSTDATE
*                                      ZSYSTTIME      = ZSYSTTIME
*                                      REFBY          = REFBY
*                                      PREPAREBY      = PREPAREBY
*                                      ATTACHMENT     = ATTACHMENT
*                                      MIMETYPE       = MIMETYPE
*                                      FILENAME       = FILENAME
*                                      CLINICALHIST   = CLINICALHIST
*                                      ZCREATEDBY     = ZCREATEDBY
*                                      ZCREATEDAT     = ZCREATEDAT
*                                      ZCHNGBY        = ZCHNGBY
*                                      ZLCLLASTCHANGED= ZLCLLASTCHANGED
*                                      ZLASTCHANGED   = ZLASTCHANGED
                                    ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_del).
      ENDTRY.

      LOOP AT lt_zipd_spr_hdr INTO ls_zipd_spr_hdr.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_spr_hd_log.
        MOVE-CORRESPONDING ls_zipd_spr_hdr TO ls_spr_hd_log.
        ls_spr_hd_log-logid              = lv_number.
        ls_spr_hd_log-zchangedby         = sy-uname.
        ls_spr_hd_log-zchangeat          = ztime.
        ls_spr_hd_log-changing_operation = 'DELETE'.
        APPEND ls_spr_hd_log TO lt_spr_hd_log.
      ENDLOOP.

      IF lt_spr_hd_log IS NOT INITIAL.
        INSERT zipd_spr_hd_log FROM TABLE @lt_spr_hd_log.
      ENDIF.

      IF delete-zhims_i_zipd_spr_item IS NOT INITIAL.
        lt_zipd_spr_item = CORRESPONDING #( delete-zhims_i_zipd_spr_item
                                      MAPPING
*                                      CLIENT         = CLIENT
                                      patientid      = patientid
                                      adm_id         = admid
                                      sprno          = sprno
                                      zdate          = zdate
                                      slno           = slno
*                                      BEDNO          = BEDNO
*                                      BEDTYP         = BEDTYP
*                                      PAYER          = PAYER
*                                      PAYERUHID      = PAYERUHID
*                                      PAYERDES       = PAYERDES
*                                      QUAN_FIELD     = QUAN_FIELD
*                                      MATNR          = MATNR
*                                      SARVPACKAGE    = SARVPACKAGE
*                                      MATGRP         = MATGRP
*                                      FORM           = FORM
*                                      ZQTY           = ZQTY
*                                      CUKY_FIELD     = CUKY_FIELD
*                                      CHARGE         = CHARGE
*                                      AMT            = AMT
*                                      REMARK         = REMARK
*                                      CANCLE         = CANCLE
*                                      CANCEL_RSN     = CANCEL_RSN
*                                      CALREMARKS     = CALREMARKS
*                                      CANDT          = CANDT
*                                      CANCELBY       = CANCELBY
*                                      BOOLEAN        = BOOLEAN
*                                      APPRV          = APPRV
*                                      DISPLAY        = DISPLAY
*                                      ZADD           = ZADD
*                                      DOCTORNAME     = DOCTORNAME
*                                      DOCTORID       = DOCTORID
*                                      ZCREATEDBY     = ZCREATEDBY
*                                      ZCREATEDAT     = ZCREATEDAT
*                                      ZCHNGBY        = ZCHNGBY
*                                      ZLCLLASTCHANGED= ZLCLLASTCHANGED
*                                      ZLASTCHANGED   = ZLASTCHANGED
                                    ).

        LOOP AT lt_zipd_spr_item INTO ls_zipd_spr_item.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_spr_itm_log.
          MOVE-CORRESPONDING ls_zipd_spr_item TO ls_spr_itm_log.
          ls_spr_itm_log-logid              = lv_number.
          ls_spr_itm_log-zchangedby         = sy-uname.
          ls_spr_itm_log-zchangeat          = ztime.
          ls_spr_itm_log-changing_operation = 'DELETE'.
          APPEND ls_spr_itm_log TO lt_spr_itm_log.
        ENDLOOP.

        IF lt_spr_itm_log IS NOT INITIAL.
          INSERT zipd_spr_itm_log FROM TABLE @lt_spr_itm_log.
        ENDIF.
      ENDIF.
    ENDIF.

    "----------------------------------------------------------------------
    " End : Log Mechanism | Pritam Chattopadhyay
    "----------------------------------------------------------------------

*    IF update-zhims_i_zipd_spr IS NOT INITIAL.
*      DATA: lt_zipd_spr_log TYPE STANDARD TABLE OF zipd_spr,
*            ls_spr_api_log  TYPE zspr_api_log.
*      lt_zipd_spr_log = CORRESPONDING #( create-zhims_i_zipd_spr
*                                        MAPPING
**                                        CLIENT         = CLIENT
*                                        adm_id         = admid
*                                        patientid      = patientid
*                                        sprno          = sprno
*                                        zdate          = zdate
*                                        payerdes       = payerdes
*                                        payer          = payer
*                                        payeruhid      = payeruhid
**                                        ADMISSIONID    = ADMISSIONID
*                                        name           = name
*                                        manualrefno    = manualrefno
*                                        ztime          = ztime
*                                        zsystdate      = zsystdate
*                                        zsysttime      = zsysttime
*                                        refby          = refby
*                                        prepareby      = prepareby
*                                        attachment     = attachment
*                                        mimetype       = mimetype
*                                        filename       = filename
*                                        clinicalhist   = clinicalhist
*                                        zcreatedby     = zcreatedby
*                                        zcreatedat     = zcreatedat
*                                        zchngdby        = zchngdby
*                                        zlcllastchanged = zlcllastchanged
*                                        zlastchanged   = zlastchanged
*                                      ).
*    ENDIF.
*
*    IF lt_zipd_spr_log IS NOT INITIAL.
*      LOOP AT lt_zipd_spr_log ASSIGNING FIELD-SYMBOL(<fs_log>).
*        ls_spr_api_log-client           = '100'.
*        ls_spr_api_log-adm_id           =  <fs_log>-adm_id.
*        ls_spr_api_log-patientid        =  <fs_log>-patientid.
*        ls_spr_api_log-sprno            =  <fs_log>-sprno.
*        ls_spr_api_log-zdate            =  <fs_log>-zdate.
*        ls_spr_api_log-ztime            =  <fs_log>-ztime.
**       ls_spr_api_log-system_date     =  .
**       ls_spr_api_log-system_time     =  <fs_log>-adm_id.
**       ls_spr_api_log-json            =  <fs_log>-adm_id.
*
*      ENDLOOP.
*
*
*      INSERT zspr_api_log FROM @ls_spr_api_log.
*    ENDIF.


  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zipd_spr DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 200000000,
               c_max TYPE i VALUE 299999999.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zipd_spr RESULT result.
    METHODS setsystemtime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr~setsystemtime.

    METHODS setsprdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr~setsprdate.
    METHODS payerclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr~payerclassify.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zipd_spr~mandatory_field_check.
*    METHODS PRINT FOR DETERMINE ON SAVE
*      IMPORTING KEYS FOR ZHIMS_I_ZIPD_SPR~PRINT.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zipd_spr RESULT result.
    METHODS get_global_features FOR GLOBAL FEATURES
      IMPORTING REQUEST requested_features FOR zhims_i_zipd_spr RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zipd_spr RESULT result.
    METHODS print_spr FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zipd_spr~print_spr.
    METHODS path_lab_api FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zipd_spr~path_lab_api.
    METHODS pathlabapi FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zipd_spr~pathlabapi.
    METHODS postsavemessage FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zipd_spr~postsavemessage.
    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE zhims_i_zipd_spr.              " RESULT RESULT.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zipd_spr.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zipd_spr\_child.

    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.


ENDCLASS.

CLASS lhc_zhims_i_zipd_spr IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.
  METHOD earlynumbering_create.

    SELECT SINGLE FROM zipd_spr FIELDS MAX( sprno )  INTO @DATA(id_max).
    SELECT SINGLE FROM zipd_sprdt FIELDS MAX( sprno )  INTO @DATA(id_max1).


    LOOP AT entities INTO DATA(entity).

      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF entity-%is_draft = if_abap_behv=>mk-on.
          IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
            id_max = id_max1.
            id_max += 1.
          ELSE.
            id_max += 1.
          ENDIF.
          """change on 13.05.25
          entity-sprno = id_max.
          APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key )
            TO mapped-zhims_i_zipd_spr.
        ELSE.
          CLEAR id_max.
          SELECT MAX( sprno ) FROM zipd_spr INTO @id_max.
          id_max += 1.
          TRY.
              DATA reported_patient LIKE LINE OF reported-zhims_i_zipd_spr.
              DATA failed_patient LIKE LINE OF failed-zhims_i_zipd_spr.
              "Instantiate lock object
              DATA(lock) = cl_abap_lock_object_factory=>get_instance( iv_name = 'EZSPR_IPD' ).

            CATCH cx_abap_lock_failure INTO DATA(exception).

          ENDTRY.
          CLEAR id_max.
          SELECT MAX( sprno ) FROM zipd_spr INTO @id_max.
          id_max += 1.
          entity-sprno = id_max.
          TRY.
              lock->enqueue(
                  it_parameter  = VALUE #( (  name = 'sprno' value = REF #( entity-sprno ) ) )
              ).
              entity-sprno = id_max.
              APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_zipd_spr.
            CATCH cx_abap_foreign_lock cx_abap_lock_failure.
              "handle exception
          ENDTRY.

*          DATA: lv_object TYPE c LENGTH 10  VALUE  'ZSPR_IPD'.
*          DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
*          DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
*                lv_year     TYPE n LENGTH 4 VALUE 2025.
*
*          DATA: lv_number            TYPE n LENGTH 20,
*                lv_returned_quantity TYPE n LENGTH 20.
*
*          TRY.
*
*              DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).
*
*              lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
*                                                                                     iv_interval          = lv_interval
*                                                                                     iv_quantity          = lv_quantity
**                                                                                       iv_ignore_buffer     = abap_true
**                                                                           iv_toyear   = lv_year
*                                                                           IMPORTING ev_number            = lv_number
*                                                                                     ev_returned_quantity = lv_returned_quantity
*                                                                                    ).
*              SHIFT  lv_number LEFT DELETING LEADING '0'.
*              entity-Sprno = lv_number.
*              APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_zipd_spr.
*
*
*            CATCH cx_number_ranges INTO DATA(lr_error).
*          ENDTRY.

        ENDIF.
      ENDIF.
*      entity-Zsystdate = sy-datum.
*      entity-Zsysttime = sy-uzeit.
*         APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_zipd_spr.
*         APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_zipd_spr.
    ENDLOOP.
    CLEAR id_max.
  ENDMETHOD.

  METHOD earlynumbering_cba_child.
*  DATA: lv_total_amt TYPE zamount.
    SELECT sprno AS sprno, patientid AS patientid, slno AS slno FROM zipd_spr_itemdt
  FOR ALL ENTRIES IN @entities
  WHERE patientid = @entities-patientid
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patientid
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-slno = lv_itemno.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key )
                        TO mapped-zhims_i_zipd_spr_item.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

*
  METHOD setsystemtime.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zipd_spr,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zipd_spr,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zipd_spr.
*    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(lv_date).

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(it_hdr)
     FAILED DATA(it_hdr_failed)..

    DATA: lv_sprdate TYPE zhims_i_zipd_spr-zdate.

    LOOP AT it_hdr INTO DATA(wa_hdr).
      SELECT * FROM zipd_adm
      WHERE patient_id = @wa_hdr-patientid
      AND adm_id = @wa_hdr-admid
      INTO TABLE @DATA(it_adm).

      SELECT * FROM zipd_discharge
      WHERE zpatientid  = @wa_hdr-patientid
      AND zadmissionid = @wa_hdr-admid
      INTO TABLE @DATA(it_dis).

      LOOP AT it_adm INTO DATA(ls_adm).
        IF wa_hdr-zdate GE ls_adm-adm_date.
          lv_sprdate = wa_hdr-zdate.
          LOOP AT it_dis INTO DATA(ls_dis).
            IF lv_sprdate LT ls_dis-zdate.
              lv_sprdate = wa_hdr-zdate.
            ELSE.
              lv_sprdate = 0.
            ENDIF.
          ENDLOOP.
        ELSE.
          lv_sprdate = 0.
        ENDIF.

        MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
        ENTITY zhims_i_zipd_spr
        UPDATE FIELDS ( zdate ztime zsystdate zsysttime )
        WITH VALUE #(
                      ( %key = wa_hdr-%key
                        %is_draft = wa_hdr-%is_draft

*                        Zdate = lv_date
                        ztime = valid_time
                        zsystdate = lv_date
                        zsysttime = valid_time
                        %control = VALUE #(

*                       Zdate        = if_abap_behv=>mk-on
                       ztime        = if_abap_behv=>mk-on
                       zsystdate    = if_abap_behv=>mk-on
                       zsysttime    = if_abap_behv=>mk-on
                      ) ) )
         MAPPED mapped_resp
         FAILED failed_resp
         REPORTED  reported_resp.

      ENDLOOP.
    ENDLOOP.
    CLEAR: it_hdr.

  ENDMETHOD.


  METHOD setsprdate.

  ENDMETHOD.

  METHOD payerclassify.

*    DATA: lv_payer TYPE zhims_i_zipd_spr-Payer,
*          lv_puhid TYPE zhims_i_zipd_spr-Payeruhid,
*          lv_pdes  TYPE  zhims_i_zipd_spr-Payerdes.

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr).

    LOOP AT lt_spr INTO DATA(ls_spr).
      SELECT SINGLE * FROM zipd_adm
      WHERE
*      patient_id = @ls_spr-patientid
       adm_id = @ls_spr-admid
      INTO @DATA(lt_adm).
      " Comented By rajib 25-01-2025
*      SELECT SINGLE * FROM zpayer_rate_hd
*      WHERE payer = @lt_adm-payer
*      AND name = @lt_adm-payeruhid
*      INTO @DATA(lt_payer).

      MODIFY ENTITY IN LOCAL MODE
      zhims_i_zipd_spr

     UPDATE
     FIELDS ( payer payeruhid payerdes name ) WITH
       VALUE #( (
                  %key = ls_spr-%key
                  %is_draft = ls_spr-%is_draft
                     payer = lt_adm-payer
                     payeruhid = lt_adm-payerid
                     payerdes = lt_adm-payeruhid
                     name = lt_adm-full_name
                  %control = VALUE #(

                     payer     = if_abap_behv=>mk-on
                     payeruhid = if_abap_behv=>mk-on
                     payerdes  = if_abap_behv=>mk-on
                     name     = if_abap_behv=>mk-on
                    ) ) ).


    ENDLOOP.
  ENDMETHOD.

  METHOD mandatory_field_check.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zipd_spr.
    DATA reported_patient LIKE LINE OF reported-zhims_i_zipd_spr.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zipd_spr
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zipd_spr.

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

          APPEND reported_patient  TO reported-zhims_i_zipd_spr.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD __json2abap.
    DATA(lo_input_struct)   = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = ir_input_data ) ).
    DATA(lo_target_struct)  = CAST cl_abap_structdescr( cl_abap_structdescr=>describe_by_data( p_data = cr_abap_data ) ).
    LOOP AT lo_input_struct->components ASSIGNING FIELD-SYMBOL(<ls_component>).
      IF line_exists( lo_target_struct->components[ name = <ls_component>-name ] ).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE ir_input_data TO FIELD-SYMBOL(<field_in_data>).
        ASSIGN COMPONENT <ls_component>-name OF STRUCTURE cr_abap_data TO FIELD-SYMBOL(<field_out_data>).
        IF lo_target_struct->components[ name = <ls_component>-name ]-type_kind = cl_abap_typedescr=>typekind_xstring.
          <field_out_data> = cl_web_http_utility=>decode_x_base64( <field_in_data>->* ).
        ELSE.
          <field_out_data> = <field_in_data>->*.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDSERV'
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
    IF  requested_authorizations-%action-edit = if_abap_behv=>mk-on.
      IF ls_auth-updateflag = abap_true.
        result-%update =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%update =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF."


  ENDMETHOD.

  METHOD get_global_features.

  ENDMETHOD.

  METHOD get_instance_features.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""Start
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_spr)
          ENTITY  zhims_i_zipd_spr BY \_child
            ALL FIELDS WITH CORRESPONDING #( keys )
          RESULT DATA(lt_items).

    LOOP AT lt_spr INTO DATA(ls_header).
      DATA(lv_already_triggered) = abap_false.
      DATA(lv_has_active_items)  = abap_false.

      " 2. Check items belonging to this specific header
      LOOP AT lt_items INTO DATA(ls_item)
           WHERE sprno = ls_header-sprno.

        " Skip Cancelled items
        IF ls_item-cancle = 'CANCEL'.
          CONTINUE.
        ENDIF.

        lv_has_active_items = abap_true.

        " Check if ANY item is already sent ('X')
        " If yes, we consider the API "Already Triggered" for this request
        IF ls_item-boolean = 'X'.
          lv_already_triggered = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      DATA(lv_state) = if_abap_behv=>fc-o-disabled.

      IF lv_already_triggered = abap_false
         AND lv_has_active_items = abap_true
         AND ( ls_header-manualrefno NE 'X' AND ls_header-manualrefno NE 'x' )
         AND ls_header-%is_draft = if_abap_behv=>mk-off. " Disable if Draft
        lv_state = if_abap_behv=>fc-o-enabled.
      ENDIF.
    ENDLOOP. "End""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""30-12-2025 Anannya Halder

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDSERV'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    LOOP AT  lt_spr INTO DATA(ls_spr).
*      DATA(ls_spr) = lt_spr[ 1 ].
      SELECT SINGLE * FROM zipd_discharge
      WHERE zpatientid = @ls_spr-patientid
      AND zadmissionid = @ls_spr-admid
      INTO @DATA(ls_discharge).

      SELECT SINGLE * FROM zipd_spr_item
      WHERE patientid = @ls_spr-patientid
      AND adm_id = @ls_spr-admid
      AND sprno = @ls_spr-sprno
      INTO @DATA(ls_spr_item).

      APPEND VALUE #(
    %tky = ls_spr-%tky

   %assoc-_child  = COND #( WHEN ls_auth_seritem-createflag = abap_true
                              AND ls_spr_item IS INITIAL
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )

   %action-edit  = COND #( WHEN ls_discharge-zdischargeid IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
    %action-print_spr  = COND #( WHEN ls_spr-%is_draft = if_abap_behv=>mk-off
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN ls_discharge-zdischargeid IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %delete = COND #(  WHEN ls_discharge-zdischargeid IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
   %action-pathlabapi = lv_state "______________________________________30-12-2025 Anannya Halder


    ) TO result.

    ENDLOOP.
*    ENDIF.
  ENDMETHOD.

  METHOD print_spr.

    TYPES: BEGIN OF ty_spr_item,

             srv_pkg    TYPE zipd_spr_item-sarvpackage,
             qty        TYPE zipd_spr_item-zqty,
             srv_typ    TYPE zipd_spr_item-service_tag,
             sample_typ TYPE zipd_srv_req-sample_type,
             remarks    TYPE zipd_spr_item-remark,
*             PATIENTID       TYPE  ZIPD_SPR_ITEM-PATIENTID,
*             ADM_ID          TYPE  ZIPD_SPR_ITEM-ADM_ID,
*             SPRNO           TYPE  ZIPD_SPR_ITEM-SPRNO,
*             ZDATE           TYPE  ZIPD_SPR_ITEM-ZDATE,
*             SLNO            TYPE  ZIPD_SPR_ITEM-SLNO,
*             PAYER           TYPE  ZIPD_SPR_ITEM-PAYER,
*             PAYERUHID       TYPE  ZIPD_SPR_ITEM-PAYERUHID,
*             QUAN_FIELD      TYPE  ZIPD_SPR_ITEM-QUAN_FIELD,
*             MATNR           TYPE  ZIPD_SPR_ITEM-MATNR,
*             SARVPACKAGE     TYPE  ZIPD_SPR_ITEM-SARVPACKAGE,
*             MATGRP          TYPE  ZIPD_SPR_ITEM-MATGRP,
*             FORM            TYPE  ZIPD_SPR_ITEM-FORM,
*             ZQTY            TYPE  ZIPD_SPR_ITEM-ZQTY,
*             CUKY_FIELD      TYPE  ZIPD_SPR_ITEM-CUKY_FIELD,
*             CHARGE          TYPE  ZIPD_SPR_ITEM-CHARGE,
*             AMT             TYPE  ZIPD_SPR_ITEM-AMT,
*             REMARK          TYPE  ZIPD_SPR_ITEM-REMARK,
*             BOOLEAN         TYPE  ZIPD_SPR_ITEM-BOOLEAN,
*             APPRV           TYPE  ZIPD_SPR_ITEM-APPRV,
*             ZLCLLASTCHANGED TYPE  ZIPD_SPR_ITEM-ZLCLLASTCHANGED,
*             ZLASTCHANGED    TYPE  ZIPD_SPR_ITEM-ZLASTCHANGED,
           END OF ty_spr_item.

    TYPES: BEGIN OF ty_xml,

             static_id    TYPE zipd_spr-filename,
             req_no       TYPE zipd_spr-sprno,
             req_date     TYPE zipd_spr-zdate,
             patient_name TYPE zipd_spr-name,
             patient_id   TYPE zipd_spr-patientid,
             inp_no       TYPE zipd_spr-adm_id,
*             bed_no       TYPE zbed_id ,Commented on 24.06.2025
             bed_no       TYPE c LENGTH 40,
             gender       TYPE zgender,
             age          TYPE c LENGTH 25 , "ZAGE,
*               COLL_CALL TYPE ZIPD_SPR-
*               COLL_TIME TYPE ZIPD_SPR-
*               COLL_BY TYPE ZIPD_SPR-
             rec_time     TYPE zipd_spr-ztime,
*               REC_BY TYPE ZIPD_SPR-
*               TEST_TIME TYPE ZIPD_SPR-
*               TESTED_BY TYPE ZIPD_SPR-
             payer        TYPE zipd_spr-payer,
             payerdes     TYPE zipd_spr-payerdes,
             date_of_adm  TYPE zadm_date,
             ref_by       TYPE zipd_spr-refby,
*             Added on 15.01.2026 ANANNYA
             payer_cat    TYPE string,
*             Added on 28.05.2025 FA
             clinicalhist TYPE zipd_spr-clinicalhist,
*               HIST_DIAG_PROV TYPE ZIPD_SPR-
             spr_item     TYPE STANDARD TABLE OF ty_spr_item WITH NON-UNIQUE DEFAULT KEY,
             createdby    TYPE string,
             date         TYPE string,
             time         TYPE string,

*             ADM_ID          TYPE     ZIPD_SPR-ADM_ID,
*             PATIENTID       TYPE     ZIPD_SPR-PATIENTID,
*             SPRNO           TYPE     ZIPD_SPR-SPRNO,
*             ZDATE           TYPE     ZIPD_SPR-ZDATE,
*             PAYERDES        TYPE     ZIPD_SPR-PAYERDES,
*             PAYER           TYPE     ZIPD_SPR-PAYER,
*             PAYERUHID       TYPE     ZIPD_SPR-PAYERUHID,
*             ADMISSIONID     TYPE     ZIPD_SPR-ADMISSIONID,
*             NAME            TYPE     ZIPD_SPR-NAME,
*             MANUALREFNO     TYPE     ZIPD_SPR-MANUALREFNO,
*             ZTIME           TYPE     ZIPD_SPR-ZTIME,
*             ZSYSTDATE       TYPE     ZIPD_SPR-ZSYSTDATE,
*             ZSYSTTIME       TYPE     ZIPD_SPR-ZSYSTTIME,
*             REFBY           TYPE     ZIPD_SPR-REFBY,
*             PREPAREBY       TYPE     ZIPD_SPR-PREPAREBY,
*             ATTACHMENT      TYPE     ZIPD_SPR-ATTACHMENT,
*             MIMETYPE        TYPE     ZIPD_SPR-MIMETYPE,
*             FILENAME        TYPE     ZIPD_SPR-FILENAME,
*             ZLCLLASTCHANGED TYPE     ZIPD_SPR-ZLCLLASTCHANGED,
*             ZLASTCHANGED    TYPE     ZIPD_SPR-ZLASTCHANGED,
*             SPR_ITEM        TYPE STANDARD TABLE OF TY_SPR_ITEM WITH NON-UNIQUE DEFAULT KEY,
*             row2       TYPE STANDARD TABLE OF ty_item2 WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

*    TYPES: TT_SPR_ITEM TYPE STANDARD TABLE OF TY_SPR_ITEM WITH NON-UNIQUE DEFAULT KEY.
    DATA: lv_bed      TYPE zhims_i_zipd_spr_item-bedno,
          lv_bedty    TYPE zhims_i_zipd_spr_item-bedtyp,
          wa_spr_item TYPE ty_spr_item,
          it_spr_item TYPE STANDARD TABLE OF ty_spr_item.
*          ROW1        TYPE STANDARD TABLE OF TY_SPR_ITEM.

    TYPES :
      BEGIN OF ty_schema_body,
        xsd_schema  TYPE xstring,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body,
      BEGIN OF ty_schema_body_in,
        xsd_schema  TYPE string,
        schema_name TYPE c LENGTH 30,
        note        TYPE c LENGTH 280,
      END OF ty_schema_body_in,
      BEGIN OF ty_template_body,
        xdp_template        TYPE xstring,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body,
      BEGIN OF ty_template_body_in,
        xdp_template        TYPE string,
        template_name       TYPE c LENGTH 30,
        description         TYPE c LENGTH 280,
        note                TYPE c LENGTH 280,
        locale              TYPE c LENGTH 6,
        language            TYPE c LENGTH 280,
        master_language     TYPE c LENGTH 280,
        business_area       TYPE c LENGTH 280,
        business_department TYPE c LENGTH 280,
      END OF ty_template_body_in,
      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history,
      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form TYPE ty_form_body.
    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template TYPE ty_template_body.
    DATA: rs_template_rcpt TYPE ty_template_body.

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.



    DATA(obj_class) = NEW zdate_to_age(  ).
*      lv_cdate = sys_date.

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY zhims_i_zipd_spr  ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(lt_spr_pdf)           "Service Package Request
       FAILED DATA(lt_spr_pdf_failed).

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
 ENTITY zhims_i_zipd_spr BY \_child
 ALL FIELDS WITH CORRESPONDING #( lt_spr_pdf )
 RESULT DATA(lt_spr_item_pdf)
 FAILED DATA(lt_spr_item_pdf_failed).
    "__________________________________________________________________________________Start
    LOOP AT lt_spr_pdf ASSIGNING FIELD-SYMBOL(<fs_header_check>).

      DATA(lv_already_triggered) = abap_false.
      DATA(lv_has_active_items)  = abap_false.

      LOOP AT lt_spr_item_pdf ASSIGNING FIELD-SYMBOL(<fs_item_check>) WHERE sprno = <fs_header_check>-sprno.

        " Ignore Cancelled items
        IF <fs_item_check>-cancle = 'CANCEL'.
          CONTINUE.
        ENDIF.

        lv_has_active_items = abap_true.

        " If ANY item is sent ('X'), we consider the API triggered and allow print
        IF <fs_item_check>-boolean = 'X'.
          lv_already_triggered = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF lv_has_active_items = abap_true AND lv_already_triggered = abap_false.
        APPEND VALUE #( %tky = <fs_header_check>-%tky ) TO failed-zhims_i_zipd_spr.
        APPEND VALUE #(
        %tky = <fs_header_check>-%tky
        %msg = new_message_with_text(
                 severity = if_abap_behv_message=>severity-error
                 text     = 'Please click "POST" first.'
               )
      ) TO reported-zhims_i_zipd_spr.
        APPEND VALUE #(
          %tky = <fs_header_check>-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Print not allowed.'
                 )
        ) TO reported-zhims_i_zipd_spr.

        RETURN. " Exit the method immediately
      ENDIF.
    ENDLOOP.
    " --------------------------------------------------END 30-12-2025 Anannya Halder
    LOOP AT lt_spr_pdf ASSIGNING FIELD-SYMBOL(<fs_spr_pdf>).
      SELECT SINGLE zgender, zage, full_name, adm_date, alloc_bed
      FROM zipd_adm
      WHERE adm_id EQ @<fs_spr_pdf>-admid INTO ( @DATA(lv_gender), @DATA(lv_age), @DATA(lv_fname), @DATA(adm_date), @DATA(alloc_bed) ).

      SELECT SINGLE ztitle, zfname, zmname, zlname, zpatient_id, customerid, zgender, zdob, zage, zage_unit, zcreatedat FROM zpatient_reg
      WHERE customerid EQ @<fs_spr_pdf>-patientid
      INTO @DATA(ls_pat_reg).

      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
      WHERE customerid EQ @<fs_spr_pdf>-patientid
      INTO @DATA(lv_location).

*      SELECT MAX( changablebedid )
*      FROM zipd_bed_item
*      WHERE adm_id EQ @<fs_spr_pdf>-admid INTO @DATA(lv_bed1).
*
*      SELECT SINGLE presentbed FROM zipd_bed_item  WHERE adm_id EQ @<fs_spr_pdf>-admid AND changablebedid EQ @lv_bed1
*      INTO @DATA(lv_unit).
*
*      IF lv_bed1 IS INITIAL.
*        SELECT SINGLE bed_id
*        FROM zipd_bed
*        WHERE adm_id EQ @<fs_spr_pdf>-admid INTO @DATA(lv_bed).
*      ENDIF.
*SELECT SINGLE zfname, zmname, zlname FROM zpatient_reg
*        WHERE customerid EQ @<fs_phar_pdf>-zpatientid INTO ( @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname)  ).
*      IF <fs_phar_pdf>-zcuststatus = 'IPD PATIEN'.
*        CONCATENATE lv_fname lv_mname lv_lname INTO wa_xml_ipd-pat_name SEPARATED BY space.
      SELECT SINGLE * FROM zipd_bed
              WHERE adm_id = @<fs_spr_pdf>-admid
              AND patient_id = @<fs_spr_pdf>-patientid
              INTO @DATA(ls_bhdr).

*        SELECT MAX( sl_no ) FROM zipd_bed_item
*        WHERE adm_id = @ls_spr_item-admid
*        AND patient_id = @ls_spr_item-patientid
*        AND todt GE @ls_spr-zdate
*        AND todt LE @lv_date
*        INTO @DATA(max_sl).

      SELECT MAX( sl_no ) FROM zipd_bed_item      "Changed By Sudipta- 17.03.25
      WHERE adm_id = @<fs_spr_pdf>-admid
      AND patient_id = @<fs_spr_pdf>-patientid
      AND fromdt LE @<fs_spr_pdf>-zdate
      AND ( todt GE @<fs_spr_pdf>-zdate OR todt LT @<fs_spr_pdf>-zdate )
      INTO @DATA(max_sl).

      SELECT SINGLE * FROM zipd_bed_item
      WHERE adm_id = @<fs_spr_pdf>-admid
      AND patient_id = @<fs_spr_pdf>-patientid
      AND sl_no = @max_sl
      INTO @DATA(ls_bed).

      IF ls_bed-todt LE <fs_spr_pdf>-zdate AND ls_bed-sl_no <> '3301'.
        IF ls_bed-changablebedid IS NOT INITIAL. " change bed type on 07-04-25
          lv_bed = ls_bed-changablebedid.
          lv_bedty = ls_bed-changablebed.
        ENDIF.
      ELSEIF ls_bed-presentbedid IS NOT INITIAL AND ls_bed-sl_no <> '3301'.
        lv_bed = ls_bed-presentbedid.
        lv_bedty = ls_bed-presentbed.
      ELSEIF alloc_bed IS NOT INITIAL.
        lv_bed = ls_bhdr-bed_id.
        lv_bedty = ls_bhdr-bed_type.
      ENDIF.
********************************** Age Calculation ************************************
      obj_class->date_to_age( EXPORTING i_from_date = ls_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF ls_pat_reg-zdob IS INITIAL.
        SHIFT ls_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE ls_pat_reg-zage ls_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.

      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
*          CONCATENATE E_YEAR 'Years' E_MONTH 'Months' E_DAY 'Days' INTO WA_XML-AGE SEPARATED BY SPACE.
          CONCATENATE e_year 'Years' e_month 'Months' INTO wa_xml-age SEPARATED BY space.

        ENDIF.
      ENDIF.

      SHIFT lv_age LEFT DELETING LEADING '0'.
      wa_xml-static_id    = ' '.
      wa_xml-req_no       = <fs_spr_pdf>-sprno.
      wa_xml-req_date     = <fs_spr_pdf>-zdate.
      "Changed By Anannya Halder 16-06-2025
      CONCATENATE ls_pat_reg-ztitle ls_pat_reg-zfname ls_pat_reg-zmname ls_pat_reg-zlname INTO wa_xml-patient_name SEPARATED BY space.
*      wa_xml-patient_name = <fs_spr_pdf>-name.       "Command By Anannya Halder 16-06-2025
      wa_xml-patient_id   = <fs_spr_pdf>-patientid.
      wa_xml-inp_no       = <fs_spr_pdf>-admid.
*      IF lv_bed1 IS NOT INITIAL.
*        wa_xml-bed_no       =  | { lv_unit } | && |(| && lv_bed1 && |)|.
*      ELSEIF lv_bed IS NOT INITIAL.
*        wa_xml-bed_no       = lv_bed.
*      ENDIF.
      wa_xml-bed_no = | { lv_bedty } | && |(| && lv_bed && |)|.
      wa_xml-gender       = lv_gender.
*      WA_XML-AGE          = LV_AGE.
      wa_xml-rec_time     = <fs_spr_pdf>-ztime.
      wa_xml-payer        = <fs_spr_pdf>-payer.
      wa_xml-payerdes     = <fs_spr_pdf>-payerdes.
      wa_xml-date_of_adm  = adm_date.
      wa_xml-ref_by       = <fs_spr_pdf>-refby.
      IF  <fs_spr_pdf>-payer =  'ZCGH' .
        wa_xml-payer_cat = 'CGHS'.
      ELSEIF <fs_spr_pdf>-payer =  'ZCOR'.
        wa_xml-payer_cat = 'Corporate'.
      ELSEIF <fs_spr_pdf>-payer =  'ZIND'.
        wa_xml-payer_cat = 'SELF'.
      ELSEIF <fs_spr_pdf>-payer =  'ZINS'.
        wa_xml-payer_cat = 'Insurance'.
      ELSEIF <fs_spr_pdf>-payer =  'ZTPA'.
        wa_xml-payer_cat = 'TPA'.
      ELSEIF <fs_spr_pdf>-payer =  'ZTPC'.
        wa_xml-payer_cat = 'TPA Corporate'.
      ELSEIF <fs_spr_pdf>-payer =  'ZWBH'.
        wa_xml-payer_cat = 'WBHS'.
      ELSEIF <fs_spr_pdf>-payer =  'ZPPN'.
        wa_xml-payer_cat = 'PPN'.
      ELSE.
        wa_xml-payer_cat =  ''.
      ENDIF.

      wa_xml-clinicalhist = <fs_spr_pdf>-clinicalhist.


      IF <fs_spr_pdf>-zcreatedby IS NOT INITIAL.
        SELECT SINGLE personfullname FROM i_businessuserbasic WHERE userid = @<fs_spr_pdf>-zcreatedby  INTO @wa_xml-createdby.
      ENDIF.

      wa_xml-date = <fs_spr_pdf>-zsystdate.
      wa_xml-time = <fs_spr_pdf>-zsysttime.

      SHIFT wa_xml-age LEFT DELETING LEADING '0'.

    ENDLOOP.


    LOOP AT lt_spr_item_pdf ASSIGNING FIELD-SYMBOL(<fs_spr_item_pdf>)
    WHERE cancle NE 'CANCEL'.

      wa_spr_item-srv_pkg   = <fs_spr_item_pdf>-sarvpackage.
      SELECT SINGLE sample_type FROM zipd_srv_req
      WHERE upper( material ) = @<fs_spr_item_pdf>-matnr
      INTO @wa_spr_item-sample_typ.
      wa_spr_item-srv_typ   = <fs_spr_item_pdf>-servicetypetag.
      wa_spr_item-qty       = <fs_spr_item_pdf>-zqty.
      wa_spr_item-remarks   = <fs_spr_item_pdf>-remark.
*
      APPEND wa_spr_item TO it_spr_item.
*      APPEND WA_SPR_ITEM TO ROW1.
      CLEAR: wa_spr_item.

    ENDLOOP.

    IF wa_xml IS NOT INITIAL.
      MOVE-CORRESPONDING it_spr_item TO wa_xml-spr_item.
*    ELSE.
*      MOVE-CORRESPONDING IT_SPR_ITEM TO wa_xml-ipd_item.
    ENDIF.

    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
                                  ( name = 'x-csrf-token' value = 'fetch' )
                                  ).

    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    CALL TRANSFORMATION zyipd_spr SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).


        " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
        DATA(http_status_code) = http_response->get_status( ).
        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).


        DATA(cookies) = http_response->get_cookies(  ).
        DATA(http_response_body) =  http_response->get_text( ).

        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                              ( name = 'x-csrf-token' value =  x_csrf_token )
                              ).
        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
        ENDLOOP.
        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        "set request method and execute request
        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
        DATA(lv_response) = lo_web_http_response->get_text( ).
        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.

    SPLIT lv_response AT ',' INTO TABLE DATA(itab).

    LOOP AT itab INTO DATA(ls_tab).

      IF sy-tabix EQ 1.
        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
*        subtract 1 from W_LEN.
        DATA(lv_token) = ls_tab+0(w_len).
*        DATA(Bearer_token) = 'Bearer' <token>
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.


**********************************************************************
*                           Call Adobe Form
**********************************************************************

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_SPR' ).

        "create HTTP client by destination
        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .

        "adding headers
        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
        lo_web_http_request2->set_header_fields( VALUE #(
        (  name = if_web_http_header=>authorization value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = if_web_http_header=>accept value = 'application/json' )
         ) ).

        "set request method and execute request
        TRY.
            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error.
            "handle exception
        ENDTRY.
        DATA(lv_response2) = lo_web_http_response2->get_text( ).


        DATA lr_data TYPE REF TO data.
        lr_data = /ui2/cl_json=>generate(
          json = lv_response2
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data IS BOUND.
          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
          __json2abap(
            EXPORTING
              ir_input_data = <data>
            CHANGING
              cr_abap_data = rs_form
          ).

        ENDIF.
      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.

    ENDTRY.

    TRY.
        IF lv_location = 'KOLKATA'.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_SPR/templates/ZYIPD_SPR' ).
        ELSEIF lv_location = 'SILIGURI'.
          lo_http_destination3 =
          cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_SPR/templates/ZYIPD_SPR_SILIGURI' ).

        ENDIF.
        "create HTTP client by destination
        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .

        "adding headers
        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
        lo_web_http_request3->set_header_fields( VALUE #(
        (  name = 'Authorization' value = bearer_token )
        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
        (  name = 'DataServiceVersion' value = '2.0' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'Content-Type' value = 'application/json' )
         ) ).

        TRY.
            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_SPR/ZYIPD_SPR"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
        "error handling
    ENDTRY.


    DATA lr_data2 TYPE REF TO data.
    lr_data2 = /ui2/cl_json=>generate(
  json = lv_response3
  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
).
    IF lr_data2 IS BOUND.
      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
      __json2abap(
          EXPORTING
            ir_input_data = <data2_opd>
          CHANGING
            cr_abap_data = rs_template
      ).
    ENDIF.

**********************************************************************

**********************************************************************
    DATA(ls_output) = lo_xml_conv->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output
            iv_xdp_layout   = rs_template-xdp_template
            is_options      = VALUE #(
              trace_level = 2 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
        ).

      CATCH cx_fp_ads_util.
        "handle exception
    ENDTRY.

*    TRY.
*        CL_FP_ADS_UTIL=>RENDER_4_PQ(
*          EXPORTING
*            IV_LOCALE       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
*            IV_XML_DATA     = LS_OUTPUT
*            IV_XDP_LAYOUT   = RS_TEMPLATE-XDP_TEMPLATE
*            IS_OPTIONS      = VALUE #(
*              TRACE_LEVEL = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            EV_TRACE_STRING = DATA(LV_TRACE)
*            EV_PDL          = DATA(LV_PDF)
*        ).
*
*      CATCH CX_FP_ADS_UTIL.
*        "handle exception
*    ENDTRY.

    <fs_spr_pdf>-attachment = lv_pdf.
    <fs_spr_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_spr_pdf>-admid '.PDF' INTO <fs_spr_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr
    UPDATE FIELDS ( attachment mimetype filename )
    WITH CORRESPONDING #( lt_spr_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).

  ENDMETHOD.

  METHOD path_lab_api.
*
*    TYPES: BEGIN OF ty_billdata,
*             pcode           TYPE c LENGTH 10,
*             ipdopdno        TYPE zadm_id,
*             requisitionno   TYPE c LENGTH 12,
*             requisitiondate TYPE c LENGTH 8,
*             servicecode     TYPE c LENGTH 18,
*             servicename     TYPE c LENGTH 100,
*             servicecharge   TYPE zamount,
*             casehistory     TYPE c LENGTH 200,
*             remarks         TYPE c LENGTH 70,
*             doctorname      TYPE c LENGTH 100,
*             plant           TYPE c LENGTH 10,
*           END OF ty_billdata.
*
*    TYPES: BEGIN OF ty_finaldata,
*             limsauthkey TYPE c LENGTH 13,
*             data        TYPE STANDARD TABLE OF ty_billdata WITH NON-UNIQUE DEFAULT KEY,
*           END OF ty_finaldata.
*
*    DATA: it_billdata TYPE STANDARD TABLE OF ty_billdata,
*          wa_billdata TYPE ty_billdata.
*
*    DATA: wa_finaldata TYPE ty_finaldata.
*
**    ***********************************************************
*    DATA: ls_api_log TYPE zspr_api_log. "API Log Table update  26.11.2025
*
**    ***********************************************************
*
*    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
*      ENTITY zhims_i_zipd_spr ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(it_final_lab).
*    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
*      ENTITY zhims_i_zipd_spr BY \_child
*      ALL FIELDS
*      WITH CORRESPONDING #( it_final_lab )
*      RESULT DATA(it_seritem_pdf).
*
**    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
**     ENTITY zhims_i_zipd_spr BY \_log
**     ALL FIELDS
**     WITH CORRESPONDING #( it_final_lab )
**     RESULT DATA(it_log).
*
**    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_lab>). Commented on 26.11.2025
**
**
**    ENDLOOP.
*    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_lab>).
*      IF <fs_lab>-manualrefno NE 'X' OR <fs_lab>-manualrefno NE 'x'.
*
*        LOOP AT it_seritem_pdf ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE sprno = <fs_lab>-sprno.
*
*          SELECT SINGLE * FROM zipd_adm WHERE adm_id = @<fs_item>-admid INTO @DATA(wa_adm).
*
*          wa_billdata-pcode = <fs_item>-patientid.
*          wa_billdata-ipdopdno = <fs_item>-admid.
*          wa_billdata-requisitionno = <fs_lab>-sprno.
*          wa_billdata-requisitiondate = <fs_lab>-zdate.
*          wa_billdata-servicecode = <fs_item>-matnr.
*          wa_billdata-servicename = <fs_item>-sarvpackage.
*          wa_billdata-servicecharge = <fs_item>-charge.
*          wa_billdata-remarks = <fs_item>-remark.
*          IF wa_adm-adm_under IS NOT INITIAL.
*            wa_billdata-doctorname = wa_adm-adm_under.
*          ELSEIF wa_adm-adm_under2 IS NOT INITIAL.
*            wa_billdata-doctorname = wa_adm-adm_under2.
*          ELSEIF wa_adm-adm_under3 IS NOT INITIAL.
*            wa_billdata-doctorname = wa_adm-adm_under3.
*          ENDIF.
*          wa_billdata-casehistory = <fs_lab>-clinicalhist.
*          wa_billdata-plant = 'KL01'.
*
*          APPEND wa_billdata TO it_billdata.
*          CLEAR: wa_billdata.
*
*        ENDLOOP.
*
*
*        wa_finaldata-limsauthkey = 'HMSAh!Q1s74e'.
*        MOVE-CORRESPONDING it_billdata TO wa_finaldata-data.
*
*        DATA(ld_billdata) = /ui2/cl_json=>serialize( data = wa_finaldata ).
*        ld_billdata = /ui2/cl_json=>serialize( data          = wa_finaldata
**                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                       format_output = abap_true ).
**    *********************************************************** "API Log Table update  26.11.2025
*        IF ld_billdata IS NOT INITIAL.
*
*          DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
*          DATA(sys_time) = cl_abap_context_info=>get_system_time( ).
*          GET TIME STAMP FIELD DATA(lv_timestamp_utc).
*          CONVERT TIME STAMP lv_timestamp_utc
*                TIME ZONE 'INDIA'
*                INTO DATE sys_date
*                     TIME sys_time.
*
*          ls_api_log-client         = '100'.
*          ls_api_log-adm_id         = <fs_lab>-admid.
*          ls_api_log-patientid      = <fs_lab>-patientid.
*          ls_api_log-sprno          = <fs_lab>-sprno.
*          ls_api_log-zdate          = <fs_lab>-zdate.
*          ls_api_log-ztime          = <fs_lab>-ztime.
*          ls_api_log-system_date    = sys_date.
*          ls_api_log-system_time    = sys_time.
*          ls_api_log-json           = ld_billdata.
*        ENDIF.
**    ***********************************************************
*
*        DATA http_header_fields2  TYPE if_web_http_request=>name_value_pairs  .
*        http_header_fields2 = VALUE #(
*                                      ( name = if_web_http_header=>content_type value =  |application/json|  ) ).
*
** ////////////////////////////////////////////////////////////// Add on 21.11.2025
*        DATA(lv_system) = sy-sysid.
*        DATA: lv_url TYPE string.
*        DATA:http_response_api     TYPE REF TO if_web_http_response.
*
*        lv_url = 'http://115.243.59.41:8080/api/BillData '.
*        ls_api_log-url = lv_url.
*
** //////////////////////////////////////////////////////////////
*
*        TRY.
*            "create http destination by url; API endpoint for API sandbox
*            DATA(lo_http_destination_api) =
*              cl_http_destination_provider=>create_by_url( lv_url ). "Change on 21.11.2025
**            **************************************
**          DATA(lo_http_destination_api) =
**            cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/BillData ' ).
**           ***************************************
*
*            "create HTTP client by destination
*            DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .
*
*
*            lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).
*
*
**        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*            lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).
*
**          ///////DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
*            http_response_api = lo_web_http_client_api->execute( if_web_http_client=>post ).
*            DATA(lv_status) = http_response_api->get_status(  ).
**    DATA(http_status_code)  = lo_web_http_client->get_http_request( )->get_status( ).
*            DATA(response_api)  =  lo_web_http_client_api->get_http_request( )->get_text( ).
*            IF response_api IS NOT INITIAL AND lv_status-code = '200'.
*
*              ls_api_log-flag = 'X'.
*              MODIFY ENTITY IN LOCAL MODE zhims_i_zipd_spr_item
*              UPDATE FIELDS ( boolean )
*              WITH VALUE #( FOR ls_item IN it_seritem_pdf (
*                              %key = ls_item-%key
*                              %is_draft = ls_item-%is_draft
*                              boolean = 'X'
*                          %control = VALUE #(
*                         boolean     = if_abap_behv=>mk-on
*                        ) ) )
*                         FAILED DATA(api_failed)
*                        REPORTED DATA(api_reported) .
*            ELSE.
*              ls_api_log-flag = ''.
*            ENDIF.
**    **************************************************************** 26.11.2025
*            IF ls_api_log IS NOT INITIAL.
*              MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
*           ENTITY zhims_i_zipd_spr
*             CREATE BY \_log
*               AUTO FILL CID
*               FIELDS ( patientid admid sprno zdate ztime url json flag systemdate systemtime )
*               WITH VALUE #(
*                FOR ls_c IN it_final_lab
*                   ( %is_draft = ls_c-%is_draft
*                    %key      = ls_c-%key
*        " parent key
*                     %target   = VALUE #(
*                       ( %is_draft = ls_c-%is_draft
*                          patientid   = ls_api_log-patientid
*                                   admid       = ls_api_log-adm_id
*                                   sprno       = ls_api_log-sprno
*                                   zdate       = ls_api_log-zdate
*                                   ztime       = ls_api_log-ztime
*                                   url         = ls_api_log-url
*                                   json        = ls_api_log-json
*                                   flag        = ls_api_log-flag
*                                   systemdate  = ls_api_log-system_date
*                                   systemtime  = ls_api_log-system_time
*                         %control = VALUE #(
*                           patientid  = if_abap_behv=>mk-on
*                                  admid        = if_abap_behv=>mk-on
*                                  sprno        = if_abap_behv=>mk-on
*                                  zdate        = if_abap_behv=>mk-on
*                                  ztime        = if_abap_behv=>mk-on
*                                  url          = if_abap_behv=>mk-on
*                                  json         = if_abap_behv=>mk-on
*                                  flag         = if_abap_behv=>mk-on
*                                  systemdate   = if_abap_behv=>mk-on
*                                  systemtime   = if_abap_behv=>mk-on
*                         )
*                       )
*                     )
*                   )
*               )
*                   REPORTED DATA(it_reported)
*                   FAILED DATA(it_failed)
*                   MAPPED DATA(it_mapped).
*            ENDIF.
**    ****************************************************************
*          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).
**       out->write( error ).
*            "error handling
*        ENDTRY.
*      ENDIF.
*    ENDLOOP.  "________________________________________________30-12-2025 Anannya Halder
  ENDMETHOD.

  METHOD pathlabapi.
    TYPES: BEGIN OF ty_billdata,
             pcode           TYPE c LENGTH 10,
             ipdopdno        TYPE zadm_id,
             requisitionno   TYPE c LENGTH 12,
             requisitiondate TYPE c LENGTH 8,
             servicecode     TYPE c LENGTH 18,
             servicename     TYPE c LENGTH 100,
             servicecharge   TYPE zamount,
             casehistory     TYPE c LENGTH 200,
             remarks         TYPE c LENGTH 70,
             doctorname      TYPE c LENGTH 100,
             plant           TYPE c LENGTH 10,
           END OF ty_billdata.

    TYPES: BEGIN OF ty_finaldata,
             limsauthkey TYPE c LENGTH 13,
             data        TYPE STANDARD TABLE OF ty_billdata WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_finaldata.

    DATA: it_billdata TYPE STANDARD TABLE OF ty_billdata,
          wa_billdata TYPE ty_billdata,
          lv_url      TYPE string.

    DATA: wa_finaldata TYPE ty_finaldata.

*    ***********************************************************
    DATA: ls_api_log TYPE zspr_api_log. "API Log Table update  26.11.2025

*    ***********************************************************

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY zhims_i_zipd_spr ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_final_lab).
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY zhims_i_zipd_spr BY \_child
      ALL FIELDS
      WITH CORRESPONDING #( it_final_lab )
      RESULT DATA(it_seritem_pdf).

    " Loop over Headers
    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_lab>).
      IF <fs_lab>-manualrefno NE 'X' AND <fs_lab>-manualrefno NE 'x'.

        LOOP AT it_seritem_pdf ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE sprno = <fs_lab>-sprno AND cancle IS INITIAL .
          " ...logic to fill wa_billdata) ...
          IF <fs_item>-matnr IS INITIAL.
            APPEND VALUE #( %tky = <fs_item>-%tky ) TO failed-zhims_i_zipd_spr_item.
            APPEND VALUE #(
              %tky = <fs_item>-%tky
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = |Error: { <fs_item>-sarvpackage } is inconsistent.|
                     )
            ) TO reported-zhims_i_zipd_spr_item.
            CONTINUE. " Skip to next item, do not add this one to billdata
          ELSE.
            SELECT SINGLE * FROM zipd_adm WHERE adm_id = @<fs_item>-admid INTO @DATA(wa_adm).

            wa_billdata-pcode = <fs_item>-patientid.
            wa_billdata-ipdopdno = <fs_item>-admid.
            wa_billdata-requisitionno = <fs_lab>-sprno.
            wa_billdata-requisitiondate = <fs_lab>-zdate.
            wa_billdata-servicecode = <fs_item>-matnr.
            wa_billdata-servicename = <fs_item>-sarvpackage.
            wa_billdata-servicecharge = <fs_item>-charge.
            wa_billdata-remarks = <fs_item>-remark.
            IF wa_adm-adm_under IS NOT INITIAL.
              wa_billdata-doctorname = wa_adm-adm_under.
            ELSEIF wa_adm-adm_under2 IS NOT INITIAL.
              wa_billdata-doctorname = wa_adm-adm_under2.
            ELSEIF wa_adm-adm_under3 IS NOT INITIAL.
              wa_billdata-doctorname = wa_adm-adm_under3.
            ENDIF.
            wa_billdata-casehistory = <fs_lab>-clinicalhist.
            wa_billdata-plant = 'KL01'.

            APPEND wa_billdata TO it_billdata.
            CLEAR: wa_billdata.
          ENDIF.
        ENDLOOP.

        " CHECK: Only proceed if we actually have billing data to send
        IF it_billdata IS NOT INITIAL.

          wa_finaldata-limsauthkey = 'HMSAh!Q1s74e'.
          MOVE-CORRESPONDING it_billdata TO wa_finaldata-data.

          DATA(ld_billdata) = /ui2/cl_json=>serialize( data          = wa_finaldata
                                                       format_output = abap_true ).

          IF ld_billdata IS NOT INITIAL.
            TRY.
                DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
              CATCH cx_abap_context_info_error.
                "handle exception
            ENDTRY.
            GET TIME STAMP FIELD DATA(systime1).
            CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(sys_time).
            CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(sys_date).

            " --- 1. NEW: Fetch User Info ---
            DATA(lv_userid)   = cl_abap_context_info=>get_user_technical_name( ).
            TRY.
                DATA(lv_username) = cl_abap_context_info=>get_user_formatted_name( ).
              CATCH cx_abap_context_info_error.
                "handle exception
            ENDTRY.

            ls_api_log-client         = '100'.
            ls_api_log-adm_id         = <fs_lab>-admid.
            ls_api_log-patientid      = <fs_lab>-patientid.
            ls_api_log-sprno          = <fs_lab>-sprno.
            ls_api_log-zdate          = <fs_lab>-zdate.
            ls_api_log-ztime          = <fs_lab>-ztime.
            ls_api_log-system_date    = sys_date.
            ls_api_log-system_time    = sys_time.
            ls_api_log-json           = ld_billdata.

            " --- NEW: Assign User Info to Log ---
            ls_api_log-zcreatedby   = lv_userid.
*              ls_api_log-user_name      = lv_username.
          ENDIF.

          " API Call Setup
          lv_url = 'http://115.243.59.41:8080/api/BillData '.
          ls_api_log-url = lv_url.

          TRY.
              DATA(lo_http_destination_api) = cl_http_destination_provider=>create_by_url( lv_url ).
              DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .

              DATA http_header_fields2 TYPE if_web_http_request=>name_value_pairs.
              http_header_fields2 = VALUE #( ( name = if_web_http_header=>content_type value = |application/json| ) ).
              lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).
              lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).

              DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
              DATA(lv_status) = http_response_api->get_status( ).
              DATA(response_api) = lo_web_http_client_api->get_http_request( )->get_text( ).

              " --- NEW: Capture Status and Response Text ---
              ls_api_log-statuscode   = lv_status-code.
              ls_api_log-responsetext = response_api.

              " --- CHECK RESPONSE ---
              IF response_api IS NOT INITIAL AND lv_status-code = '200'.

                " SUCCESS CASE
                ls_api_log-flag = 'X'.

                " Update Child items to Boolean = X
                MODIFY ENTITY IN LOCAL MODE zhims_i_zipd_spr_item
                  UPDATE FIELDS ( boolean )
                  WITH VALUE #( FOR ls_item IN it_seritem_pdf WHERE ( sprno = <fs_lab>-sprno ) (
                                  %key      = ls_item-%key
                                  %is_draft = ls_item-%is_draft
                                  boolean   = 'X'
                                  %control-boolean = if_abap_behv=>mk-on
                              ) )
                  FAILED DATA(api_failed)
                  REPORTED DATA(api_reported).
                APPEND VALUE #(
                                   %tky = <fs_lab>-%tky
                                   %msg = new_message_with_text(
                                            severity = if_abap_behv_message=>severity-success
                                            text     = 'POST (Success).'
                                          )
                                 ) TO reported-zhims_i_zipd_spr.
              ELSE.

                " FAILURE CASE
                ls_api_log-flag = ''.

                LOOP AT it_seritem_pdf ASSIGNING FIELD-SYMBOL(<fs_err_item>) WHERE sprno = <fs_lab>-sprno.
                  APPEND VALUE #( %tky = <fs_err_item>-%tky ) TO failed-zhims_i_zipd_spr_item.
                  APPEND VALUE #(
                    %tky = <fs_err_item>-%tky
                    %msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text     =  |API Error ({ lv_status-code })|
                           )
                  ) TO reported-zhims_i_zipd_spr_item.
                ENDLOOP.

              ENDIF.

              " --- UPDATED: Save API Log with New Fields ---
              IF ls_api_log IS NOT INITIAL.
                MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
                 ENTITY zhims_i_zipd_spr
                   CREATE BY \_log
                     AUTO FILL CID
                     " Added fields: StatusCode, ResponseText
                     FIELDS ( patientid admid sprno zdate ztime url json
                     flag systemdate systemtime  statuscode responsetxt zcreatedby )
                     WITH VALUE #(
                      FOR ls_c IN it_final_lab WHERE ( sprno = <fs_lab>-sprno )
                         ( %is_draft = ls_c-%is_draft
                          %key      = ls_c-%key
                           %target   = VALUE #(
                             ( %is_draft  = ls_c-%is_draft
                               patientid    = ls_api_log-patientid
                               admid        = ls_api_log-adm_id
                               sprno        = ls_api_log-sprno
                               zdate        = ls_api_log-zdate
                               ztime        = ls_api_log-ztime
                               url          = ls_api_log-url
                               json         = ls_api_log-json
                               flag         = ls_api_log-flag
                               systemdate   = ls_api_log-system_date
                               systemtime   = ls_api_log-system_time

                               " New Assignments
                                 statuscode   = ls_api_log-statuscode
                                 responsetxt = ls_api_log-responsetext
                                 zcreatedby  = ls_api_log-zcreatedby

                               %control = VALUE #(
                                 patientid    = if_abap_behv=>mk-on
                                 admid        = if_abap_behv=>mk-on
                                 sprno        = if_abap_behv=>mk-on
                                 zdate        = if_abap_behv=>mk-on
                                 ztime        = if_abap_behv=>mk-on
                                 url          = if_abap_behv=>mk-on
                                 json         = if_abap_behv=>mk-on
                                 flag         = if_abap_behv=>mk-on
                                 systemdate   = if_abap_behv=>mk-on
                                 systemtime   = if_abap_behv=>mk-on

                                 " New Controls
                                   statuscode   = if_abap_behv=>mk-on
                                   responsetxt  = if_abap_behv=>mk-on
                                   zcreatedby   = if_abap_behv=>mk-on
                               )
                             )
                           )
                         )
                     )
                     REPORTED DATA(it_reported)
                     FAILED DATA(it_failed)
                     MAPPED DATA(it_mapped).
              ENDIF.

            CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).

              " EXCEPTION CASE
              LOOP AT it_seritem_pdf ASSIGNING <fs_err_item> WHERE sprno = <fs_lab>-sprno.
                APPEND VALUE #( %tky = <fs_err_item>-%tky ) TO failed-zhims_i_zipd_spr_item.
                APPEND VALUE #(
                  %tky = <fs_err_item>-%tky
                  %msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-error
                           text     = 'API Connection Error.'
                         )
                ) TO reported-zhims_i_zipd_spr_item.
              ENDLOOP.



          ENDTRY.
        ENDIF.

      ENDIF.

      CLEAR: it_billdata.
    ENDLOOP.
  ENDMETHOD.

  METHOD postsavemessage.

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY zhims_i_zipd_spr
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_headers)
      ENTITY zhims_i_zipd_spr BY \_child
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_child_items).

    LOOP AT lt_headers INTO DATA(ls_header).

      DATA(lv_already_triggered) = abap_false.
      DATA(lv_has_active_items)  = abap_false.

      " Loop through children
      LOOP AT lt_child_items INTO DATA(ls_item) WHERE sprno = ls_header-sprno.

        " Ignore Cancelled items
        IF ls_item-cancle = 'CANCEL'.
          CONTINUE.
        ENDIF.

        lv_has_active_items = abap_true.

        " If we find ANY item that is already sent ('X'), stop the prompt
        IF ls_item-boolean = 'X'.
          lv_already_triggered = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF lv_has_active_items = abap_true AND lv_already_triggered = abap_false.
        APPEND VALUE #(
          %tky = ls_header-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-information
                   text     = 'Please click "POST" to proceed.'
                 )
        ) TO reported-zhims_i_zipd_spr.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD precheck_create.

*    DATA(lv_today) = cl_abap_context_info=>get_system_date( ).
*    DATA(lv_date) = |{ lv_today DATE = USER }|.
    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(lv_date).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(lv_time).

    DATA(lv_userid)   = cl_abap_context_info=>get_user_technical_name( ).
    DATA: lr_userid TYPE RANGE OF syuname.
    lr_userid = VALUE #(
*      ( sign = 'I' option = 'EQ' low = 'CB9980000006' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000152' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000850' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000071' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000225' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000226' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000155' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000263' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000219' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000216' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000153' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000459' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000215' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000186' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000230' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000533' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000013' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000495' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000530' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000524' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000640' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000906' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000790' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000022' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000021' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000020' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000012' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000015' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000021' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000482' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000011' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000014' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000480' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000622' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000490' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000990' )
      ( sign = 'I' option = 'EQ' low = 'CB9980000907' )


    ).
    IF lv_userid NOT IN lr_userid.
      LOOP AT entities INTO DATA(ls_data).
        IF ls_data-zdate <> lv_date.

          APPEND VALUE #( %key = ls_data-%key ) TO failed-zhims_i_zipd_spr.
          APPEND VALUE #(
            %key = ls_data-%key
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text       = | Effective Date must be { lv_date } .|
            )
            %element-zdate = if_abap_behv=>mk-on
          ) TO reported-zhims_i_zipd_spr.

        ENDIF.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zipd_spr_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.


    METHODS calculatetotalamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr_item~calculatetotalamount.
    METHODS createbillhead FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zipd_spr_item~createbillhead.
    METHODS defaultforcreate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr_item~defaultforcreate.
    METHODS chargeclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr_item~chargeclassify.
    METHODS payerclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr_item~payerclassify.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zipd_spr_item RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zipd_spr_item RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zipd_spr_item RESULT result.

    METHODS cancelspr FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zipd_spr_item~cancelspr.
    METHODS valid_spr_amt FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zipd_spr_item~valid_spr_amt.
    METHODS servicetype FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr_item~servicetype.
    METHODS timecalculate FOR  DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_spr_item~timecalculate. " RESULT result.
*    METHODS fetchseramt FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zhims_i_zipd_spr_item~fetchseramt.


ENDCLASS.

CLASS lhc_zhims_i_zipd_spr_item IMPLEMENTATION.

*  METHOD fetchSerAmt.
*
**  DATA: lv_charge TYPE zhims_i_zipd_spr_item-Charge,
**        lv_qty  TYPE zhims_i_zipd_spr_item-Zqty,
*
*
*  ENDMETHOD.

  METHOD calculatetotalamount.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2.
    READ ENTITY IN LOCAL MODE
     zhims_i_zipd_spr_item
     ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lv_item).
    LOOP AT lv_item INTO DATA(ls_item).
      IF ls_item-zqty IS NOT INITIAL.
        ls_item-amt = ( ls_item-charge * ls_item-zqty ) + lv_total_amt.
      ELSE.
        ls_item-amt = 0.
      ENDIF.


      MODIFY ENTITY IN LOCAL MODE
         zhims_i_zipd_spr_item
         UPDATE FIELDS ( amt cukyfield )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
*                     Patientid = ls_item-Patientid
*                     Sprno = ls_item-sprno
*                     Slno = ls_item-Slno
                     amt = ls_item-amt
                     cukyfield = 'INR'
                     %control = VALUE #(

                    amt    = if_abap_behv=>mk-on
                    cukyfield = if_abap_behv=>mk-on
                   ) ) ) .

    ENDLOOP.

  ENDMETHOD.

  METHOD createbillhead.
*    DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr)
    ENTITY zhims_i_zipd_spr_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr_item).
    LOOP AT lt_spr_item INTO DATA(ls_spr_item).

      DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
            lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
            ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @ls_spr_item-admid INTO @DATA(ls_billhdr).
      SELECT SINGLE * FROM zfinalbillhead WHERE matdesc = @ls_spr_item-sarvpackage INTO @DATA(ls_spr_billhead).
      SELECT SINGLE * FROM zbill_head_item
       WHERE bill_head = @ls_spr_billhead-billhead
       AND bill_subhead = @ls_spr_billhead-subbillhead
       AND patient_id = @ls_billhdr-patient_id
       AND ipd_bill = @ls_billhdr-ipd_bill
      INTO @DATA(ls_bill_head_item).

      ls_bill_head-patient_id = ls_spr_item-patientid.
      ls_bill_head-ipd_bill = ls_billhdr-ipd_bill.
      ls_bill_head-itm_no = ls_bill_head_item-itm_no.
      ls_bill_head-bill_head = ls_bill_head_item-bill_head.
      ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead    .
      ls_bill_head-amount = ls_bill_head_item-amount + ls_spr_item-amt.
      ls_bill_head-net_amount = ls_bill_head-amount.
      ls_bill_head-cuky = 'INR'.
      IF ls_bill_head-bill_head IS NOT INITIAL.
        TRY.
*            DATA(result) = obj_bill->billheadupdate( ls_bill_head = ls_bill_head  ).
          CATCH cx_static_check.
            "handle exception
        ENDTRY.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD defaultforcreate.
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr_item).
    IF lt_spr_item IS NOT INITIAL.
      MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY zhims_i_zipd_spr_item
      UPDATE FIELDS ( cukyfield quanfield zqty )
      WITH VALUE #(  FOR <fs_res_spr> IN lt_spr_item
      (
*    %key = <fs_res_spr>-%key

        %tky = <fs_res_spr>-%tky
*      %is_draft = <fs_res_spr>-%is_draft
        cukyfield = 'INR'
        zqty = 1
        quanfield = 'EA'
        %control-cukyfield = if_abap_behv=>mk-on
        %control-zqty = if_abap_behv=>mk-on
        %control-quanfield = if_abap_behv=>mk-on
       ) )
      REPORTED DATA(reported11)
      FAILED DATA(failed1)
      MAPPED DATA(mapped1).
    ENDIF.
  ENDMETHOD.

  METHOD chargeclassify.

    DATA: lv_charge   TYPE zhims_i_zipd_spr_item-charge,
          lv_cuky     TYPE zhims_i_zipd_spr_item-cukyfield,
          lv_bed      TYPE zhims_i_zipd_spr_item-bedno,
          lv_bedty    TYPE zhims_i_zipd_spr_item-bedtyp,
          lv_ratetype TYPE zi_payer_bed_item-ratetype.
    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).


    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr)
    ENTITY zhims_i_zipd_spr_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr_item).

    LOOP AT lt_spr INTO DATA(ls_spr).

      LOOP AT lt_spr_item INTO DATA(ls_spr_item).

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @ls_spr_item-patientid
        INTO @DATA(lv_location).

        SELECT SINGLE * FROM zipd_bed
        WHERE adm_id = @ls_spr_item-admid
        AND patient_id = @ls_spr_item-patientid
        INTO @DATA(ls_bhdr).

*        SELECT MAX( sl_no ) FROM zipd_bed_item
*        WHERE adm_id = @ls_spr_item-admid
*        AND patient_id = @ls_spr_item-patientid
*        AND todt GE @ls_spr-zdate
*        AND todt LE @lv_date
*        INTO @DATA(max_sl).

        SELECT MAX( sl_no ) FROM zipd_bed_item      "Changed By Sudipta- 17.03.25
        WHERE adm_id = @ls_spr_item-admid
        AND patient_id = @ls_spr_item-patientid
        AND fromdt LE @ls_spr_item-zdate
        AND ( todt GE @ls_spr_item-zdate OR todt LT @ls_spr_item-zdate )
        INTO @DATA(max_sl).

        SELECT SINGLE * FROM zipd_bed_item
        WHERE adm_id = @ls_spr_item-admid
        AND patient_id = @ls_spr_item-patientid
*        AND todt GE @ls_spr-zdate
*        AND todt LE @lv_date
        AND sl_no = @max_sl
        INTO @DATA(ls_bed).

        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @ls_spr_item-admid
        AND patient_id = @ls_spr_item-patientid
        INTO @DATA(ls_payer). " payer fetching from Admission there Payer Uhid =  Payer Name, Payer id  = Payer Uhid

**************************************Changed By Anannya **************************
        SELECT SINGLE * FROM zpayer_rate_hd
         WHERE payer = @ls_payer-payer
         AND uhid = @ls_payer-payerid " Changed By Rajib 25-01-2025
*        AND name = @ls_payer-payeruhid
         INTO @DATA(ls_payhd).

        SELECT SINGLE * FROM zpayer_rate_itm
        WHERE payer = @ls_payhd-payer
        AND uhid = @ls_payhd-uhid
*        AND matdesc = @ls_spr_item-sarvpackage
        AND matnr = @ls_spr_item-matnr
        AND validfo <= @ls_spr_item-zdate             "changed for validate date range on 28.08.25
        AND validto >= @ls_spr_item-zdate
        AND location = @lv_location                    "Add location for Siliguri and Kolkata
*        AND matgrp = @ls_spr_item-matgrp
        INTO @DATA(ls_spr_rate).

***********************************changed by Sudipta 20.02.2025*************************************
*        SELECT SINGLE * FROM zbed_master
*         WHERE payer = @ls_payhd-payer
*         AND uhid = @ls_payhd-uhid
*         AND bedid = @ls_bed-changablebedid
*         INTO @DATA(ls_ratetype).

        IF ls_spr_rate IS INITIAL.
          SELECT SINGLE * FROM zpayer_rate_itm
          WHERE payer = @ls_payer-payer
          AND uhid IS INITIAL
          AND matnr = @ls_spr_item-matnr
          AND validfo <= @ls_spr_item-zdate           "changed for validate date range on 28.08.25
          AND validto >= @ls_spr_item-zdate
          AND location = @lv_location                    "Add location for Siliguri and Kolkata
          INTO @ls_spr_rate.
*          SELECT SINGLE * FROM zvh_ser_mat
*          WHERE MaterialDescription = @ls_spr_item-Sarvpackage
*          INTO @DATA(ls_ser_mat).

        ENDIF.

*********************************************Sudipta- 04.02.2025******************************************************
*        IF ls_bed-changablebedid IS NOT INITIAL.
*          lv_bed = ls_bed-changablebedid.
*          lv_bedty = ls_bed-changablebed.

        IF ls_bed-todt LE ls_spr_item-zdate AND ls_bed-sl_no <> '3301'.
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
              lv_charge = ls_spr_rate-rate2.
            ELSEIF lv_ratetype = 'GENERAL'.
              lv_charge = ls_spr_rate-rate1.
            ELSEIF lv_ratetype = 'GENERAL CRIB'.
              lv_charge = ls_spr_rate-rate1.
            ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
              lv_charge = ls_spr_rate-rate1.
            ELSEIF lv_ratetype = 'DAY CARE'.
              lv_charge = ls_spr_rate-rate3.
            ELSEIF lv_ratetype = 'DOUBLE ROOM'.
              lv_charge = ls_spr_rate-rate4.
            ELSEIF lv_ratetype = 'SINGLE ROOM'.
              lv_charge = ls_spr_rate-rate5.
            ELSEIF lv_ratetype = 'SUITE'.
              lv_charge = ls_spr_rate-rate6.
            ELSEIF lv_ratetype = 'ISOLATED WARD'.
              lv_charge = ls_spr_rate-rate7.
              """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
            ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
              lv_charge = ls_spr_rate-geisorate.
            ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
              lv_charge = ls_spr_rate-pvtisorate.
            ELSEIF lv_ratetype = 'NURSERY'.
              lv_charge = ls_spr_rate-nursrate.
            ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
              lv_charge = ls_spr_rate-paedwrdrate.
            ELSEIF lv_ratetype = 'PICU'.
              lv_charge = ls_spr_rate-picurate.
            ELSEIF lv_ratetype = 'NICU'.
              lv_charge = ls_spr_rate-nicurate.
            ELSEIF lv_ratetype = 'ICU LEVEL 1'.
              lv_charge = ls_spr_rate-iculrate.
            ELSEIF lv_ratetype = 'BURN UNIT'.
              lv_charge = ls_spr_rate-burnrate.
            ENDIF.
          ENDIF.


*        ELSEIF ls_bed-todt LT ls_spr_item-zdate.
*          IF ls_bed-presentbedid IS NOT INITIAL. " change bed type on 07-04-25
        ELSEIF ls_bed-presentbedid IS NOT INITIAL AND ls_bed-sl_no <> '3301'.
          lv_bed = ls_bed-presentbedid.
          lv_bedty = ls_bed-presentbed.
*          ENDIF.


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
            lv_charge = ls_spr_rate-rate2.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_spr_rate-rate1.
          ELSEIF lv_ratetype = 'GENERAL CRIB'.
            lv_charge = ls_spr_rate-rate1.
          ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
            lv_charge = ls_spr_rate-rate1.
          ELSEIF lv_ratetype = 'DAY CARE'.
            lv_charge = ls_spr_rate-rate3.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_spr_rate-rate4.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_spr_rate-rate5.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_spr_rate-rate6.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_spr_rate-rate7.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_spr_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_spr_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_spr_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_spr_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_spr_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_spr_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_spr_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_spr_rate-burnrate.
          ENDIF.

*        ELSEIF ls_payer-chgbl_bed_typ IS NOT INITIAL.
*************************************************************************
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
**********************************************************************************************************
          ENDIF.

          IF  lv_ratetype = 'ICU'.
            lv_charge = ls_spr_rate-rate2.
          ELSEIF lv_ratetype = 'GENERAL'.
            lv_charge = ls_spr_rate-rate1.
          ELSEIF lv_ratetype = 'GENERAL CRIB'.
            lv_charge = ls_spr_rate-rate1.
          ELSEIF lv_ratetype = 'GENERAL DAY CARE'.
            lv_charge = ls_spr_rate-rate1.
          ELSEIF lv_ratetype = 'DAY CARE'.
            lv_charge = ls_spr_rate-rate3.
          ELSEIF lv_ratetype = 'DOUBLE ROOM'.
            lv_charge = ls_spr_rate-rate4.
          ELSEIF lv_ratetype = 'SINGLE ROOM'.
            lv_charge = ls_spr_rate-rate5.
          ELSEIF lv_ratetype = 'SUITE'.
            lv_charge = ls_spr_rate-rate6.
          ELSEIF lv_ratetype = 'ISOLATED WARD'.
            lv_charge = ls_spr_rate-rate7.
            """"""""""""""""Changed Bed rate type for rate Stucture on 27.05.25""""""""""""""""""""""""""""""""""""
          ELSEIF lv_ratetype = 'GENERAL ISOLATION'.
            lv_charge = ls_spr_rate-geisorate.
          ELSEIF lv_ratetype = 'PRIVATE ISOLATION'.
            lv_charge = ls_spr_rate-pvtisorate.
          ELSEIF lv_ratetype = 'NURSERY'.
            lv_charge = ls_spr_rate-nursrate.
          ELSEIF lv_ratetype = 'PAEDIATRIC WARD'.
            lv_charge = ls_spr_rate-paedwrdrate.
          ELSEIF lv_ratetype = 'PICU'.
            lv_charge = ls_spr_rate-picurate.
          ELSEIF lv_ratetype = 'NICU'.
            lv_charge = ls_spr_rate-nicurate.
          ELSEIF lv_ratetype = 'ICU LEVEL 1'.
            lv_charge = ls_spr_rate-iculrate.
          ELSEIF lv_ratetype = 'BURN UNIT'.
            lv_charge = ls_spr_rate-burnrate.
          ENDIF.

*          IF  ls_payer-chgbl_bed_typ = 'ICU'.
*            lv_charge = ls_spr_rate-rate2.
*          ELSEIF ls_payer-chgbl_bed_typ = 'GENERAL'.
*            lv_charge = ls_spr_rate-rate1.
*          ELSEIF ls_payer-chgbl_bed_typ = 'EXECUTIVE'.
*            lv_charge = ls_spr_rate-rate3.
*          ELSEIF ls_payer-chgbl_bed_typ = 'DOUBLE ROOM'.
*            lv_charge = ls_spr_rate-rate4.
*          ELSEIF ls_payer-chgbl_bed_typ = 'SINGLE ROOM'.
*            lv_charge = ls_spr_rate-rate5.
*          ELSEIF ls_payer-chgbl_bed_typ = 'SUITE'.
*            lv_charge = ls_spr_rate-rate6.
*          ELSEIF ls_payer-chgbl_bed_typ = 'ISOLATED WARD'.
*            lv_charge = ls_spr_rate-rate7.
*          ENDIF.

        ENDIF.
        ls_spr_item-zqty = 1.
        ls_spr_item-quanfield = 'EA'.
        ls_spr_item-amt = lv_charge * ls_spr_item-zqty.
        MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
        ENTITY zhims_i_zipd_spr_item
        UPDATE FIELDS ( bedno bedtyp charge zqty quanfield amt matgrp matnr )
        WITH VALUE #( (
                        %key = ls_spr_item-%key
                        %is_draft = ls_spr_item-%is_draft
                        bedno = lv_bed
                        bedtyp = lv_bedty
                        charge = lv_charge
                        zqty = ls_spr_item-zqty
                        quanfield = ls_spr_item-quanfield
                        amt = ls_spr_item-amt
                        matgrp = ls_spr_rate-matgrp
                        matnr = ls_spr_rate-matnr
                        %control = VALUE #(

                        bedno = if_abap_behv=>mk-on
                        bedtyp = if_abap_behv=>mk-on
                        charge = if_abap_behv=>mk-on
                        zqty = if_abap_behv=>mk-on
                        quanfield = if_abap_behv=>mk-on
                        matgrp = if_abap_behv=>mk-on
                        matnr = if_abap_behv=>mk-on
                        amt = if_abap_behv=>mk-on   ) ) ).

      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD payerclassify.
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
    ENTITY zhims_i_zipd_spr ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr)
    ENTITY zhims_i_zipd_spr_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_spr_item).

    IF lt_spr_item IS NOT INITIAL.
      DATA(ls_spr_item1) = lt_spr_item[ 1 ].
      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_spr_item1-admid
      INTO @DATA(ls_adm).
*      MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
*        ENTITY zhims_i_zipd_spr_item
*        UPDATE FIELDS ( Pa )
*        WITH VALUE #( (
*        %key = ls_spr_item1-%key
*        %is_draft = ls_spr_item1-%is_draft
*        pa
*        %control-Charge = if_abap_behv=>mk-on  ) ).
    ENDIF.

    DATA: lv_payer    TYPE zhims_i_zipd_spr-payer,
          lv_payerdes TYPE zhims_i_zipd_spr-payerdes,
          lv_puhid    TYPE zhims_i_zipd_spr-payeruhid.

    LOOP AT lt_spr INTO DATA(ls_spr).
      LOOP AT lt_spr_item INTO DATA(ls_spr_item).

        SELECT SINGLE * FROM zpayer_rate_itm
        WHERE payer = @ls_spr_item-payer
        AND uhid = @ls_spr_item-payeruhid
        AND matnr = @ls_spr_item-matnr
        AND matgrp = @ls_spr_item-matgrp
        INTO @DATA(ls_payer).

        SELECT SINGLE * FROM zvh_payer_rate_item
        WHERE payer = @ls_spr-payer
        AND uhid = @ls_spr-payeruhid
*        AND pname = @ls_spr-Payerdes
        INTO @DATA(ls_payer_rate).

        IF ls_spr-payer IS NOT INITIAL.
          ls_payer_rate-payer = ls_spr-payer.
          lv_payer = ls_spr-payer.
          lv_payerdes = ls_spr-payerdes.
          lv_puhid = ls_spr-payeruhid.
        ENDIF.

        MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
        ENTITY zhims_i_zipd_spr_item
        UPDATE FIELDS ( payer payerdes payeruhid )
        WITH VALUE #( (
                        %key = ls_spr_item-%key
                        %is_draft = ls_spr_item-%is_draft
                        payer = lv_payer
                        payerdes = lv_payerdes
                        payeruhid = lv_puhid
                        %control = VALUE #(

                        payer    = if_abap_behv=>mk-on
                        payerdes    = if_abap_behv=>mk-on
                        payeruhid = if_abap_behv=>mk-on
                  ) ) ) .


      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.


  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
  ENTITY zhims_i_zipd_spr BY \_child ALL FIELDS WITH
  CORRESPONDING #( keys )
  RESULT DATA(lt_spr).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDSER_ITM'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    LOOP AT lt_spr INTO DATA(ls_spr).
*    IF lt_spr IS NOT INITIAL.
*      DATA(ls_spr) = lt_spr[ 1 ].
      SELECT SINGLE * FROM zipd_spr_item WHERE adm_id = @ls_spr-admid
      AND sprno = @ls_spr-sprno
      AND patientid  = @ls_spr-patientid
      AND zdate = @ls_spr-zdate
      AND slno = @ls_spr-slno
      INTO @DATA(spr_db).
      SELECT SINGLE * FROM zipd_discharge
      WHERE zpatientid = @ls_spr-patientid
      AND zadmissionid = @ls_spr-admid
      INTO @DATA(ls_discharge).
      APPEND VALUE #(
    %tky = ls_spr-%tky

*   %create  = COND #( WHEN ls_discharge-zdischargeid IS INITIAL
*                                   THEN if_abap_behv=>fc-o-enabled
*                                   ELSE if_abap_behv=>fc-o-disabled )
   %update = COND #(  WHEN         ( ls_auth-updateflag = abap_true AND
                                   ls_discharge-zdischargeid IS INITIAL AND
                                   ls_spr-cancle IS INITIAL )
                                   OR spr_db IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

   %delete = COND #(  WHEN        ls_auth-deleteflag = abap_true AND
                                   ls_discharge-zdischargeid IS INITIAL AND
                                   ls_spr-cancle IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

    %action-cancelspr  = COND #(     WHEN ls_spr-cancle IS INITIAL
                                     AND ls_discharge-zdischargeid IS INITIAL
                                     AND ls_spr-%is_draft = if_abap_behv=>mk-off
                                     AND ls_auth-cancelflag = abap_true
                                     THEN if_abap_behv=>fc-o-enabled
                                     ELSE if_abap_behv=>fc-o-disabled )

     %field-Cancle = COND #( WHEN ls_spr-cancle IS INITIAL
                              THEN if_abap_behv=>fc-f-all
                              ELSE if_abap_behv=>fc-f-all )
    ) TO result.
*    ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD cancelspr.

    DATA : cancel TYPE zhims_i_zipd_spr_item-cancle.
    DATA : cancel_rsn TYPE zhims_i_zipd_spr_item-cancelrsn.
    DATA : remarks TYPE zhims_i_zipd_spr_item-calremarks.

*    ***********************************************************
    DATA: ls_api_log TYPE zspr_can_api_log. "API Log Table update  27.01.2026

*    ***********************************************************

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
        ENTITY  zhims_i_zipd_spr_item
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_spr).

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

      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(sys_time).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(sys_date).
      TRY.
          DATA(username)   = cl_abap_context_info=>get_user_description( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
*    LOOP AT lt_keys INTO DATA(wa_spr).
*      cancel_rsn = wa_spr-%param-cancel_reson.
*      remarks = wa_spr-%param-remarks.

      MODIFY ENTITY IN LOCAL MODE zhims_i_zipd_spr_item
         UPDATE FIELDS ( cancle cancelrsn calremarks candt cancelby )
         WITH VALUE #( FOR ls_item IN it_spr (
                         %key = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         cancle = cancel
                         cancelrsn    = cancel_rsn
                         calremarks   = remarks
                         candt     = valid_date
                         cancelby  = username
                     %control = VALUE #(

                    cancle     = if_abap_behv=>mk-on
                    cancelrsn  = if_abap_behv=>mk-on
                    calremarks = if_abap_behv=>mk-on
                    candt     = if_abap_behv=>mk-on
                    cancelby  = if_abap_behv=>mk-on

                   ) ) )
                    FAILED DATA(can_failed)
                   REPORTED DATA(can_reported) .
*    ENDLOOP.

      """""""""""""""" Cancel API """"""""""""""""""""""
      TYPES: BEGIN OF ty_billdata,
               pcode           TYPE c LENGTH 10,
               ipdopdno        TYPE zadm_id,
               requisitionno   TYPE c LENGTH 12,
               requisitiondate TYPE c LENGTH 8,
               servicecode     TYPE c LENGTH 18,
               servicename     TYPE c LENGTH 100,
               servicecharge   TYPE zamount,
               remarks         TYPE c LENGTH 70,
               doctorname      TYPE c LENGTH 100,
               plant           TYPE c LENGTH 10,
             END OF ty_billdata.

      TYPES: BEGIN OF ty_finaldata,
               limsauthkey TYPE c LENGTH 13,
               data        TYPE STANDARD TABLE OF ty_billdata WITH NON-UNIQUE DEFAULT KEY,
             END OF ty_finaldata.

      DATA: it_billdata TYPE STANDARD TABLE OF ty_billdata,
            wa_billdata TYPE ty_billdata.

      DATA: wa_finaldata TYPE ty_finaldata.
      DATA: lv_url      TYPE string.



      LOOP AT it_spr ASSIGNING FIELD-SYMBOL(<fs_item>).

        SELECT SINGLE * FROM zipd_adm WHERE adm_id = @<fs_item>-admid INTO @DATA(wa_adm).

        wa_billdata-pcode = <fs_item>-patientid.
        wa_billdata-ipdopdno = <fs_item>-admid.
        wa_billdata-requisitionno = <fs_item>-sprno.
        wa_billdata-requisitiondate = <fs_item>-zdate.
        wa_billdata-servicecode = <fs_item>-matnr.
        wa_billdata-servicename = <fs_item>-sarvpackage.
        wa_billdata-servicecharge = <fs_item>-charge.
        wa_billdata-remarks = cancel_rsn.
        IF wa_adm-adm_under IS NOT INITIAL.
          wa_billdata-doctorname = wa_adm-adm_under.
        ELSEIF wa_adm-adm_under2 IS NOT INITIAL.
          wa_billdata-doctorname = wa_adm-adm_under2.
        ELSEIF wa_adm-adm_under3 IS NOT INITIAL.
          wa_billdata-doctorname = wa_adm-adm_under3.
        ENDIF.
        wa_billdata-plant = 'KL01'.

        APPEND wa_billdata TO it_billdata.
        CLEAR: wa_billdata.


*******************************************************************
        " --- 1. NEW: Fetch User Info ---
        DATA(lv_userid)   = cl_abap_context_info=>get_user_technical_name( ).
        TRY.
            DATA(lv_username) = cl_abap_context_info=>get_user_formatted_name( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
*        SELECT SINGLE * from zspr_can_api_log WHERE adm_id = @<fs_item>-admid AND patientid = @<fs_item>-patientid AND
*        sprno = @<fs_item>-sprno INTO @DATA(lt_cancel).
        SELECT MAX( logid )
          FROM zspr_can_api_log
          WHERE adm_id    = @<fs_item>-admid
            AND patientid = @<fs_item>-patientid
            AND sprno     = @<fs_item>-sprno
          INTO @DATA(lv_max_logid).

        ls_api_log-client         = '100'.
        ls_api_log-logid          = lv_max_logid + 1.
        ls_api_log-adm_id         = <fs_item>-admid.
        ls_api_log-patientid      = <fs_item>-patientid.
        ls_api_log-sprno          = <fs_item>-sprno.
        ls_api_log-zdate          = <fs_item>-zdate.
        ls_api_log-ztime          = systime_local.
        ls_api_log-system_date    = sys_date.
        ls_api_log-system_time    = sys_time.
        ls_api_log-status         = 'CANCEL'.

        " --- NEW: Assign User Info to Log ---
*        ls_api_log-zcreatedby   = lv_userid.
*        ls_api_log-zcreatedat   = sys_time.
*              ls_api_log-user_name      = lv_username.

        " API Call Setup
        lv_url = 'http://115.243.59.41:8080/api/CancelBillData '.
        ls_api_log-url = lv_url.


**********************************************************************
      ENDLOOP.


      wa_finaldata-limsauthkey = 'HMSAh!Q1s74e'.
      MOVE-CORRESPONDING it_billdata TO wa_finaldata-data.

      DATA(ld_billdata) = /ui2/cl_json=>serialize( data = wa_finaldata ).
      ld_billdata = /ui2/cl_json=>serialize( data          = wa_finaldata
*                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                     format_output = abap_true ).

      IF ld_billdata IS NOT INITIAL.
        ls_api_log-json = ld_billdata.
      ENDIF.

      DATA http_header_fields2  TYPE if_web_http_request=>name_value_pairs  .
      http_header_fields2 = VALUE #(
                                    ( name = if_web_http_header=>content_type value =  |application/json|  ) ).

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_api) =
*          cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/CancelBillData ' ).
            cl_http_destination_provider=>create_by_url( lv_url ).

          "create HTTP client by destination
          DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .


          lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).


*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

          lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).

          DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
*    DATA(http_status_code)  = lo_web_http_client->get_http_request( )->get_status( ).
          DATA(response_api)  =  lo_web_http_client_api->get_http_request( )->get_text( ).
          DATA(lv_status) = http_response_api->get_status( ).

          " --- NEW: Capture Status and Response Text ---
          ls_api_log-statuscode   = lv_status-code.
          ls_api_log-responsetext = response_api.
          IF response_api IS NOT INITIAL AND lv_status-code = '200'.
            ls_api_log-flag = 'X'.
            " --- UPDATED: Save API Log with New Fields ---
            IF ls_api_log IS NOT INITIAL.
              LOOP AT it_spr ASSIGNING FIELD-SYMBOL(<fs_lab>).
                MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
                 ENTITY zhims_i_zipd_spr
                   CREATE BY \_canlog
                     AUTO FILL CID
                     " Added fields: StatusCode, ResponseText
                     FIELDS ( logid patientid admid sprno zdate ztime url json
                     flag systemdate systemtime  statuscode responsetext status )
                     WITH VALUE #(
                      FOR ls_c IN it_spr WHERE ( sprno = <fs_lab>-sprno )
                         ( %is_draft = ls_c-%is_draft
                          %key      = ls_c-%key
                           %target   = VALUE #(
                             ( %is_draft  = ls_c-%is_draft
                               patientid    = ls_api_log-patientid
                               logid        = ls_api_log-logid
                               admid        = ls_api_log-adm_id
                               sprno        = ls_api_log-sprno
                               zdate        = ls_api_log-zdate
                               ztime        = ls_api_log-ztime
                               url          = ls_api_log-url
                               json         = ls_api_log-json
                               flag         = ls_api_log-flag
                               systemdate   = ls_api_log-system_date
                               systemtime   = ls_api_log-system_time
                               status       = ls_api_log-status

                               " New Assignments
                                 statuscode   = ls_api_log-statuscode
                                 responsetext = ls_api_log-responsetext
*                                 zcreatedby  = ls_api_log-zcreatedby
*                                 zcreatedat  = ls_api_log-zcreatedat

                               %control = VALUE #(
                                 patientid    = if_abap_behv=>mk-on
                                 logid    = if_abap_behv=>mk-on
                                 admid        = if_abap_behv=>mk-on
                                 sprno        = if_abap_behv=>mk-on
                                 zdate        = if_abap_behv=>mk-on
                                 ztime        = if_abap_behv=>mk-on
                                 url          = if_abap_behv=>mk-on
                                 json         = if_abap_behv=>mk-on
                                 flag         = if_abap_behv=>mk-on
                                 systemdate   = if_abap_behv=>mk-on
                                 systemtime   = if_abap_behv=>mk-on
                                 status   = if_abap_behv=>mk-on

                                 " New Controls
                                   statuscode   = if_abap_behv=>mk-on
                                   responsetext  = if_abap_behv=>mk-on
*                                   zcreatedby   = if_abap_behv=>mk-on
*                                   zcreatedat   = if_abap_behv=>mk-on
                               )
                             )
                           )
                         )
                     )
                     REPORTED DATA(it_reported)
                     FAILED DATA(it_failed)
                     MAPPED DATA(it_mapped).
              ENDLOOP.
            ENDIF.
          ELSE.
            " FAILURE CASE
            ls_api_log-flag = ''.

            LOOP AT it_spr ASSIGNING FIELD-SYMBOL(<fs_err_item>).
              APPEND VALUE #( %tky = <fs_err_item>-%tky ) TO failed-zhims_i_zipd_spr_item.
              APPEND VALUE #(
                %tky = <fs_err_item>-%tky
                %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text     =  |API Error ({ lv_status-code })|
                       )
              ) TO reported-zhims_i_zipd_spr_item.
            ENDLOOP.

          ENDIF.

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).
          " EXCEPTION CASE
          LOOP AT it_spr ASSIGNING <fs_err_item>.
            APPEND VALUE #( %tky = <fs_err_item>-%tky ) TO failed-zhims_i_zipd_spr_item.
            APPEND VALUE #(
              %tky = <fs_err_item>-%tky
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'API Connection Error.'
                     )
            ) TO reported-zhims_i_zipd_spr_item.
          ENDLOOP.
      ENDTRY.

      """"""""""""""""""""""""""""""""""""""""""""""""""

    ENDIF.
  ENDMETHOD.

  METHOD valid_spr_amt.
    DATA report_error LIKE LINE OF reported-zhims_i_zipd_spr_item.
    DATA failed_error LIKE LINE OF failed-zhims_i_zipd_spr_item.
    DATA lv_exqty TYPE i.
    DATA it_service TYPE STANDARD TABLE OF zipd_spr_item .
    DATA error_name TYPE sxco_ad_object_name.
    READ ENTITY IN LOCAL MODE
       zhims_i_zipd_spr_item ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_service).
    MOVE-CORRESPONDING lt_service TO it_service.
    SORT it_service BY matnr.
    DATA(total_row)  = lines( it_service ).

    LOOP AT lt_service INTO DATA(ls_item)  .

      IF ls_item-matnr IS INITIAL.                   "changed on 16.05.25
        error_name =  'Matnr'.
        DATA(error) = CONV string( '' ).
        TRY.
            error = xco_cp_abap_repository=>object->dtel->for( |MATNR| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |{ ls_item-sarvpackage } is not maintained | ).

        APPEND report_error  TO reported-zhims_i_zipd_spr_item.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_zipd_spr_item.
        CLEAR: failed_error.
      ENDIF.
      IF ls_item-amt LE 0.
        error_name =  'Amount'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = | Maintain the { ls_item-sarvpackage } price | ).

        APPEND report_error  TO reported-zhims_i_zipd_spr_item.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_zipd_spr_item.
        CLEAR: failed_error.

      ENDIF.
      LOOP AT it_service INTO DATA(wa_ser) WHERE matnr = ls_item-matnr.
        DATA lv_count TYPE i.
        lv_count += 1.
        IF lv_count = 2.
          error_label = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-information
                                                       text       = | Duplicate { wa_ser-sarvpackage } Entry | ).

          APPEND report_error  TO reported-zhims_i_zipd_spr_item.
          CLEAR: report_error.
*          APPEND failed_error TO failed-ZHIMS_I_ZIPD_SPR_ITEM.
*          CLEAR: failed_error.
        ENDIF.
      ENDLOOP.
      CLEAR : lv_count, it_service.
*      SELECT COUNT(*) FROM
*      zservices_dt WHERE sermatnr = @ls_item-sermatnr
*      AND opd_id = @ls_item-opd_id
*      AND payer = @ls_item-payer
*      AND payeruhid = @ls_item-payeruhid
*      INTO @DATA(lv_count).


    ENDLOOP.
  ENDMETHOD.

  METHOD servicetype.

    " 1. Read the Item Data (Material)
    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY zhims_i_zipd_spr_item
      FIELDS ( matnr )
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_items).

    " 2. Prepare internal table for updates
    DATA: lt_update TYPE TABLE FOR UPDATE zhims_i_zipd_spr_item.
    DATA: lv_text TYPE char20.

    LOOP AT lt_items INTO DATA(ls_item).

      " Default Values (Internal)
      lv_text  = ''.  "'Internal Service'.
      DATA(lv_color) = 0. " Neutral (Grey)

      " 3. Check ZSERVICE_CONFIG table
      IF ls_item-matnr IS NOT INITIAL.
        SELECT SINGLE service_type
          FROM zservice_config
          WHERE material = @ls_item-matnr
          INTO @DATA(lv_type).

        " If Config found AND is External ('E')
        IF sy-subrc = 0 AND lv_type = 'E'.
          lv_text  = 'External Service'.
          lv_color = 1. " Red (Negative)
        ENDIF.
      ENDIF.

      " 4. Add to Update Queue
      APPEND VALUE #(
        %tky               = ls_item-%tky
        servicetypetag         = lv_text
        servicetypecriticality = lv_color
        %control-servicetypetag = if_abap_behv=>mk-on
        %control-servicetypecriticality = if_abap_behv=>mk-on
      ) TO lt_update.

    ENDLOOP.

    " 5. Apply Updates to the Transactional Buffer
    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
        ENTITY zhims_i_zipd_spr_item
        UPDATE FIELDS ( servicetypetag servicetypecriticality )
        WITH lt_update.
    ENDIF.

  ENDMETHOD.

  METHOD timecalculate.

    READ ENTITIES OF zhims_i_zipd_spr IN LOCAL MODE
      ENTITY  zhims_i_zipd_spr_item
      ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_spr).

    LOOP AT it_spr INTO DATA(ls_spr_item).
      SELECT *
      FROM zipd_spr_item
      WHERE adm_id = @ls_spr_item-AdmId
      AND Matnr = @ls_spr_item-Matnr
      INTO @DATA(ls_spr)
      UP TO 1 ROWS.
      ENDSELECT.

      SELECT *
      FROM zipd_spr
      WHERE adm_id = @ls_spr_item-AdmId
      INTO @DATA(ls_spr_head)
      UP TO 1 ROWS.
      ENDSELECT.

      IF ls_spr IS NOT INITIAL.

        DATA(lv_current_timestamp) = utclong_current( ).
        DATA(lv_48_hours_ago) = utclong_add( val   = lv_current_timestamp
                                             hours = -48 ).

        TRY.
            " Get the time zone from the user's master data
            DATA(lv_tz) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            lv_tz = 'INDIA'.
        ENDTRY.

        CONVERT UTCLONG lv_48_hours_ago
        TIME ZONE 'INDIA'
        INTO DATE DATA(lv_utc_date)
             TIME DATA(lv_utc_time).

       CONVERT DATE lv_utc_date
       TIME lv_utc_time
       TIME ZONE lv_tz
       INTO UTCLONG lv_48_hours_ago.

        CONVERT DATE ls_spr_head-Zsystdate
                TIME ls_spr_head-Zsysttime
                TIME ZONE lv_tz
                INTO UTCLONG DATA(lv_timestamp).

        IF lv_timestamp < lv_48_hours_ago.

          DATA : textbox TYPE zde_char200.
          CONCATENATE 'The service:' ls_spr-sarvpackage 'has already been provided to this patient within the last 48 hours' INTO textbox.

          DATA : reported_bill LIKE LINE OF reported-zhims_i_zipd_spr.
          reported_bill-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-warning
                                                         text       = textbox ).
          APPEND reported_bill TO reported-zhims_i_zipd_spr.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
