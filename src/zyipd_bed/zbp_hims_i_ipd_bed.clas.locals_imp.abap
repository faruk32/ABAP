CLASS lsc_zhims_i_ipd_bed DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.
    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_bed IMPLEMENTATION.

  METHOD save_modified.
    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: lt_bill_head_item TYPE TABLE OF zbill_head_item.
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).

    DATA: lt_bed_hdr_crt  TYPE STANDARD TABLE OF zipd_bed,
*          lt_bed_hdr_upd  TYPE STANDARD TABLE OF zipd_bed,
          lt_bed_item_crt TYPE STANDARD TABLE OF zipd_bed_item,
          lt_bed_item     TYPE STANDARD TABLE OF zipd_bed_item,
          ls_bed_item_crt TYPE  zipd_bed_item.

    IF create-zhims_i_ipd_bed_item IS NOT INITIAL.
      LOOP AT create-zhims_i_ipd_bed_item INTO DATA(ls_crt_ipd_bed).
        ls_bed_item_crt-adm_id       = ls_crt_ipd_bed-admid.
        ls_bed_item_crt-patient_id   = ls_crt_ipd_bed-patientid.
        ls_bed_item_crt-sl_no        = ls_crt_ipd_bed-slno.
        ls_bed_item_crt-presentbed   = ls_crt_ipd_bed-presentbed.
        ls_bed_item_crt-presentbedid = ls_crt_ipd_bed-presentbedid.
        ls_bed_item_crt-changablebed = ls_crt_ipd_bed-changablebed.
        ls_bed_item_crt-changablebedid = ls_crt_ipd_bed-changablebedid.
        ls_bed_item_crt-rate         = ls_crt_ipd_bed-rate.
        ls_bed_item_crt-noofdays     = ls_crt_ipd_bed-noofdays.
        ls_bed_item_crt-charge       = ls_crt_ipd_bed-charge.
        ls_bed_item_crt-cuky_field   = ls_crt_ipd_bed-cukyfield.
        ls_bed_item_crt-fromdt       = ls_crt_ipd_bed-fromdt.
        ls_bed_item_crt-todt         = ls_crt_ipd_bed-todt.

        APPEND ls_bed_item_crt TO lt_bed_item_crt.
        CLEAR: ls_bed_item_crt.
      ENDLOOP.
    ENDIF.
    IF update-zhims_i_ipd_bed_item IS NOT INITIAL.
      LOOP AT update-zhims_i_ipd_bed_item INTO DATA(ls_upd_ipd_bed).
        ls_bed_item_crt-adm_id       = ls_upd_ipd_bed-admid.
        ls_bed_item_crt-patient_id   = ls_upd_ipd_bed-patientid.
        ls_bed_item_crt-sl_no        = ls_upd_ipd_bed-slno.
        ls_bed_item_crt-presentbed   = ls_upd_ipd_bed-presentbed.
        ls_bed_item_crt-presentbedid = ls_upd_ipd_bed-presentbedid.
        ls_bed_item_crt-changablebed = ls_upd_ipd_bed-changablebed.
        ls_bed_item_crt-changablebedid = ls_upd_ipd_bed-changablebedid.
        ls_bed_item_crt-rate         = ls_upd_ipd_bed-rate.
        ls_bed_item_crt-noofdays     = ls_upd_ipd_bed-noofdays.
        ls_bed_item_crt-charge       = ls_upd_ipd_bed-charge.
        ls_bed_item_crt-cuky_field   = ls_upd_ipd_bed-cukyfield.
        ls_bed_item_crt-fromdt       = ls_upd_ipd_bed-fromdt.
        ls_bed_item_crt-todt         = ls_upd_ipd_bed-todt.


        APPEND ls_bed_item_crt TO lt_bed_item_crt.
        CLEAR: ls_bed_item_crt.
      ENDLOOP.
    ENDIF.
*****************************************************CHANGES FOR CANTEEN.done By Anannya Halder 26.08.2025************************************************
    IF  lt_bed_item_crt IS NOT INITIAL.
      MOVE-CORRESPONDING lt_bed_item_crt TO lt_bed_item.
      SORT lt_bed_item ASCENDING.
      LOOP AT lt_bed_item INTO DATA(ls_item).
        SELECT SINGLE * FROM zcanteen WHERE patientid = @ls_item-patient_id AND admid = @ls_item-adm_id
       INTO @DATA(ls_canteen).
        ls_canteen-bedid = ls_item-changablebedid.
        SELECT SINGLE ward_desc FROM zbed_master_dtld WHERE bedid = @ls_item-changablebedid INTO @DATA(lv_bedward).
        ls_canteen-ward = lv_bedward.
        MODIFY zcanteen FROM @ls_canteen.

      ENDLOOP.
    ENDIF.
***********************************************************************************************************************************************************
    DATA(lt_bed_item_del) = lt_bed_item_crt.

    DELETE lt_bed_item_crt WHERE sl_no = '3301'.
*    DELETE lt_bed_item_crt WHERE sl_no = '3301'.
    IF lt_bed_item_crt IS NOT INITIAL.
*      LOOP AT lt_bed_item_crt INTO ls_bed_item_crt.
      DATA(ls_bed_single) = lt_bed_item_crt[ 1 ].
      DATA(lv_adm_id) = ls_bed_single-adm_id.

      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
      WHERE patient_id = @ls_bed_single-patient_id
      AND adm_id = @ls_bed_single-adm_id
      INTO @DATA(lv_bill_no).

      SELECT SINGLE * FROM zipd_adm
      WHERE patient_id = @ls_bed_single-patient_id
      AND adm_id = @lv_adm_id
      INTO @DATA(ls_admission).

      SELECT SINGLE * FROM zipd_discharge
      WHERE zpatientid = @ls_bed_single-patient_id
      AND zadmissionid = @lv_adm_id
      INTO @DATA(ls_discharge).

      DATA(today) = cl_abap_context_info=>get_system_date( ).

      DATA: lv_admdt TYPE zipd_adm_pack_hd-dbillfrom,
            lv_enddt TYPE zipd_adm_pack_hd-dbillfrom.

      lv_admdt = ls_admission-eff_date.
      IF ls_discharge-zeffectdt IS NOT INITIAL.
        lv_enddt = ls_discharge-zeffectdt.
      ELSE.
        lv_enddt = today.
      ENDIF.

      SELECT * FROM zipd_adm_pack_hd
      WHERE patient_id = @ls_bed_single-patient_id
      AND adm_id = @lv_adm_id
      INTO TABLE @DATA(lt_adm_pack).


      DATA lt_dates TYPE zcl_adm_pack_billhead_gen=>tt_date.
      DATA lt_dates_del TYPE zcl_adm_pack_billhead_gen=>tt_date.
      DATA lt_dates_exclude TYPE zcl_adm_pack_billhead_gen=>tt_date.

      DATA : lt_ipdadm_billhead TYPE STANDARD TABLE OF zipd_adm_pack_dt. " Final bill head for decidng create or update

      DATA : lt_ipdadm_subbillhead TYPE STANDARD TABLE OF zipd_adm_bill_sh. " Final Sub Bill Head for decidng create or update

      DATA : lt_ipdadm_service TYPE STANDARD TABLE OF zipd_adm_pck_srv.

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
          DATA low_date TYPE zipd_adm_pack_hd-validfrom.
          DATA high_date TYPE zipd_adm_pack_hd-validfrom.
*        LOOP AT ls_header INTO DATA(adm_pack).
          IF low_date IS INITIAL.
            low_date = lv_enddt.
          ENDIF.
          IF high_date IS INITIAL.
            high_date = lv_admdt.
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
                      adm_date = lv_admdt
                      discharge_date = lv_enddt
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
*      lt_dates_del = CONV #( lt_dates_exclude ).

        DATA ls_date LIKE LINE OF lt_dates.
        LOOP AT lt_dates_exclude INTO DATA(ls_date_excl_del).
          ls_date = ls_date_excl_del.
          DELETE lt_dates WHERE table_line = ls_date.
          CLEAR: ls_date.
        ENDLOOP.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded BillHead of Bed in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: billhead_flg TYPE abap_boolean.
        billhead_flg = abap_false.
        IF  lt_ipdadm_billhead IS NOT INITIAL.
          LOOP AT lt_ipdadm_billhead INTO DATA(ls_ipdadm_billhead).
            IF ls_ipdadm_billhead-bill_head = 'BED CHARGES'.
              billhead_flg = abap_true.
            ENDIF.
          ENDLOOP.
          IF billhead_flg = abap_true.
            APPEND LINES OF lt_dates_exclude TO lt_dates.
          ENDIF.
        ENDIF.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded Sub BillHead of Bed in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: subbillhead_flg TYPE abap_boolean.
        subbillhead_flg = abap_false.
        IF  lt_ipdadm_subbillhead IS NOT INITIAL.
          LOOP AT lt_ipdadm_subbillhead INTO DATA(ls_ipdadm_subbillhead).
            IF ls_ipdadm_subbillhead-bill_subhead = 'BED CHARGES'.
              subbillhead_flg = abap_true.
            ENDIF.
          ENDLOOP.
          IF subbillhead_flg = abap_true.
            APPEND LINES OF lt_dates_exclude TO lt_dates.
          ENDIF.
        ENDIF.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Excluded Service of Bed in package
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

        DATA: lv_excludesrv_dt TYPE zdate.
        IF  lt_ipdadm_service IS NOT INITIAL.
          LOOP AT lt_ipdadm_service INTO DATA(ls_ipdadm_service).
            IF ls_ipdadm_service-matgrp IS NOT INITIAL.
              SELECT SINGLE * FROM zfinalbillhead
              WHERE mtart = @ls_ipdadm_service-matgrp
              INTO @DATA(ls_finalbillhead).
              IF ls_finalbillhead-billhead = 'BED CHARGES'.
                lv_excludesrv_dt = ls_ipdadm_service-pkgdate.
              ENDIF.
              IF lv_excludesrv_dt IS NOT INITIAL.
                APPEND  lv_excludesrv_dt TO lt_dates.
                CLEAR: lv_excludesrv_dt.
              ENDIF.
            ENDIF.
          ENDLOOP.

        ENDIF.

      ELSE.
        low_date = lv_enddt.
        high_date = lv_admdt.

        lt_dates = lo_billhead->collectdate(
                                                          adm_date = lv_admdt
                                                          discharge_date = lv_enddt
                                                          low_date = low_date
                                                          high_date = high_date ).

      ENDIF.

      IF ls_admission-adm_date IS NOT INITIAL.
        SELECT * FROM zipd_bed_item
            WHERE patient_id = @ls_bed_single-patient_id
            AND adm_id = @ls_bed_single-adm_id
            INTO TABLE @DATA(lt_old_bed_item).
        IF lt_old_bed_item IS NOT INITIAL.
          DELETE lt_old_bed_item WHERE sl_no = '3301'.
        ENDIF.


        DATA ls_incl_dates LIKE LINE OF lt_dates.
        DATA: lt_ipd_table_dump TYPE TABLE OF zipd_table_dump,
              ls_ipd_table_dump TYPE zipd_table_dump.
        DATA: lt_pobh_bed TYPE TABLE OF zpobh_bed,
              ls_pobh_bed TYPE zpobh_bed.
        DATA: lt_patbh_bed TYPE TABLE OF zpatbh_bed,
              ls_patbh_bed TYPE zpatbh_bed.
        DATA: lt_bed_item_expand TYPE TABLE OF zipd_bed_item,
              ls_bed_item_expand TYPE zipd_bed_item.
        CLEAR: ls_date.
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " Delete Bed transfer which is in same date but not latest
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        DATA: lt_bed_item_temp LIKE lt_bed_item_crt,
              ls_bed_item_temp LIKE LINE OF lt_bed_item_crt.

        LOOP AT lt_bed_item_crt INTO ls_bed_item_crt.
          SELECT MAX( sl_no ) FROM @lt_bed_item_crt AS bed WHERE todt = @ls_bed_item_crt-todt
          INTO @DATA(lv_mx_slno).
          SELECT SINGLE * FROM @lt_bed_item_crt AS beditem
          WHERE adm_id = @ls_bed_item_crt-adm_id
          AND sl_no = @lv_mx_slno
          INTO @ls_bed_item_temp.
          APPEND ls_bed_item_temp TO lt_bed_item_temp.
          CLEAR: ls_bed_item_temp.
        ENDLOOP.
        SORT lt_bed_item_temp BY todt DESCENDING.
        DELETE ADJACENT DUPLICATES FROM lt_bed_item_temp COMPARING todt.
        lt_bed_item_crt = lt_bed_item_temp.
        LOOP AT lt_bed_item_crt INTO ls_bed_item_crt.
          IF ls_bed_item_crt-noofdays IS INITIAL.
            ls_bed_item_crt-noofdays = 1.
          ENDIF.

          IF ls_bed_item_crt-noofdays IS NOT INITIAL.
            ls_date = ls_bed_item_crt-fromdt.
            DO ls_bed_item_crt-noofdays TIMES.
              ls_bed_item_expand =  ls_bed_item_crt .
              ls_bed_item_expand-rate =  ls_bed_item_crt-charge .
              ls_bed_item_expand-noofdays = 1.
              ls_bed_item_expand-fromdt = ls_date.
              APPEND ls_bed_item_expand TO lt_bed_item_expand.
              ls_date += 1.
              CLEAR: ls_bed_item_expand.
            ENDDO.
          ENDIF.
        ENDLOOP.
        LOOP AT lt_dates INTO ls_incl_dates.
          LOOP AT lt_bed_item_expand INTO DATA(ls_bed_item) WHERE fromdt = ls_incl_dates.
            DELETE lt_old_bed_item
            WHERE sl_no = ls_bed_item-sl_no
            AND patient_id = ls_bed_item-patient_id
            AND adm_id = ls_bed_item-adm_id.

            DATA(lv_bed_charges) = CONV zamount( '' ).
            lv_bed_charges =  ls_bed_item-charge * ls_bed_item-noofdays .
            lo_billhead->create_bill_head(
            EXPORTING
            iv_adm_id = lv_adm_id " ls_spr_item-adm_id
            iv_amount = lv_bed_charges
            iv_billhead  = 'BED CHARGES'
            iv_subbillhead  = 'BED CHARGES'
            IMPORTING
            es_bill_head_item = ls_bill_head_item

             ).
            IF  ls_admission-adm_id IS NOT INITIAL.
              ls_ipd_table_dump-admid         = ls_admission-adm_id.
              ls_ipd_table_dump-patientid     = ls_bed_item-patient_id.
              ls_ipd_table_dump-extrakey      = ls_bed_item-sl_no.
              ls_ipd_table_dump-currentdate   = ls_bed_item-fromdt.
              ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
              IF ls_bed_item-changablebed IS NOT INITIAL.
                ls_ipd_table_dump-matnr = ls_bed_item-changablebedid.
                ls_ipd_table_dump-matdesc   = ls_bed_item-changablebed.
*              ls_ipd_table_dump-matgrp    = ls_bed_item-vdate.
              ELSE.
                ls_ipd_table_dump-matnr = ls_bed_item-presentbedid.
                ls_ipd_table_dump-matdesc   = ls_bed_item-presentbed.
              ENDIF.
              ls_ipd_table_dump-billhead    = 'BED CHARGES'.
              ls_ipd_table_dump-subbillhead = 'BED CHARGES'.
              ls_ipd_table_dump-payer     = ls_admission-payer_cat.
              ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
              ls_ipd_table_dump-payername = ls_admission-payer.
              ls_ipd_table_dump-rate      = ls_bed_item-charge.
*              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
              APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
              CLEAR : ls_ipd_table_dump.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Bed Charges for Posting Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_pobh_bed-patientid      = ls_bed_item-patient_id.
              ls_pobh_bed-ipdbill        = ''.
              ls_pobh_bed-itmno          = ls_bed_item-sl_no.
              ls_pobh_bed-currentdate    = ls_bed_item-fromdt.
              IF ls_bed_item-presentbedid IS NOT INITIAL.
*                ls_pobh_bed-matnr  = ls_bed_item-changablebedid.  // Commented By rajib 07-02-2025
*                ls_pobh_bed-matdesc   = ls_bed_item-changablebed.
                ls_pobh_bed-matnr   = ls_bed_item-presentbedid.
                ls_pobh_bed-matdesc   = ls_bed_item-presentbed.
*              ls_ipd_table_dump-matgrp    = ls_bed_item-vdate.
*              ELSE.
*                ls_pobh_bed-matnr = ls_bed_item-presentbedid.
*                ls_pobh_bed-matdesc   = ls_bed_item-presentbed.
              ENDIF.
              ls_pobh_bed-rate           = ls_bed_item-charge.
              ls_pobh_bed-amount           = ls_bed_item-rate.
              ls_pobh_bed-noofdays           = ls_bed_item-noofdays.
              ls_pobh_bed-admid          = ls_admission-adm_id.
              ls_pobh_bed-admissiondate  = ls_admission-eff_date.
              ls_pobh_bed-cukyfield      = 'INR'.
              ls_pobh_bed-billhead       = 'BED CHARGES'.
              ls_pobh_bed-subbillhead    = 'BED CHARGES'.
              ls_pobh_bed-payercat       = ls_admission-payer_cat.
              ls_pobh_bed-payeruhid      = ls_admission-payeruhid.
              ls_pobh_bed-payername      = ls_admission-payer.

*              ls_ipd_table_dump-consumflag = ls_bed_item-vdate.
              APPEND ls_pobh_bed TO lt_pobh_bed.
              CLEAR : ls_pobh_bed.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Bed Charges for Patient Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_patbh_bed-patientid      = ls_bed_item-patient_id.
*              ls_patbh_bed-ipdbill        = lv_bill_no.
              ls_patbh_bed-itmno          = ls_bed_item-sl_no.
              ls_patbh_bed-currentdate    = ls_bed_item-fromdt.
*              IF ls_bed_item-changablebedid IS NOT INITIAL.
*                ls_patbh_bed-matnr  = ls_bed_item-changablebedid.
*                ls_patbh_bed-matdesc   = ls_bed_item-changablebed.
**              ls_ipd_table_dump-matgrp    = ls_bed_item-vdate.
*              ELSE.
              ls_patbh_bed-matnr = ls_bed_item-presentbedid.
              ls_patbh_bed-matdesc   = ls_bed_item-presentbed.
*              ENDIF.
              ls_patbh_bed-rate           = ls_bed_item-charge.
              ls_patbh_bed-amount         = ls_bed_item-rate.
              ls_patbh_bed-noofdays       = ls_bed_item-noofdays.
              ls_patbh_bed-cukyfield      = 'INR'.
              ls_patbh_bed-admid          = ls_admission-adm_id.
              ls_patbh_bed-admissiondate  = ls_admission-eff_date.

              ls_patbh_bed-billhead       = 'BED CHARGES'.
              ls_patbh_bed-subbillhead    = 'BED CHARGES'.
              ls_patbh_bed-payercat       = ls_admission-payer_cat.
              ls_patbh_bed-payeruhid      = ls_admission-payeruhid.
              ls_patbh_bed-payername      = ls_admission-payer.

              APPEND ls_patbh_bed TO lt_patbh_bed.
              CLEAR : ls_patbh_bed.

            ENDIF.
            COLLECT ls_bill_head_item INTO lt_bill_head_item.
            CLEAR: ls_bill_head_item.

          ENDLOOP.
        ENDLOOP.
*      Old Bed Data

        LOOP AT lt_dates INTO ls_incl_dates.
          LOOP AT lt_old_bed_item INTO DATA(ls_old_bed_item) WHERE fromdt = ls_incl_dates.
            DATA(lv_old_bed_charges) = CONV zamount( '' ).
            lv_old_bed_charges =  ls_old_bed_item-charge * ls_old_bed_item-noofdays .
            lo_billhead->create_bill_head(
            EXPORTING
            iv_adm_id = lv_adm_id " ls_spr_item-adm_id
            iv_amount = lv_old_bed_charges
            iv_billhead = 'BED CHARGES'
            iv_subbillhead = 'BED CHARGES'
            IMPORTING
            es_bill_head_item = ls_bill_head_item

             ).
            IF  ls_admission-adm_id IS NOT INITIAL.
              ls_ipd_table_dump-admid     = ls_admission-adm_id.
              ls_ipd_table_dump-patientid = ls_old_bed_item-patient_id.
              ls_ipd_table_dump-extrakey  = ls_old_bed_item-sl_no.
              ls_ipd_table_dump-currentdate   = ls_old_bed_item-fromdt.
              ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
*              ls_ipd_table_dump-matnr = ls_bed_item-vdate.
*              ls_ipd_table_dump-matdesc   = ls_bed_item-vdate.
*              ls_ipd_table_dump-matgrp    = ls_bed_item-vdate.
              ls_ipd_table_dump-billhead    = 'BED CHARGES'.
              ls_ipd_table_dump-subbillhead = 'BED CHARGES'.
              ls_ipd_table_dump-payer       = ls_admission-payer_cat.
              ls_ipd_table_dump-payeruhid   = ls_admission-payeruhid.
              ls_ipd_table_dump-payername   = ls_admission-payer.
              ls_ipd_table_dump-rate        = ls_old_bed_item-charge.
*              ls_ipd_table_dump-consumflag = ls_bed_item-vdate.
              APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
              CLEAR : ls_ipd_table_dump.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Bed Charges for Posting Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_pobh_bed-patientid      = ls_old_bed_item-patient_id.
              ls_pobh_bed-ipdbill        = ''.
*              ls_pobh_bed-itmno          = ls_old_bed_item-sl_no.
              ls_pobh_bed-currentdate    = ls_old_bed_item-fromdt.
*              IF ls_bed_item-changablebedid IS NOT INITIAL.
*                ls_pobh_bed-matnr  = ls_old_bed_item-changablebedid.
*                ls_pobh_bed-matdesc   = ls_old_bed_item-changablebed.
**              ls_ipd_table_dump-matgrp    = ls_bed_item-vdate.
*              ELSE.
              ls_pobh_bed-matnr = ls_old_bed_item-presentbedid.
              ls_pobh_bed-matdesc   = ls_old_bed_item-presentbed.
*              ENDIF.
              ls_pobh_bed-rate           = ls_old_bed_item-charge.
              ls_pobh_bed-amount         = ls_old_bed_item-rate.
              ls_pobh_bed-noofdays       = ls_old_bed_item-noofdays.
              ls_pobh_bed-cukyfield      = 'INR'.
              ls_pobh_bed-admid          = ls_admission-adm_id.
              ls_pobh_bed-admissiondate  = ls_admission-eff_date.

              ls_pobh_bed-billhead       = 'BED CHARGES'.
              ls_pobh_bed-subbillhead    = 'BED CHARGES'.
              ls_pobh_bed-payercat       = ls_admission-payer_cat.
              ls_pobh_bed-payeruhid      = ls_admission-payeruhid.
              ls_pobh_bed-payername      = ls_admission-payer.
*              ls_pobh_bed-rate           = ls_old_bed_item-charge.
*              ls_ipd_table_dump-consumflag = ls_bed_item-vdate.
              APPEND ls_pobh_bed TO lt_pobh_bed.
              CLEAR : ls_pobh_bed.
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              " Bed Charges for Patient Bill
              """"""""""""""""""""""""""""""""""""""""""""""""""""""""
              "key
              ls_patbh_bed-patientid      = ls_old_bed_item-patient_id.
              ls_patbh_bed-ipdbill        = ''.
*              ls_patbh_bed-itmno          = ls_old_bed_item-sl_no.
              ls_patbh_bed-currentdate    = ls_old_bed_item-fromdt.
*              IF ls_bed_item-changablebedid IS NOT INITIAL.
*                ls_patbh_bed-matnr  = ls_old_bed_item-changablebedid.
*                ls_patbh_bed-matdesc   = ls_old_bed_item-changablebed.
**              ls_ipd_table_dump-matgrp    = ls_bed_item-vdate.
*              ELSE.
              ls_patbh_bed-matnr = ls_old_bed_item-presentbedid.
              ls_patbh_bed-matdesc   = ls_old_bed_item-presentbed.
*              ENDIF.
              ls_patbh_bed-rate           = ls_old_bed_item-charge.
              ls_patbh_bed-amount         = ls_old_bed_item-rate.
              ls_patbh_bed-noofdays       = ls_old_bed_item-noofdays.
              ls_patbh_bed-cukyfield      = 'INR'.
              ls_patbh_bed-admid          = ls_admission-adm_id.
              ls_patbh_bed-admissiondate  = ls_admission-eff_date.

              ls_patbh_bed-billhead       = 'BED CHARGES'.
              ls_patbh_bed-subbillhead    = 'BED CHARGES'.
              ls_patbh_bed-payercat       = ls_admission-payer_cat.
              ls_patbh_bed-payeruhid      = ls_admission-payeruhid.
              ls_patbh_bed-payername      = ls_admission-payer.
*              ls_patbh_bed-rate           = ls_old_bed_item-charge.
*
*              ls_ipd_table_dump-consumflag = ls_bed_item-vdate.
              APPEND ls_patbh_bed TO lt_patbh_bed.
              CLEAR : ls_patbh_bed.
            ENDIF.
            COLLECT ls_bill_head_item INTO lt_bill_head_item.
            CLEAR: ls_bill_head_item.
          ENDLOOP.
        ENDLOOP.
        DATA(lv_item) = CONV zitm_no( '' ).
        LOOP AT lt_bill_head_item ASSIGNING FIELD-SYMBOL(<fs_billhead_item>).
*          **** Discount
          SELECT SINGLE * FROM zbillhead_disc WHERE billhead = @<fs_billhead_item>-bill_head
          AND payer = @ls_admission-payer
          AND payeruhid = @ls_admission-payerid
          AND billhead = 'BED CHARGES'
          AND discount IS NOT INITIAL
          INTO @DATA(ls_billhead_disc).
          IF ls_billhead_disc-discount IS INITIAL.
            SELECT SINGLE * FROM zbillhead_disc WHERE billhead = @<fs_billhead_item>-bill_head
            AND payer = @ls_admission-payer
            AND payeruhid IS INITIAL
            AND billhead = 'BED CHARGES'
          AND discount IS NOT INITIAL
            INTO @ls_billhead_disc.
          ENDIF.

          SELECT SINGLE * FROM zbill_head_item
          WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
          AND bill_head = 'BED CHARGES'
*          AND bill_subhead = @<fs_billhead_item>-bill_subhead
          INTO @DATA(ls_bill_head_item_exist).
          IF ls_bill_head_item_exist IS NOT INITIAL.
*        this is for update scenario
            <fs_billhead_item>-itm_no = ls_bill_head_item_exist-itm_no.
            <fs_billhead_item>-cuky = 'INR'.
            <fs_billhead_item>-discount_per = ls_billhead_disc-discount.
            <fs_billhead_item>-discount_rs = <fs_billhead_item>-amount * ( ls_billhead_disc-discount / 100 ).
            <fs_billhead_item>-net_amount = <fs_billhead_item>-amount - <fs_billhead_item>-discount_rs.

          ELSE.
*        this is for create scenario
*            IF lv_item IS INITIAL.
*              SELECT MAX( itm_no ) FROM zbill_head_item
*              WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
*              AND patient_id = @<fs_billhead_item>-patient_id INTO @lv_item.
*            ENDIF.
            DATA(lv_item_i) = CONV i( lv_item ).
            lv_item_i = 1.
            lv_item = CONV #( lv_item_i ).
            <fs_billhead_item>-itm_no = lv_item.
            <fs_billhead_item>-bill_head = 'BED CHARGES'.
            <fs_billhead_item>-bill_subhead = 'BED CHARGES'.
            <fs_billhead_item>-cuky = 'INR'.
            <fs_billhead_item>-discount_per = ls_billhead_disc-discount.
            <fs_billhead_item>-discount_rs = <fs_billhead_item>-amount * ( ls_billhead_disc-discount / 100 ).
            <fs_billhead_item>-net_amount = <fs_billhead_item>-amount - <fs_billhead_item>-discount_rs.
          ENDIF.
        ENDLOOP.

        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
        " For day Care Patient
        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*        IF  lt_dates IS INITIAL.
*          CLEAR: ls_bed_item_crt.
*          SORT lt_bed_item_crt BY sl_no DESCENDING.
*          DATA: ls_bed_item_daycare LIKE ls_bed_item_crt.
**          LOOP AT lt_bed_item_crt INTO ls_bed_item_crt WHERE fromdt = ls_bed_item_crt-todt.
*          ls_bed_item_daycare  = lt_bed_item_crt[ 1 ] .
**          ENDLOOP.
*          IF ls_bed_item_daycare-fromdt = ls_bed_item_daycare-todt.
*            IF ls_admission-payerid  IS NOT INITIAL.
*              SELECT SINGLE * FROM zi_payer_bed_item
*              WHERE bedid = @ls_bed_item_daycare-changablebedid
*              AND payer = @ls_admission-payer
*              AND uhid = @ls_admission-payerid
*              INTO @DATA(ls_ratestruct).
*            ENDIF.
*            IF ls_ratestruct IS INITIAL.
*              SELECT SINGLE * FROM zi_payer_bed_item
*                WHERE bedid = @ls_bed_item_daycare-changablebedid
*                AND payer = @ls_admission-payer
*                AND uhid IS INITIAL
*                INTO @ls_ratestruct.
*            ENDIF.
*            ls_pobh_bed-patientid      = ls_admission-patient_id.
*            ls_pobh_bed-ipdbill        = ''.
*            ls_pobh_bed-currentdate    = ls_bed_item_daycare-todt.
*            ls_pobh_bed-matnr          = ls_bed_item_daycare-changablebedid.
*            ls_pobh_bed-matdesc        = ls_bed_item_daycare-changablebed.
*            ls_pobh_bed-rate           = ls_ratestruct-Rate.
*            ls_pobh_bed-amount         = ls_ratestruct-Rate.
*            ls_pobh_bed-noofdays       = 1.
*            ls_pobh_bed-cukyfield      = 'INR'.
*            ls_pobh_bed-admid          = ls_admission-adm_id.
*            ls_pobh_bed-admissiondate  = ls_admission-eff_date.
*            ls_pobh_bed-billhead       = 'BED CHARGES'.
*            ls_pobh_bed-subbillhead    = 'BED CHARGES'.
*            ls_pobh_bed-payercat       = ls_admission-payer_cat.
*            ls_pobh_bed-payeruhid      = ls_admission-payeruhid.
*            ls_pobh_bed-payername      = ls_admission-payer.
*            APPEND ls_pobh_bed TO lt_pobh_bed.
*            CLEAR : ls_pobh_bed.
**          ' PATIENT Bill BED '
*            ls_patbh_bed-patientid      = ls_admission-patient_id.
*            ls_patbh_bed-ipdbill        = ''.
*            ls_patbh_bed-currentdate    = ls_bed_item_daycare-todt.
*            ls_patbh_bed-matnr          = ls_bed_item_daycare-changablebedid.
*            ls_patbh_bed-matdesc        = ls_bed_item_daycare-changablebed.
*            ls_patbh_bed-rate           = ls_ratestruct-Rate.
*            ls_patbh_bed-amount         = ls_ratestruct-Rate.
*            ls_patbh_bed-noofdays       = 1.
*            ls_patbh_bed-cukyfield      = 'INR'.
*            ls_patbh_bed-admid          = ls_admission-adm_id.
*            ls_patbh_bed-admissiondate  = ls_admission-eff_date.
*            ls_patbh_bed-billhead       = 'BED CHARGES'.
*            ls_patbh_bed-subbillhead    = 'BED CHARGES'.
*            ls_patbh_bed-payercat       = ls_admission-payer_cat.
*            ls_patbh_bed-payeruhid      = ls_admission-payeruhid.
*            ls_patbh_bed-payername      = ls_admission-payer.
*            APPEND ls_patbh_bed TO lt_patbh_bed.
*            CLEAR : ls_patbh_bed.
*            SELECT SINGLE * FROM zbill_head_item
*              WHERE ipd_bill = @lv_bill_no
*              AND bill_head = 'BED CHARGES'
*              INTO @ls_bill_head_item_exist.
*            IF ls_bill_head_item_exist IS NOT INITIAL.
**        this is for update scenario
*              ls_bill_head_item_exist-itm_no = ls_bill_head_item_exist-itm_no.
*              ls_bill_head_item_exist-amount = ls_ratestruct-Rate.
*              ls_bill_head_item_exist-net_amount = ls_ratestruct-Rate.
*
*            ELSE.
*
*              lv_item_i = 1.
*              lv_item = CONV #( lv_item_i ).
*              ls_bill_head_item_exist-itm_no = lv_item.
*              ls_bill_head_item_exist-ipd_bill = lv_bill_no.
*              ls_bill_head_item_exist-patient_id = ls_admission-patient_id.
*              ls_bill_head_item_exist-net_amount = ls_bed_item_daycare-charge.
*              ls_bill_head_item_exist-amount = ls_bed_item_daycare-charge.
*              ls_bill_head_item_exist-bill_head = 'BED CHARGES'.
*              ls_bill_head_item_exist-bill_subhead = 'BED CHARGES'.
*              ls_bill_head_item_exist-cuky = 'INR'.
*            ENDIF.
*            APPEND ls_bill_head_item_exist TO lt_bill_head_item.
*            CLEAR: ls_bill_head_item_exist.
*          ENDIF.
*        ENDIF.
*        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*        " Bed Transfer on same day latest bed should be considered
*        """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*        IF lt_bed_item_crt IS NOT INITIAL.
*        ENDIF.

        SORT : lt_patbh_bed BY currentdate ASCENDING,
        lt_pobh_bed BY currentdate ASCENDING.
        MODIFY zbill_head_item FROM TABLE @lt_bill_head_item.
        MODIFY zipd_pobill_head FROM TABLE @lt_bill_head_item.
        MODIFY zipd_table_dump FROM TABLE @lt_ipd_table_dump.
        " Calculating Gross Amount
*        DATA lv_billheadtotal TYPE zamount.
*        LOOP AT lt_bill_head_item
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

        " Calculating Gross Amount Posting Bill """"""""""""""""""""""""""""""""""
        SELECT SINGLE ipd_bill FROM zipd_postingbill
          WHERE patient_id = @ls_bed_single-patient_id
          AND adm_id = @ls_bed_single-adm_id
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
        DATA(lv_item_bed) = CONV zitm_no( '' ).
        lv_item_bed = 1.
        LOOP AT lt_pobh_bed ASSIGNING FIELD-SYMBOL(<fs_pobh_bed>).
          <fs_pobh_bed>-ipdbill = lv_pobill_no.
          <fs_pobh_bed>-itmno = lv_item_bed.
          lv_item_bed += 1.
        ENDLOOP.
        SELECT * FROM zpobh_bed
        WHERE ipdbill = @lv_pobill_no
        INTO TABLE @DATA(lt_pobh_bed_del).
        DELETE zpobh_bed FROM TABLE @lt_pobh_bed_del.
        MODIFY zpobh_bed FROM TABLE @lt_pobh_bed.

        " Calculating Gross Amount Patient Bill """"""""""""""""""""""""""""""""""
        SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
          WHERE patient_id = @ls_bed_single-patient_id
          AND adm_id = @ls_bed_single-adm_id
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
*        DATA(lv_itempat_bed) = CONV zitm_no( '' ).
        lv_item_bed = 1.
        LOOP AT lt_patbh_bed ASSIGNING FIELD-SYMBOL(<fs_patbh_bed>).
          <fs_patbh_bed>-ipdbill = lv_patbill_no.
          <fs_patbh_bed>-itmno = lv_item_bed.
          lv_item_bed += 1.
        ENDLOOP.
        SELECT * FROM zpatbh_bed
            WHERE ipdbill = @lv_patbill_no
            INTO TABLE @DATA(lt_patbh_bed_del).
        DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_del.
        DELETE zpatbh_bed FROM TABLE @lt_patbh_bed_del.
        MODIFY zpatbh_bed FROM TABLE @lt_patbh_bed.
      ENDIF.
    ENDIF.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""Bed Status"""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA: lt_bed         TYPE TABLE OF zbed_master_dtld,
          ls_bed         TYPE zbed_master_dtld,
          lt_present_bed TYPE  zbed_master_dtld,
          lt_change_bed  TYPE  zbed_master_dtld.

    SELECT FROM zvh_bed_availability FIELDS value_position, value_low  INTO TABLE @DATA(lt_availability).
    SORT: lt_availability BY value_position.
    DATA(lv_avl) = lt_availability[ 1 ]-value_low.
    DATA(lv_rele) = lt_availability[ 2 ]-value_low.
    DATA(lv_occu) = lt_availability[ 3 ]-value_low.
    DATA(lv_temp) = lt_availability[ 4 ]-value_low.
    DATA(lv_unavl) = lt_availability[ 5 ]-value_low.

    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed_item ALL FIELDS WITH
    CORRESPONDING #( create-zhims_i_ipd_bed_item ) RESULT DATA(lt_child).

    TYPES: BEGIN OF ty_s_keys,
             patientid TYPE  zpatient_id,
             admid     TYPE zadm_id,
             slno      TYPE zslno,
           END OF ty_s_keys.

    DATA lt_keys TYPE STANDARD TABLE OF ty_s_keys.
    lt_keys = CORRESPONDING #( delete-zhims_i_ipd_bed_item ).


    IF create-zhims_i_ipd_bed_item IS NOT INITIAL AND lt_child IS NOT INITIAL.
      LOOP AT lt_child INTO DATA(ls_child).

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @ls_child-patientid
        INTO @DATA(lv_location).

        IF  ls_child-presentbedid  IS NOT INITIAL AND ls_child-changablebedid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master_dtld
          WHERE bedid = @ls_child-presentbedid
          AND location = @lv_location
          INTO   @lt_present_bed.

          SELECT SINGLE * FROM zbed_master_dtld
          WHERE bedid = @ls_child-changablebedid
          AND location = @lv_location
          INTO  @lt_change_bed.

          ls_bed-bedid           = lt_present_bed-bedid.
          ls_bed-bed_type        = lt_present_bed-bed_type.
          ls_bed-location        = lv_location.
          ls_bed-availability    = lv_avl.
          ls_bed-floor           = lt_present_bed-floor.
          ls_bed-ward_no         = lt_present_bed-ward_no.
          ls_bed-ward_desc       = lt_present_bed-ward_desc.
          ls_bed-zcreatedby      = lt_present_bed-zcreatedby.
          ls_bed-zcreatedat      = lt_present_bed-zcreatedat.
          ls_bed-zlcllastchanged = ls_child-zlcllastchanged.
          ls_bed-zlastchanged    = ls_child-zlastchanged.
          APPEND ls_bed TO lt_bed.
          CLEAR ls_bed .

          ls_bed-bedid           = lt_change_bed-bedid.
          ls_bed-bed_type        = lt_change_bed-bed_type.
          ls_bed-location        = lv_location.
          ls_bed-availability    = lv_occu.
          ls_bed-floor           = lt_change_bed-floor.
          ls_bed-ward_no         = lt_change_bed-ward_no.
          ls_bed-ward_desc       = lt_change_bed-ward_desc.
          ls_bed-zcreatedby      = lt_change_bed-zcreatedby.
          ls_bed-zcreatedat      = lt_change_bed-zcreatedat.
          ls_bed-zlcllastchanged = ls_child-zlcllastchanged.
          ls_bed-zlastchanged    = ls_child-zlastchanged.
          APPEND ls_bed TO lt_bed.
          CLEAR ls_bed .
        ENDIF.
      ENDLOOP.

      MODIFY zbed_master_dtld FROM TABLE @lt_bed.

    ELSEIF delete-zhims_i_ipd_bed_item IS NOT INITIAL AND lt_child IS INITIAL.
      SORT lt_keys BY slno DESCENDING.
      LOOP AT lt_keys INTO DATA(ls_keys).

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @ls_keys-patientid
        INTO @lv_location.

        SELECT SINGLE * FROM zipd_bed_item
        WHERE adm_id = @ls_keys-admid
        AND sl_no = @ls_keys-slno
        INTO @DATA(ls_item_bed).

        IF  ls_item_bed-presentbedid  IS NOT INITIAL AND ls_item_bed-changablebedid IS NOT INITIAL.
          SELECT SINGLE * FROM zbed_master_dtld
          WHERE bedid = @ls_item_bed-presentbedid
          AND location = @lv_location
          INTO   @lt_present_bed.

          SELECT SINGLE * FROM zbed_master_dtld
          WHERE bedid = @ls_item_bed-changablebedid
          AND location = @lv_location
          INTO  @lt_change_bed.

          ls_bed-bedid           = lt_change_bed-bedid.
          ls_bed-bed_type        = lt_change_bed-bed_type.
          ls_bed-location        = lv_location.
          ls_bed-availability    = lv_avl.
          ls_bed-floor           = lt_change_bed-floor.
          ls_bed-ward_no         = lt_change_bed-ward_no.
          ls_bed-ward_desc       = lt_change_bed-ward_desc.
          ls_bed-zcreatedby      = lt_change_bed-zcreatedby.
          ls_bed-zcreatedat      = lt_change_bed-zcreatedat.
          ls_bed-zlcllastchanged = ls_item_bed-zlcllastchanged.
          ls_bed-zlastchanged    = ls_item_bed-zlastchanged.
          APPEND ls_bed TO lt_bed.
          CLEAR ls_bed .

          ls_bed-bedid           = lt_present_bed-bedid.
          ls_bed-bed_type        = lt_present_bed-bed_type.
          ls_bed-location        = lv_location.
          ls_bed-availability    = lv_occu.
          ls_bed-floor           = lt_present_bed-floor.
          ls_bed-ward_no         = lt_present_bed-ward_no.
          ls_bed-ward_desc       = lt_present_bed-ward_desc.
          ls_bed-zcreatedby      = lt_present_bed-zcreatedby.
          ls_bed-zcreatedat      = lt_present_bed-zcreatedat.
          ls_bed-zlcllastchanged = ls_item_bed-zlcllastchanged.
          ls_bed-zlastchanged    = ls_item_bed-zlastchanged.
          APPEND ls_bed TO lt_bed.
          CLEAR ls_bed .

        ENDIF.
      ENDLOOP.

      MODIFY zbed_master_dtld FROM TABLE @lt_bed.

    ENDIF.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


*    """""""""""""""""""""""""""""" Start Log Mechanism by Faruk """"""""""""""""""""""""""""""
    DATA: lt_zipd_bed                TYPE TABLE OF zhims_i_ipd_bed,
          lt_zipd_bed_log            TYPE TABLE OF zipd_bed_log,
          lt_zipd_beditem            TYPE TABLE OF zhims_i_ipd_bed_item,
          lt_zipd_beditem_log        TYPE TABLE OF zipd_beditem_log,
          ls_zipd_bed_log_update     TYPE zipd_bed_log,
          ls_zipd_beditem_log_update TYPE zipd_beditem_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZBED_LOG'.
    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
          lv_year     TYPE n LENGTH 4 VALUE 2025.

    DATA: lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20,
          l_operation          TYPE c LENGTH 10,
          l_operation_item     TYPE c LENGTH 10.
*  //Header
    IF create-zhims_i_ipd_bed IS NOT INITIAL.
*      lt_zipd_bed = CORRESPONDING #( create-zhims_i_ipd_bed ).
      LOOP AT create-zhims_i_ipd_bed INTO DATA(ls_create).
        APPEND CORRESPONDING #( ls_create ) TO lt_zipd_bed.
      ENDLOOP.
      l_operation = 'CREATE'.
    ELSEIF update-zhims_i_ipd_bed IS NOT INITIAL.
*      lt_zipd_bed = CORRESPONDING #( update-zhims_i_ipd_bed ).
      LOOP AT update-zhims_i_ipd_bed INTO DATA(ls_update).
        APPEND CORRESPONDING #( ls_update ) TO lt_zipd_bed.
      ENDLOOP.
      l_operation = 'UPDATE'.
    ELSEIF delete-zhims_i_ipd_bed IS NOT INITIAL.
*      lt_zipd_bed = CORRESPONDING #( delete-zhims_i_ipd_bed ).
      LOOP AT delete-zhims_i_ipd_bed INTO DATA(ls_delete).
        APPEND CORRESPONDING #( ls_delete ) TO lt_zipd_bed.
      ENDLOOP.
      l_operation = 'DELETE'.
      DATA(l_del) = 'X'.
    ENDIF.

    IF lt_zipd_bed IS NOT INITIAL.

      TRY.

          DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).

          lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
                                                                                 iv_interval          = lv_interval
                                                                                 iv_quantity          = lv_quantity
*                                                                                       iv_ignore_buffer     = abap_true
*                                                                           iv_toyear   = lv_year
                                                                       IMPORTING ev_number            = lv_number
                                                                                 ev_returned_quantity = lv_returned_quantity
                                                                                ).
          SHIFT  lv_number LEFT DELETING LEADING '0'.
*          entity-opd_bill = |{ c_code }|  && |{ lv_number }| .
*          APPEND VALUE #( %cid = entity-%cid  %is_draft = entity-%is_draft %key = entity-%key )
*          TO mapped-zhims_i_opd_bill.

        CATCH cx_number_ranges INTO DATA(lr_error).

      ENDTRY.

      TRY.
          DATA(time_zone_local) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime).
*      GET TIME STAMP FIELD ztime.
      CONVERT TIME STAMP systime TIME ZONE time_zone_local INTO TIME DATA(local_time).
      CONVERT TIME STAMP systime TIME ZONE time_zone_local INTO DATE DATA(local_date).

      LOOP AT lt_zipd_bed INTO DATA(ls_zipd_bed_log).
        CLEAR ls_zipd_bed_log_update.
        ls_zipd_bed_log_update = VALUE zipd_bed_log(
                     client              = sy-mandt
                     patient_id          = ls_zipd_bed_log-patientid
                     adm_id        =       ls_zipd_bed_log-admid
                     logid         =       lv_number
                     bed_id            =   ls_zipd_bed_log-bedid
                     bed_type          =   ls_zipd_bed_log-bedtype
                     rate_typ          =   ls_zipd_bed_log-ratetyp
                     availability      =   ls_zipd_bed_log-availability
*                     chgbl_bed_typ     =   ls_zipd_bed_log-
*                     bdate             =   ls_zipd_bed_log-
*                     btime             =   ls_zipd_bed_log-btime
*                     eff_date          =   ls_zipd_bed_log-eff_date
*                     eff_time          =   ls_zipd_bed_log-eff_time
*                     cuky_field    =       ls_zipd_bed_log-cuky_field
                     bednetamount      =   ls_zipd_bed_log-bednetamount
                     zchangedby        =   sy-uname
                     zchangeat         =   local_date && local_time
                     changing_operation =   l_operation
                     zcreatedby        =   ls_zipd_bed_log-zcreatedby
                     zcreatedat        =   ls_zipd_bed_log-zcreatedat
                     zchngdby          =   ls_zipd_bed_log-zchngdby
                     zlcllastchanged   =   ls_zipd_bed_log-zlcllastchanged
                     zlastchanged      =   ls_zipd_bed_log-zlastchanged

                   ).
*                INTO ls_zipd_bed_log_update.

        APPEND ls_zipd_bed_log_update TO lt_zipd_bed_log.
      ENDLOOP.

*  //Item
      IF create-zhims_i_ipd_bed_item IS NOT INITIAL.
*        lt_zipd_beditem = CORRESPONDING #( create-zhims_i_ipd_bed_item ).
        LOOP AT create-zhims_i_ipd_bed_item INTO DATA(ls_create_item).
          APPEND CORRESPONDING #( ls_create_item ) TO lt_zipd_beditem.
        ENDLOOP.
        l_operation_item = 'CREATE'.
      ELSEIF update-zhims_i_ipd_bed_item IS NOT INITIAL.
*        lt_zipd_beditem = CORRESPONDING #( update-zhims_i_ipd_bed_item ).
        LOOP AT update-zhims_i_ipd_bed_item INTO DATA(ls_update_item).
          APPEND CORRESPONDING #( ls_update_item ) TO lt_zipd_beditem.
        ENDLOOP.
        l_operation_item = 'UPDATE'.
      ELSEIF delete-zhims_i_ipd_bed_item IS NOT INITIAL.
*        lt_zipd_beditem = CORRESPONDING #( delete-zhims_i_ipd_bed_item ).
        LOOP AT delete-zhims_i_ipd_bed_item INTO DATA(ls_delete_item).
          APPEND CORRESPONDING #( ls_delete_item ) TO lt_zipd_beditem.
        ENDLOOP.
        l_operation_item = 'DELETE'.
        DATA(l_del_item) = 'X'.
      ENDIF.
      IF lt_zipd_beditem IS NOT INITIAL.

        LOOP AT lt_zipd_beditem INTO DATA(ls_zipd_beditem_log).
          CLEAR ls_zipd_beditem_log_update.
          ls_zipd_beditem_log_update = VALUE zipd_beditem_log(
          client  = sy-mandt
          patient_id             =    ls_zipd_beditem_log-patientid
          adm_id =                     ls_zipd_beditem_log-admid
          sl_no =                      ls_zipd_beditem_log-slno
          logid =                     lv_number
          presentbedid =               ls_zipd_beditem_log-presentbedid
          presentbed =                 ls_zipd_beditem_log-presentbed
          pre_rate_typ =               ls_zipd_beditem_log-preratetyp
          changablebedid =             ls_zipd_beditem_log-changablebedid
          changablebed =               ls_zipd_beditem_log-changablebed
          fromdt =                     ls_zipd_beditem_log-fromdt
          todt =                       ls_zipd_beditem_log-todt
          eff_time =                   ls_zipd_beditem_log-efftime
          noofdays =                   ls_zipd_beditem_log-noofdays
*          cuky_field =                 ls_zipd_beditem_log-cuky_field
          charge =                     ls_zipd_beditem_log-charge
          rate =                       ls_zipd_beditem_log-rate
          chgbl_rate_typ =             ls_zipd_beditem_log-chgblratetyp
          zchangedby =                 sy-uname
          zchangeat =                  local_date && local_time
          changing_operation =         l_operation_item
          zcreatedby =                 ls_zipd_beditem_log-zcreatedby
          zcreatedat =                 ls_zipd_beditem_log-zcreatedat
          zchngdby =                   ls_zipd_beditem_log-zchngdby
          zlcllastchanged =            ls_zipd_beditem_log-zlcllastchanged
          zlastchanged =               ls_zipd_beditem_log-zlastchanged

           ).
*           INTO ls_zipd_beditem_log_update.
        ENDLOOP.
        APPEND ls_zipd_beditem_log_update TO lt_zipd_beditem_log.
      ENDIF.

      IF lt_zipd_bed_log IS NOT INITIAL.
        INSERT zipd_bed_log FROM TABLE @lt_zipd_bed_log.
        IF sy-subrc = 0.
          INSERT zipd_beditem_log FROM TABLE @lt_zipd_beditem_log.
        ENDIF.
      ENDIF.
    ENDIF.

    "*    """""""""""""""""""""""""""""" End Log Mechanism """"""""""""""""""""""""""""""

    "*    """""""""""""""""""""""""""""" Send SMS """"""""""""""""""""""""""""""
    " Execute the actual database insert for queued SMS messages
*    ZCL_SMS_SERVICE=>SAVE_QUEUE( ). " Commented out due to business dependency

  ENDMETHOD.

  METHOD cleanup_finalize.

    " If the transaction is cancelled or validation fails, wipe the queue memory!
*    CLEAR ZCL_SMS_SERVICE=>GT_SMS_QUEUE. " Commented out due to business dependency

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_bed_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS calnetamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_bed_item~calnetamount.

    METHODS calnoofdays FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_bed_item~calnoofdays.

    METHODS setpresentbed FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_bed_item~setpresentbed.
    METHODS update_bed_status FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed_item~update_bed_status.
    METHODS createbillhead FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed_item~createbillhead.
    METHODS calnet FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed_item~calnet.
    METHODS setsystemtime FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_bed_item~setsystemtime.
    METHODS upd_newbedstartdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_bed_item~upd_newbedstartdate.
    METHODS changeable_bedid FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed_item~changeable_bedid.
    METHODS setratetype FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_bed_item~setratetype.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed_item~mandatory_field.
    METHODS send_sms FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed_item~send_sms.

ENDCLASS.

CLASS lhc_zhims_i_ipd_bed_item IMPLEMENTATION.

  METHOD calnetamount.
    MODIFY ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
        ENTITY zhims_i_ipd_bed

        EXECUTE recalnetamount
        FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD calnoofdays.
    DATA: noofdays  TYPE zhims_i_ipd_bed_item-noofdays,
          bedamount TYPE zhims_i_ipd_bed_item-rate.
*****************************For Gst*****************************************
    DATA : gst_bedid TYPE zbed_id,
           gst_admid TYPE zadm_id,
           bedrate   TYPE zamount.
    DATA(obj_gst) = NEW zcl_bed_gst_handler(  ).
******************************************************************************
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
  ENTITY zhims_i_ipd_bed ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(lt_parent)
  ENTITY zhims_i_ipd_bed BY \_child ALL FIELDS WITH
  CORRESPONDING #( keys ) RESULT DATA(lt_child).
    SORT lt_child BY slno.


    LOOP AT lt_child INTO DATA(ls_child).
      IF  ls_child-todt IS NOT INITIAL.
        SELECT SINGLE payer FROM zipd_adm WHERE adm_id = @ls_child-admid INTO @DATA(adm_payer).
        SELECT SINGLE payeruhid FROM zipd_adm WHERE adm_id = @ls_child-admid INTO @DATA(adm_payername).
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @ls_child-patientid INTO @DATA(lv_loc).

*****************************************changed By anannya for rate*********************************************
        SELECT SINGLE payerid FROM zipd_adm WHERE adm_id = @ls_child-admid INTO @DATA(adm_payeruhid).
*****************************************************************************************************************
*        SELECT SINGLE * FROM zi_payer_rate_hd WHERE  payer = @adm_payer
*        AND name = @adm_payername
*        INTO @DATA(payer_hd).
*        SELECT SINGLE rate FROM zbed_master WHERE bedid = @ls_child-presentbedid AND payer = @payer_hd-payer
*        AND uhid = @payer_hd-uhid
*        INTO @DATA(bedrate).
*****************************************************************************************************************
***********************************GST calculation.done By Anannya Halder 17.04.2025 **********************************************
        gst_bedid  = ls_child-presentbedid.
        gst_admid  = ls_child-admid.
        TRY.
            DATA(bed_gst_amount) = obj_gst->gst_handler( bedid = gst_bedid
                                                         admid = gst_admid ).
          CATCH cx_static_check.
        ENDTRY.
        SELECT SINGLE rate FROM zbed_master
           WHERE payer = @adm_payer
           AND uhid = @adm_payeruhid
           AND bedid = @ls_child-presentbedid
           AND ratetype = @ls_child-preratetyp           "Changed By Sudipta For Rate Type
           AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
           AND validto >= @ls_child-fromdt
           AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
           INTO @DATA(bedratestr).

        IF bedratestr IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
                   WHERE payer = @adm_payer
                   AND uhid IS INITIAL
                   AND bedid = @ls_child-presentbedid
                   AND ratetype = @ls_child-preratetyp           "Changed By Sudipta For Rate Type
                   AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
                   AND validto >= @ls_child-fromdt
                   AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
                   INTO @bedratestr.
        ENDIF.
        """""""""Changed by Sudipta for Rate type""""""""""
        IF bedratestr IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
                   WHERE payer = @adm_payer
                   AND uhid = @adm_payeruhid
*                   AND bedid = @ls_child-presentbedid
                   AND ratetype = @ls_child-preratetyp
                   AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
                   AND validto >= @ls_child-fromdt
                   AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
                   INTO @bedratestr.
        ENDIF.

        IF bedratestr IS INITIAL.
          SELECT SINGLE rate FROM zbed_master
                   WHERE payer = @adm_payer
                   AND uhid IS INITIAL
*                   AND bedid = @ls_child-presentbedid
                   AND ratetype = @ls_child-preratetyp
                   AND validfo <= @ls_child-fromdt               "Changed by Sudipta for rate struc date range on 02.09.25
                   AND validto >= @ls_child-fromdt
                   AND location = @lv_loc                         "Add location for Siliguri on 15.10.25
                   INTO @bedratestr.
        ENDIF.

*        IF bed_gst_amount IS NOT INITIAL.
*          bedrate = bedratestr + bed_gst_amount.
*        ELSE.
        bedrate = bedratestr.
*        ENDIF.
****************************************************Change End***************************************************
        IF ls_child-fromdt = ls_child-todt.
          noofdays = 1.
        ELSE.
          noofdays = ls_child-todt - ls_child-fromdt.
        ENDIF.

        bedamount = noofdays * bedrate.

        MODIFY ENTITY IN LOCAL MODE
         zhims_i_ipd_bed_item
        UPDATE
        FIELDS ( noofdays rate charge cukyfield ) WITH
          VALUE #( (

                        %key = ls_child-%key
                        %is_draft  = ls_child-%is_draft
                         noofdays  = noofdays
                         charge    = bedrate
                         rate      = bedamount
                         cukyfield = 'INR'
                        %control = VALUE #(
                        charge         = if_abap_behv=>mk-on
                        noofdays       = if_abap_behv=>mk-on
                        rate           = if_abap_behv=>mk-on
                        cukyfield      = if_abap_behv=>mk-on
                       ) ) ).
        CLEAR : bedrate,
        bedratestr. "Changed By Anannya 11.04.2025

      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD setpresentbed.
    DATA: total_row TYPE i.
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_parent)
    ENTITY zhims_i_ipd_bed BY \_child ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(lt_child).
    SORT lt_child BY slno.
    total_row = lines( lt_child ).

    DATA(sysdate) = cl_abap_context_info=>get_system_date( ).

*************************************************************************
*  IF lt_child[ total_row - 1 ]-todt IS INITIAL AND  total_row GT 1.
*    MODIFY ENTITY IN LOCAL MODE
*        zhims_i_ipd_bed_item
*       UPDATE
*       FIELDS ( todt ) WITH
*         VALUE #( (
*
*                       %key         = lt_child[ total_row - 1 ]-%key
*                       %is_draft    = lt_child[ total_row - 1 ]-%is_draft
*                       todt         = sysdate
*                    %control = VALUE #(
*                       fromdt       = if_abap_behv=>mk-on
*                       presentbed   =  if_abap_behv=>mk-on
*                       presentbedid =  if_abap_behv=>mk-on
*
*                      ) ) ).
*  ENDIF.
*********************************************************************************
    LOOP AT lt_parent INTO DATA(ls_parent).
      LOOP AT lt_child INTO DATA(ls_child).
        IF total_row = 2 AND ls_child-slno NE 3301. " Commented By Rajib on 06-02-2025

          ls_child-presentbedid = ls_parent-bedid.
          ls_child-presentbed = ls_parent-bedtype.
          ls_child-preratetyp = ls_parent-ratetyp.
          ls_child-fromdt = ls_parent-effdate.  " Commented By Rajib on 07--02-2025
          IF ls_child-todt IS INITIAL.
            ls_child-todt = sysdate.
          ENDIF.
          MODIFY lt_child FROM ls_child.
          CLEAR: ls_child.
        ELSEIF total_row GT 2 AND ls_child-changablebedid IS INITIAL. " AND ls_child-SlNo NE 1 . // commented by Rajib 06-02-2025
*          IF total_row = 2.
*          ENDIF.
          """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          " Bed transfer on same day latest bed should be considered
          " if child[row - 1]-todt = child[row ]-todt
          """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          ls_child-presentbedid = lt_child[  total_row - 1  ]-changablebedid.
          ls_child-presentbed = lt_child[ total_row - 1 ]-changablebed.
          ls_child-preratetyp = lt_child[ total_row - 1 ]-chgblratetyp.

          ls_child-fromdt = lt_child[ total_row - 1 ]-todt.
          IF ls_child-todt IS INITIAL.
            ls_child-todt = sysdate.
          ENDIF.
          IF ls_child-todt = lt_child[ total_row - 1 ]-todt.
            ls_child-fromdt = lt_child[ total_row - 1 ]-fromdt.
            ls_child-noofdays = lt_child[ total_row - 1 ]-noofdays.
          ENDIF.
*          APPEND ls_child TO lt_child.
          MODIFY lt_child FROM ls_child.
          CLEAR: ls_child.
        ENDIF.



        "**************Commented by Rajib 13-03-2025
*                  IF ls_child-presentbedid IS NOT INITIAL.
*          MODIFY ENTITY IN LOCAL MODE
*          zhims_i_ipd_bed_item
*         UPDATE
*         FIELDS ( presentbed presentbedid fromdt todt ) WITH
*           VALUE #( (
*
*                         %key         = ls_child-%key
*                         %is_draft    = ls_child-%is_draft
*                         fromdt       = ls_child-fromdt
*                         todt         = ls_child-todt
*                         presentbed   = ls_child-presentbed
*                         presentbedid = ls_child-presentbedid
*                      %control = VALUE #(
*                         todt         = if_abap_behv=>mk-on
*                         fromdt       = if_abap_behv=>mk-on
*                         presentbed   =  if_abap_behv=>mk-on
*                         presentbedid =  if_abap_behv=>mk-on
*
*                        ) ) ).
*        ENDIF.


      ENDLOOP.
*      delete lt_child
      total_row = lines( lt_child ).
      DATA(initial_row) = CONV i( '1' ).
      LOOP AT lt_child ASSIGNING FIELD-SYMBOL(<ls_child>).
        IF initial_row < total_row AND lt_child[ initial_row ]-todt = lt_child[ initial_row + 1 ]-todt
        AND <ls_child>-slno <> 3301.
          <ls_child>-noofdays = 0.
*          <ls_child>-Rate = 0.
        ENDIF.
        initial_row += 1.
      ENDLOOP.
      CLEAR: ls_child.
      LOOP AT lt_child INTO ls_child WHERE presentbedid IS NOT INITIAL.
        MODIFY ENTITY IN LOCAL MODE
          zhims_i_ipd_bed_item
          UPDATE
          FIELDS ( presentbed presentbedid preratetyp fromdt todt noofdays ) WITH
           VALUE #(  (

                 %key         = ls_child-%key
                 %is_draft    = ls_child-%is_draft
                 fromdt       = ls_child-fromdt
                 todt         = ls_child-todt
                 presentbed   = ls_child-presentbed
                 presentbedid = ls_child-presentbedid
                 preratetyp   = ls_child-preratetyp
                 noofdays     = ls_child-noofdays
              %control = VALUE #(
                 todt         = if_abap_behv=>mk-on
                 fromdt       = if_abap_behv=>mk-on
                 presentbed   = if_abap_behv=>mk-on
                 presentbedid = if_abap_behv=>mk-on
                 preratetyp = if_abap_behv=>mk-on
                 noofdays     = if_abap_behv=>mk-on

                ) ) ).
      ENDLOOP.
      " Modify child with table lt_child


    ENDLOOP.


  ENDMETHOD.

  METHOD update_bed_status.
*    DATA(obj_bed) = NEW zcl_bed_master_api_handler( ).
*    DATA: LS_BED         TYPE YBED_MASTER_SCOMM=>TYS_ZHIMS_C_ZBED_MASTER_DTLDTY,
*          LT_BED         TYPE TABLE OF YBED_MASTER_SCOMM=>TYS_ZHIMS_C_ZBED_MASTER_DTLDTY,
*    DATA: lt_bed         TYPE TABLE OF zbed_master_dtld,
*          ls_bed         TYPE zbed_master_dtld,
*          lt_present_bed TYPE  zbed_master_dtld,
*          lt_change_bed  TYPE  zbed_master_dtld.
*
*    SELECT FROM zvh_bed_availability FIELDS value_position, value_low  INTO TABLE @DATA(lt_availability).
*    SORT: lt_availability BY value_position.
*    DATA(lv_avl) = lt_availability[ 1 ]-value_low.
*    DATA(lv_rele) = lt_availability[ 2 ]-value_low.
*    DATA(lv_occu) = lt_availability[ 3 ]-value_low.
*    DATA(lv_temp) = lt_availability[ 4 ]-value_low.
*    DATA(lv_unavl) = lt_availability[ 5 ]-value_low.
*
*    READ ENTITY IN LOCAL MODE
*       zhims_i_ipd_bed_item ALL FIELDS WITH
*      CORRESPONDING #( keys ) RESULT DATA(lt_child).
*
*    TYPES: BEGIN OF ty_s_keys,
*             patientid TYPE  zpatient_id,
*             admid     TYPE zadm_id,
*             slno      TYPE zslno,
*           END OF ty_s_keys.
*
*    DATA lt_keys TYPE STANDARD TABLE OF ty_s_keys.
*    lt_keys = CORRESPONDING #( keys ).
*
*
*    IF keys IS NOT INITIAL AND lt_child IS NOT INITIAL.
*      LOOP AT lt_child INTO DATA(ls_child).
*
*        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
*        WHERE customerid = @ls_child-patientid
*        INTO @DATA(lv_location).
*
*        IF  ls_child-presentbedid  IS NOT INITIAL AND ls_child-changablebedid IS NOT INITIAL.
*          SELECT SINGLE * FROM zbed_master_dtld
*          WHERE bedid = @ls_child-presentbedid
*          AND location = @lv_location
*          INTO   @lt_present_bed.
*
*          SELECT SINGLE * FROM zbed_master_dtld
*          WHERE bedid = @ls_child-changablebedid
*          AND location = @lv_location
*          INTO  @lt_change_bed.
*
*          ls_bed-bedid           = lt_present_bed-bedid.
*          ls_bed-bed_type        = lt_present_bed-bed_type.
*          ls_bed-location        = lv_location.
*          ls_bed-availability    = lv_avl.
*          ls_bed-floor           = lt_present_bed-floor.
*          ls_bed-ward_no         = lt_present_bed-ward_no.
*          ls_bed-ward_desc       = lt_present_bed-ward_desc.
*          ls_bed-zcreatedby      = lt_present_bed-zcreatedby.
*          ls_bed-zcreatedat      = lt_present_bed-zcreatedat.
*          ls_bed-zlcllastchanged = ls_child-zlcllastchanged.
*          ls_bed-zlastchanged    = ls_child-zlastchanged.
*          APPEND ls_bed TO lt_bed.
*          CLEAR ls_bed .
*
*          ls_bed-bedid           = lt_change_bed-bedid.
*          ls_bed-bed_type        = lt_change_bed-bed_type.
*          ls_bed-location        = lv_location.
*          ls_bed-availability    = lv_occu.
*          ls_bed-floor           = lt_change_bed-floor.
*          ls_bed-ward_no         = lt_change_bed-ward_no.
*          ls_bed-ward_desc       = lt_change_bed-ward_desc.
*          ls_bed-zcreatedby      = lt_change_bed-zcreatedby.
*          ls_bed-zcreatedat      = lt_change_bed-zcreatedat.
*          ls_bed-zlcllastchanged = ls_child-zlcllastchanged.
*          ls_bed-zlastchanged    = ls_child-zlastchanged.
*          APPEND ls_bed TO lt_bed.
*          CLEAR ls_bed .
*        ENDIF.
*      ENDLOOP.
*
*      MODIFY zbed_master_dtld FROM TABLE @lt_bed.
**      LOOP AT lt_bed INTO ls_bed.
*
**        TRY.
**            DATA(RESULT) = OBJ_BED->BEDMASTERUPDATE( LS_BED = LS_BED ).
**          CATCH CX_STATIC_CHECK.
**            "handle exception
**        ENDTRY.
**      ENDLOOP.
*
*    ELSEIF keys IS NOT INITIAL AND lt_child IS INITIAL.
*      SORT lt_keys BY slno DESCENDING.
*      LOOP AT lt_keys INTO DATA(ls_keys).
*
*        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
*        WHERE customerid = @ls_keys-patientid
*        INTO @lv_location.
*
*        SELECT SINGLE * FROM zipd_bed_item
*        WHERE adm_id = @ls_keys-admid
*        AND sl_no = @ls_keys-slno
*        INTO @DATA(ls_item_bed).
*
*        IF  ls_item_bed-presentbedid  IS NOT INITIAL AND ls_item_bed-changablebedid IS NOT INITIAL.
*          SELECT SINGLE * FROM zbed_master_dtld
*          WHERE bedid = @ls_item_bed-presentbedid
*          AND location = @lv_location
*          INTO   @lt_present_bed.
*
*          SELECT SINGLE * FROM zbed_master_dtld
*          WHERE bedid = @ls_item_bed-changablebedid
*          AND location = @lv_location
*          INTO  @lt_change_bed.
*
*          ls_bed-bedid           = lt_change_bed-bedid.
*          ls_bed-bed_type        = lt_change_bed-bed_type.
*          ls_bed-location        = lv_location.
*          ls_bed-availability    = lv_avl.
*          ls_bed-floor           = lt_change_bed-floor.
*          ls_bed-ward_no         = lt_change_bed-ward_no.
*          ls_bed-ward_desc       = lt_change_bed-ward_desc.
*          ls_bed-zcreatedby      = lt_change_bed-zcreatedby.
*          ls_bed-zcreatedat      = lt_change_bed-zcreatedat.
*          ls_bed-zlcllastchanged = ls_item_bed-zlcllastchanged.
*          ls_bed-zlastchanged    = ls_item_bed-zlastchanged.
*          APPEND ls_bed TO lt_bed.
*          CLEAR ls_bed .
*
*          ls_bed-bedid           = lt_present_bed-bedid.
*          ls_bed-bed_type        = lt_present_bed-bed_type.
*          ls_bed-location        = lv_location.
*          ls_bed-availability    = lv_occu.
*          ls_bed-floor           = lt_present_bed-floor.
*          ls_bed-ward_no         = lt_present_bed-ward_no.
*          ls_bed-ward_desc       = lt_present_bed-ward_desc.
*          ls_bed-zcreatedby      = lt_present_bed-zcreatedby.
*          ls_bed-zcreatedat      = lt_present_bed-zcreatedat.
*          ls_bed-zlcllastchanged = ls_item_bed-zlcllastchanged.
*          ls_bed-zlastchanged    = ls_item_bed-zlastchanged.
*          APPEND ls_bed TO lt_bed.
*          CLEAR ls_bed .
*
*        ENDIF.
*      ENDLOOP.
*      LOOP AT lt_bed INTO ls_bed.
*        MODIFY zbed_master_dtld FROM @ls_bed.
**        TRY.
**            result = obj_bed->bedmasterupdate( ls_bed = ls_bed ).
**          CATCH cx_static_check.
**            "handle exception
**        ENDTRY.
*      ENDLOOP.
*    ENDIF.
  ENDMETHOD.

  METHOD createbillhead.
    DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_bed)
    ENTITY zhims_i_ipd_bed_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_bed_item).
    LOOP AT lt_bed INTO DATA(ls_bed_item).

      DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
            lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
            ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.

      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @ls_bed_item-admid INTO @DATA(ls_billhdr).
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = 'ZBED'  INTO @DATA(ls_spr_billhead).
      SELECT SINGLE * FROM zbill_head_item
       WHERE bill_head = @ls_spr_billhead-billhead
       AND bill_subhead = @ls_spr_billhead-subbillhead
       AND patient_id = @ls_billhdr-patient_id
      INTO @DATA(ls_bill_head_item).

      ls_bill_head-patient_id = ls_bed_item-patientid.
      ls_bill_head-ipd_bill = ls_billhdr-ipd_bill.
      ls_bill_head-itm_no = ls_bill_head_item-itm_no.
      ls_bill_head-bill_head = ls_bill_head_item-bill_head.
      ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead    .
      ls_bill_head-amount = ls_bed_item-bednetamount.
      ls_bill_head-net_amount = ls_bed_item-bednetamount.
      CLEAR: ls_bill_head-discount_per.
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

  METHOD calnet.

    MODIFY ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
      ENTITY zhims_i_ipd_bed

      EXECUTE recalnetamount
      FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD setsystemtime.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_bed,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_bed,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_bed.
    DATA(lv_date) =     cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.

    ENDTRY.
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Current time
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    GET TIME STAMP  FIELD  DATA(systime).
*    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(valid_date) TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).

*    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
*    ENTITY zhims_i_ipd_bed BY \_child  ALL FIELDS WITH
*    CORRESPONDING #( keys )
*    RESULT DATA(it_item)
*    FAILED DATA(it_item_failed).

    READ ENTITY  IN LOCAL MODE zhims_i_ipd_bed_item
    ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_item)
    FAILED DATA(it_item_failed).

*    LOOP AT it_item INTO DATA(ls_item).
*      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_item-admid
*      INTO  @DATA(ls_admission).
*      DATA(lv_admission_timestamp) = CONV timestamp( |{ ls_admission-eff_date }{ ls_admission-eff_time }| ).
*      DATA(lv_current_timestamp) = CONV timestamp( |{ valid_date }{ valid_time }| ).
*      DATA(lv_newdate) = zcl_eff_date_adjust=>get_effective_date(
*      admission_timestamp = lv_admission_timestamp
*      current_timestamp = lv_current_timestamp
*       ).
    MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_bed_item
    UPDATE FIELDS ( efftime )
    WITH VALUE #( FOR ls_item IN it_item
                     ( %key = ls_item-%key
*                         %cid_ref = ls_item-%key-AdmId && ls_item-%key-PatientId
                       %is_draft = ls_item-%is_draft
*                         SlNo = ls_item-SlNo
*                       presentbedid = ls_item-Presentbedid                    "changed for effective time on 20.01.26
*                         Todt = lv_newdate
                       efftime = valid_time
                       %control = VALUE #(
*                         Todt           = if_abap_behv=>mk-on
                       efftime        = if_abap_behv=>mk-on
                     ) ) )
          MAPPED mapped_resp
          FAILED failed_resp
          REPORTED  reported_resp.

*    ENDLOOP.

  ENDMETHOD.

  METHOD upd_newbedstartdate.

    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed BY \_child  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_item)
    FAILED DATA(it_item_failed).

*    LOOP AT it_item INTO DATA(ls_item).
*      SELECT SINGLE * FROM zipd_adm WHERE adm_id = @ls_item-AdmId
*      INTO  @DATA(ls_admission).
*      DATA(lv_admission_timestamp) = CONV timestamp( |{ ls_admission-eff_date }{ ls_admission-eff_time }| ).
*      DATA(lv_current_timestamp) = CONV timestamp( |{ ls_item-Todt }{ ls_item-Efftime }| ).
*      DATA(lv_newdate) = zcl_eff_date_adjust=>get_effective_date(
*      admission_timestamp = lv_admission_timestamp
*      current_timestamp = lv_current_timestamp
*       ).
*      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_bed_item
*       UPDATE FIELDS ( Todt )
*         WITH VALUE #(
*                       ( %key = ls_item-%key
**                         %cid_ref = ls_item-%key-AdmId && ls_item-%key-PatientId
*                         %is_draft = ls_item-%is_draft
**                         SlNo = ls_item-SlNo
*                         Todt = lv_newdate
**                         EffTime = valid_time
*                         %control = VALUE #(
*                         Todt           = if_abap_behv=>mk-on
**                         EffTime        = if_abap_behv=>mk-on
*                       ) ) )
*          MAPPED DATA(mapped_resp)
*          FAILED DATA(failed_resp)
*          REPORTED DATA(reported_resp).
*
*    ENDLOOP.

  ENDMETHOD.

  METHOD changeable_bedid.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_bed_item.
    DATA failed_patient LIKE LINE OF failed-zhims_i_ipd_bed_item.
*    DATA lv_amount TYPE zhims_i_zipd_fbill_hdr-net_amount.
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed_item
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT entities INTO DATA(entity).
      IF entity-changablebedid IS INITIAL AND entity-slno <> '3301'.

        failed_patient-%key = entity-%key.
        reported_patient-%element-changablebedid = if_abap_behv=>mk-on.

        reported_patient-%msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text     = |Changeable Bedid should not be empty| ).
        APPEND reported_patient  TO reported-zhims_i_ipd_bed_item.
        CLEAR: reported_patient.
        APPEND failed_patient TO failed-zhims_i_ipd_bed_item.
        CLEAR: failed_patient.

      ENDIF.

    ENDLOOP.

*    SOC API
    TRY.
        "============================================================
        " STEP 1: Generate Token
        "============================================================
        DATA(lv_sys) = sy-sysid.
        DATA: l_token TYPE string,
              l_url   TYPE string.

        IF lv_sys = 'K2J'.
          l_token = 'https://sap-integration.desunhospital.com/api/sap-integration/generate-token'.
          l_url = 'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=PATIENT_BED_TRANSFER'.
        ELSE.
          l_token = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/generate-token'.
          l_url = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/patient-event?eventType=PATIENT_BED_TRANSFER'.
        ENDIF.

*        DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url(
*            'https://sap-integration.desunhospital.com/api/sap-integration/generate-token' ).
        DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url( l_token ).

        DATA(lo_token_client) = cl_web_http_client_manager=>create_by_http_destination(
            lo_token_destination ).

        DATA(lo_token_request) = lo_token_client->get_http_request( ).

        lo_token_request->set_header_fields( VALUE #(
            ( name = 'X-Webhook-Version'    value = 'v1' )
            ( name = 'Accept'               value = 'application/json' )
            ( name = 'X-Event-Source'       value = 'DESUN-HIS' )
            ( name = 'X-Request-Client-Id'  value = 'DESUN-WHK-20250618-000892-RCID' )
            ( name = 'X-Request-Secret-Id'  value = 'DESUN-WHK-20250618-000892-RSID' )
        ) ).

        DATA(lo_token_response) = lo_token_client->execute( if_web_http_client=>post ).

        DATA(lv_token_status) = lo_token_response->get_status( ).
        DATA(lv_token_body)   = lo_token_response->get_text( ).

*    out->write( |Token API Status: { lv_token_status-code }| ).
*    out->write( |Token Response: { lv_token_body }| ).

        lo_token_client->close( ).

        "============================================================
        " STEP 2: Extract Token - using FIND PCRE (modern, non-deprecated)
        "============================================================
        DATA lv_token     TYPE string.
        DATA lv_offset    TYPE i.
        DATA lv_length    TYPE i.

        FIND PCRE '"Token":"([^"]+)"'
          IN lv_token_body
          MATCH OFFSET lv_offset
          MATCH LENGTH lv_length
          SUBMATCHES lv_token.

        IF sy-subrc <> 0 OR lv_token IS INITIAL.
          DATA(ls_table) = VALUE zapi_data_log(
              timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
              createdby = sy-uname
              url       = 'TOKEN'
              value     = ''
              status    = lv_token_status-code
              message   = 'ERROR: Could not extract token from response!'
          ).

*        out->write( 'ERROR: Could not extract token from response!' ).
        ELSE.
*        out->write( |Extracted Token: { lv_token }| ).
          "============================================================
          " STEP 3: Task a new Request using Token
          "============================================================
*          DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*              'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=PATIENT_BED_TRANSFER' ).
          DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url( l_url ).

          DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
              lo_task_destination ).

          DATA(lo_task_request) = lo_task_client->get_http_request( ).

          lo_task_request->set_header_fields( VALUE #(
              ( name = 'Content-Type'   value = 'application/json' )
              ( name = 'Authorization'  value = |Bearer { lv_token }| )
          ) ).

          DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
          READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
          ENTITY zhims_i_ipd_bed ALL FIELDS WITH
          CORRESPONDING #( keys )
          RESULT DATA(lt_bed)
          ENTITY zhims_i_ipd_bed_item ALL FIELDS WITH
          CORRESPONDING #( keys )
          RESULT DATA(lt_bed_item).

          SORT lt_bed_item DESCENDING BY slno.
          READ TABLE lt_bed_item INTO DATA(ls_bed_item) INDEX 1.

          SELECT SINGLE * FROM zbed_master_dtld
            WHERE bedid = @ls_bed_item-presentbedid
            INTO   @DATA(ls_present_bed).

          SELECT SINGLE * FROM zbed_master_dtld
            WHERE bedid = @ls_bed_item-changablebedid
            INTO   @DATA(ls_present_bed_to).
          DATA(lv_date) = |{ ls_bed_item-fromdt+6(2) }{ ls_bed_item-fromdt+4(2) }{ ls_bed_item-fromdt+0(4) }|.
          DATA(lv_time) = ls_bed_item-efftime.
          DATA(l_date_time) = |{ lv_date }{ lv_time }|.
          DATA(lv_payload) = `[` &&
            `{` &&
              `"ITEM":"PATIENT_BED_TRANSFER",` &&
              `"UHID":"` && ls_bed_item-patientid && `",` &&
              `"EPISODE_ID":"` && ls_bed_item-admid && `",` &&
              `"FROM_BED_NO":"` && ls_bed_item-presentbedid && `",` &&
              `"FROM_WARD":"` && ls_present_bed-ward_no && `",` &&
              `"TO_BED_NO":"` && ls_bed_item-changablebedid && `",` &&
              `"TO_WARD":"` && ls_present_bed_to-ward_no && `",` &&
              `"TRANSFER_DATE_TIME":"` && l_date_time && `"` &&
            `}` &&
          `]`.

          lo_task_request->set_text( lv_payload ).

          DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).

          DATA(lv_task_status) = lo_task_response->get_status( ).
          DATA(lv_task_body)   = lo_task_response->get_text( ).

*        out->write( |Task API Status: { lv_task_status-code }| ).
*        out->write( |Task Response: { lv_task_body }| ).

          lo_task_client->close( ).

          ls_table = VALUE zapi_data_log(
            timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
            createdby = sy-uname
            url       = 'PATIENT_BED_TRANSFER'
            value     = lv_payload
            status    = lv_task_status-code
            message   = 'SUCCESS'
          ).


        ENDIF.

      CATCH cx_root INTO DATA(lx_root).
        ls_table = VALUE zapi_data_log(
          timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
          createdby = sy-uname
          url       = 'NEW_PATIENT_ADMIT'
          value     = lv_payload
          status    = lv_task_status-code
          message   = |ERROR: { lx_root->get_longtext( ) }|
        ).
*    out->write( |ERROR: { lx_root->get_longtext( ) }| ).
    ENDTRY.
*    EOC API
  ENDMETHOD.

  METHOD setratetype.
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed_item ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).
      IF entity-changablebedid IS NOT INITIAL.

        SELECT SINGLE * FROM zipd_adm
        WHERE adm_id = @entity-admid
        INTO @DATA(ls_adm_payer).

        IF ls_adm_payer-payer IS NOT INITIAL.
          SELECT SINGLE upper( ratetype ) FROM zbed_master
          WHERE bedid = @entity-changablebedid
          AND payer = @ls_adm_payer-payer
          AND uhid = @ls_adm_payer-payerid
          INTO @DATA(lv_ratetype).

          IF lv_ratetype IS INITIAL.
            SELECT SINGLE upper( ratetype ) FROM zbed_master
            WHERE bedid = @entity-changablebedid
            AND payer = @ls_adm_payer-payer
            AND uhid IS INITIAL
            INTO @lv_ratetype.
          ENDIF.
        ELSE.
          SELECT SINGLE upper( ratetype ) FROM zbed_master WHERE bedid = @entity-changablebedid
           INTO @lv_ratetype.
        ENDIF.
        MODIFY ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
        ENTITY zhims_i_ipd_bed_item
        UPDATE FIELDS ( chgblratetyp ) WITH
        VALUE #( ( %key = entity-%key
                   %is_draft = entity-%is_draft
                   chgblratetyp = lv_ratetype

                   %control-chgblratetyp = if_abap_behv=>mk-on   ) ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_bed_item.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_bed_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_bed_item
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_bed_item.

          "since %element-(component_permission_request-name) = if_abap_behv=>mk-on could not be added using a VALUE statement
          "add the value via assigning value to the field of a structure

          CLEAR reported_patient.
          reported_patient-%tky = entity-%tky.
          reported_patient-%element-(component_permission_request-name) = if_abap_behv=>mk-on.
          DATA(error_name) = CONV sxco_ad_object_name(  component_permission_request-name ).
          DATA(error_lable) = CONV string( '' ).
          TRY.
              error_lable = xco_cp_abap_repository=>object->dtel->for( |{ component_permission_request-name }| )->content( )->get_medium_field_label(  )-text.
            CATCH cx_root.
              error_lable = error_name.
          ENDTRY.
          reported_patient-%msg = new_message_with_text(
                                                           severity = if_abap_behv_message=>severity-error
                                                           text       = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhims_i_ipd_bed_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD send_sms.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " " Commented out due to business dependency
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*    READ ENTITIES OF ZHIMS_I_IPD_BED IN LOCAL MODE
*         ENTITY ZHIMS_I_IPD_BED_ITEM ALL FIELDS WITH CORRESPONDING #( KEYS )
*         RESULT DATA(LT_BED_ITEMS).
*
*    DATA(LO_SMS_SERVICE) = NEW ZCL_SMS_SERVICE( ).
*
*    LOOP AT LT_BED_ITEMS INTO DATA(LS_BED_ITEM) WHERE CHANGABLEBEDID IS NOT INITIAL.
*
*      IF LS_BED_ITEM-PRESENTBEDID <> LS_BED_ITEM-CHANGABLEBEDID.
*        SELECT SINGLE ZFNAME, ZLNAME, ZMOB
*               FROM ZPATIENT_REG
*               WHERE CUSTOMERID = @LS_BED_ITEM-PATIENTID
*               INTO (@DATA(LV_FNAME), @DATA(LV_LNAME), @DATA(LV_MOB)).
*
*        DATA(LV_PATIENT_NAME) = |{ LV_FNAME } { LV_LNAME }|.
*
*        DATA(LV_MESSAGE) = LO_SMS_SERVICE->BUILD_MESSAGE(
*            IV_EVENT           = ZCL_SMS_SERVICE=>GC_EVENT_BEDTRANSFER
*            IV_PAT_NAME        = LV_PATIENT_NAME
*            IV_PAT_BEDID       = LS_BED_ITEM-PRESENTBEDID
*            IV_CHANGABLE_BEDID = LS_BED_ITEM-CHANGABLEBEDID
*            IV_UNDER_DOC       = '' ).
*
*        DATA(LS_SMS) = VALUE ZCL_SMS_SERVICE=>TY_SMS(
*            PATIENT_ID = LS_BED_ITEM-PATIENTID
*            ADM_ID     = LS_BED_ITEM-ADMID
*            ZMOB       = LV_MOB
*            MESSAGE    = LV_MESSAGE
*        ).
*
*        LO_SMS_SERVICE->ENQUEUE_SMS(
*            IS_SMS   = LS_SMS
*            IV_EVENT = ZCL_SMS_SERVICE=>GC_EVENT_BEDTRANSFER
*
*        ).
*      ENDIF.
*
*    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_bed DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_bed RESULT result.
*    METHODS setdatetime FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zhims_i_ipd_bed~setdatetime.
    METHODS recalnetamount FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_bed~recalnetamount.
    METHODS api_lab FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_bed~api_lab.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_bed RESULT result.
    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_bed\_child.

ENDCLASS.

CLASS lhc_zhims_i_ipd_bed IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

*  METHOD setdatetime.

*    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
*    TRY.
*        DATA(TIME_ZONE) = CL_ABAP_CONTEXT_INFO=>GET_USER_TIME_ZONE( ).
*      CATCH CX_ABAP_CONTEXT_INFO_ERROR.
*        "handle exception
*    ENDTRY.
*    GET TIME STAMP FIELD DATA(SYSTIME).
*    CONVERT TIME STAMP SYSTIME TIME ZONE TIME_ZONE INTO TIME DATA(SYSTIME_LOCAL).
*
*
*    READ ENTITIES OF ZHIMS_I_IPD_BED IN LOCAL MODE
*    ENTITY ZHIMS_I_IPD_BED  ALL FIELDS WITH
*     CORRESPONDING #( KEYS )
*    RESULT DATA(IPD_BED)
*     FAILED DATA(BED_FAILED).
*
*    MODIFY ENTITIES OF ZHIMS_I_IPD_BED IN LOCAL MODE
*   ENTITY ZHIMS_I_IPD_BED
*   UPDATE
*   FIELDS ( BDATE BTIME EFFDATE EFFTIME ) WITH
*     VALUE #( FOR BED IN IPD_BED (
*
*                   %KEY = BED-%KEY
*                   PATIENTID = BED-PATIENTID
*                   ADMID = BED-ADMID
*                   BDATE = SYS_DATE
*                   BTIME = SYSTIME_LOCAL
*                   EFFDATE = SYS_DATE
*                   EFFTIME = SYSTIME_LOCAL
*                %CONTROL = VALUE #(
*
*                   BDATE            = IF_ABAP_BEHV=>MK-ON
*                   BTIME            = IF_ABAP_BEHV=>MK-ON
*                   EFFDATE        = IF_ABAP_BEHV=>MK-ON
*                   EFFTIME      = IF_ABAP_BEHV=>MK-ON
*                  ) ) )
*
*     MAPPED DATA(MAPPED_RESP)
*     FAILED DATA(FAILED_RESP)
*     REPORTED  DATA(REPORTED_RESP).

*  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT slno , patientid, admid FROM zipd_bed_itemdt
      FOR ALL ENTRIES IN @entities
      WHERE patientid = @entities-patientid
      AND admid = @entities-admid
       INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE patientid = @ls_final_key-patientid
    AND admid = @ls_final_key-admid
    AND slno NE 999
       INTO @DATA(lv_itemno).



      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-slno = lv_itemno.
        ls_item-admid = ls_final_key-admid.
        ls_item-patientid = ls_final_key-patientid.

        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key ) TO mapped-zhims_i_ipd_bed_item.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD recalnetamount.
    TYPES: BEGIN OF ty_total,
             slno     TYPE zhims_i_ipd_bed_item-slno,
             date     TYPE zhims_i_ipd_bed-effdate,
             netprice TYPE zhims_i_ipd_bed-bednetamount,
             cuky     TYPE zhims_i_ipd_bed-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total,
          lt_final TYPE TABLE OF ty_total.
    DATA: lv_net  TYPE   zhims_i_ipd_bed-bednetamount,
          lv_netf TYPE   zhims_i_ipd_bed-bednetamount,
          lv_neth TYPE   zhims_i_ipd_bed-bednetamount.
    DATA: lv_rate_item TYPE   zhims_i_ipd_bed-bednetamount.
    DATA: it_item2 TYPE TABLE OF zhims_i_ipd_bed_item.

    READ ENTITY IN LOCAL MODE zhims_i_ipd_bed ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_header).

    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed BY \_child  ALL FIELDS WITH
    CORRESPONDING #( it_header ) RESULT DATA(it_item).
    MOVE-CORRESPONDING it_item TO it_item2.
    DATA(total_rows) = lines( it_item ).
    SORT it_item2 BY slno.

    LOOP AT it_header ASSIGNING FIELD-SYMBOL(<wa_header>).


      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>) USING KEY entity
       WHERE admid = <wa_header>-admid
       AND patientid = <wa_header>-patientid
       AND todt IS NOT INITIAL.

        APPEND VALUE #( slno = <wa_item>-slno date = <wa_item>-todt
                        netprice = <wa_item>-rate
                        cuky = 'INR'  )
            TO lt_total .

      ENDLOOP.
      MOVE-CORRESPONDING lt_total TO lt_final.
      DELETE lt_final WHERE slno = '3301'.
      LOOP AT lt_total INTO DATA(ls_total).
        SELECT FROM @lt_final AS item FIELDS MAX( slno )   WHERE date = @ls_total-date
             INTO @DATA(max_slno).

        IF ls_total-slno = max_slno AND ls_total-date = ls_total-date.
          lv_net += ls_total-netprice.
        ENDIF.


        <wa_header>-cukyfield = 'INR'.
      ENDLOOP.

      <wa_header>-bednetamount = lv_net.

    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
      ENTITY zhims_i_ipd_bed
      UPDATE FIELDS ( bednetamount  cukyfield )
      WITH CORRESPONDING #( it_header ).

  ENDMETHOD.

  METHOD api_lab.

    TYPES: BEGIN OF ty_path_lab,
             pcode            TYPE c LENGTH 10,
             title            TYPE c LENGTH 10,
             fname            TYPE c LENGTH 50,
             mname            TYPE c LENGTH 50,
             lname            TYPE c LENGTH 50,
             gender           TYPE c LENGTH 1,
             dateofbirth      TYPE c LENGTH 8,
             age              TYPE c LENGTH 4,
             age_unit         TYPE c LENGTH 10,
             mobile_no        TYPE c LENGTH 10,
             emailid          TYPE c LENGTH 100,
             address          TYPE c LENGTH 255,
             admissiondate    TYPE c LENGTH 8,
             dischargedate    TYPE c LENGTH 8,
             ipdopdno         TYPE zadm_id,
             bedno            TYPE zalloc_bed,
             underdoctor      TYPE c LENGTH 100,
             casehistory      TYPE c LENGTH 200,
             keyperson1name   TYPE c LENGTH 60,
             keyperson1mobile TYPE c LENGTH 10,
             keyperson2name   TYPE c LENGTH 60,
             keyperson2mobile TYPE c LENGTH 10,
             guardianname     TYPE c LENGTH 60,
             guardianmobile   TYPE c LENGTH 10,
             patienttype      TYPE c LENGTH 50,
             corporatename    TYPE c LENGTH 100,
             plant            TYPE c LENGTH 10,
           END OF ty_path_lab.

    TYPES: BEGIN OF ty_final,
             limsauthkey TYPE c LENGTH 13,
             data        TYPE ty_path_lab,
           END OF ty_final.

    DATA: wa_final TYPE ty_final.
    DATA: wa_path_lab TYPE ty_path_lab.

    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_ipd_bed_hdr).
    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
    ENTITY zhims_i_ipd_bed BY \_child
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_ipd_bed_item).

    LOOP AT it_ipd_bed_hdr  ASSIGNING FIELD-SYMBOL(<fs_ipd_bed>).



    ENDLOOP.

    SORT it_ipd_bed_item BY slno DESCENDING.

    READ TABLE it_ipd_bed_item INTO DATA(bed_item) INDEX 1.


    SELECT SINGLE ztitle,zfname, zmname, zlname, zreligion, zdob,zage,zage_unit,
                  zgender,zstr_adr,zlocality, zps, zcity, zpin_code, zmob, zemail
                   FROM zpatient_reg
      WHERE customerid EQ @<fs_ipd_bed>-patientid INTO ( @DATA(lv_title), @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @DATA(lv_religion), @DATA(lv_dob),
      @DATA(lv_age), @DATA(lv_age_unit), @DATA(lv_gender), @DATA(lv_str_add), @DATA(lv_local), @DATA(lv_ps), @DATA(lv_city), @DATA(lv_pin_code),
      @DATA(lv_mobile), @DATA(lv_email) ).


    CONCATENATE lv_str_add lv_local lv_ps lv_city lv_pin_code INTO wa_path_lab-address SEPARATED BY space.

    IF lv_gender = 'MALE'.
      wa_path_lab-gender = 'M'.
    ELSEIF lv_gender = 'FEMALE'.
      wa_path_lab-gender = 'F'.
    ENDIF.

    SHIFT lv_age LEFT DELETING LEADING '0'.

    wa_path_lab-pcode             = <fs_ipd_bed>-patientid.
    wa_path_lab-title             = lv_title.
    wa_path_lab-fname             = lv_fname.
    wa_path_lab-mname             = lv_mname.
    wa_path_lab-lname             = lv_lname.
    wa_path_lab-dateofbirth       = lv_dob.
    wa_path_lab-age               = lv_age.
    wa_path_lab-age_unit          = lv_age_unit.
    wa_path_lab-mobile_no         = lv_mobile.
    wa_path_lab-emailid           = lv_email.
    wa_path_lab-bedno             = bed_item-changablebedid.
    wa_path_lab-ipdopdno          = <fs_ipd_bed>-admid.

    wa_final-limsauthkey = 'HMSAh!Q1s74e'.
    MOVE-CORRESPONDING wa_path_lab TO wa_final-data.

    DATA lr_data_rcpt TYPE REF TO data.
    DATA: iv_xstring  TYPE xstring .
    DATA(ld_json) = /ui2/cl_json=>serialize( data = wa_final ).
    ld_json = /ui2/cl_json=>serialize( data          = wa_final
*                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                   format_output = abap_true ).

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    http_header_fields = VALUE #(
                                  ( name = if_web_http_header=>content_type value =  |application/json|  ) ).

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/PatientRegistration' ).

        "create HTTP client by destination
        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .


        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).


*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).

        lo_web_http_client->get_http_request( )->set_text( i_text = ld_json ).

        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
*    DATA(http_status_code)  = lo_web_http_client->get_http_request( )->get_status( ).
        DATA(response)  =  lo_web_http_client->get_http_request( )->get_text( ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
*       out->write( error ).
        "error handling
    ENDTRY.




  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_ipd_bed IN LOCAL MODE
          ENTITY zhims_i_ipd_bed ALL FIELDS
*        FIELDS ( ext_ref_doc int_ref_doc ) " changed by Sudipta on 16.04.25
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_ipd_bed).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
*    SELECT SINGLE * FROM zauth_admin_tab
*    WHERE appname = 'IPDADM'
*    AND userid = @lv_user_bp
*    INTO @DATA(ls_auth).
    LOOP AT lt_ipd_bed INTO DATA(ls_ipd_bed).

      SELECT SINGLE * FROM zipd_discharge
       WHERE zpatientid = @ls_ipd_bed-patientid
       AND zadmissionid = @ls_ipd_bed-admid
       INTO @DATA(ls_discharge).

      APPEND VALUE #(
     %tky = ls_ipd_bed-%tky

       %action-edit  = COND #( WHEN    ls_discharge-zdischargeid IS INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN    ls_discharge-zdischargeid IS INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN    ls_discharge-zdischargeid IS INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )

                                  ) TO result.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
