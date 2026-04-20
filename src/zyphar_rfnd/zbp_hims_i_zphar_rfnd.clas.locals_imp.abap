CLASS lhc_zhims_i_phar_refund_partia DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_phar_refund_partial RESULT result.

ENDCLASS.

CLASS lhc_zhims_i_phar_refund_partia IMPLEMENTATION.

  METHOD get_instance_features.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    SELECT SINGLE item_no FROM zphar_rcpt_itm
    WHERE  bill_no = @<ls_keys>-zrfndbillno
    INTO  @DATA(lv_rcpt).
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
   ENTITY zhims_i_zphar_rfnd
   ALL FIELDS WITH CORRESPONDING #( keys )
   RESULT DATA(lt_phar_hdr).
    DATA(ls_phar_hdr)  = lt_phar_hdr[ 1 ].

    SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_phar_hdr-zpatientid INTO @DATA(ls_discharge).
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
       ENTITY zhims_i_phar_refund_partial
       ALL FIELDS
       WITH CORRESPONDING #( keys )
       RESULT DATA(lt_phar).
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARRFND'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).

    LOOP AT lt_phar INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zpharmacy_bill WHERE zphar_bill_no = @ls_custstatus-zrfndbillno
                                             AND zpatient_id = @ls_phar_hdr-uhid INTO @DATA(ls_pharbill).
      IF ls_pharbill-zcust_status = lv_ipdstat.
        lv_rcpt += 1.
      ENDIF.
      APPEND VALUE #(
        %tky = ls_custstatus-%tky

          %update = COND #( WHEN (     ls_auth-updateflag = abap_true
                                        AND ls_discharge IS INITIAL
                                         )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )
       %delete = COND #( WHEN (     ls_auth-deleteflag = abap_true
                                        AND ls_discharge IS INITIAL
                                         )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )


                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zhims_i_zphar_rfnd DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_zphar_rfnd IMPLEMENTATION.

  METHOD save_modified.
    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: lt_bill_head_item TYPE TABLE OF zbill_head_item.
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).
    DATA : lt_phar_hdr_crt TYPE STANDARD TABLE OF zphar_rfnd,
           ls_phar_hdr_crt TYPE  zphar_rfnd,
           lt_phar_hdr_upd TYPE STANDARD TABLE OF zphar_rfnd.
    DATA : lt_phar_item_crt TYPE STANDARD TABLE OF zphar_rfnd_item,
           ls_phar_item_crt TYPE  zphar_rfnd_item.
    DATA : lt_phar_par_new TYPE STANDARD TABLE OF zphrfnd_partial,
           ls_phar_par_new TYPE  zphrfnd_partial.


    DATA: ls_item_crt       LIKE LINE OF create-zhims_i_zphar_rfnd_item,
          ls_item_popharma  TYPE zpobh_pharrfnd,
          ls_item_patpharma TYPE zpatbh_pharrfnd,
          lt_item_popharma  TYPE STANDARD TABLE OF zpobh_pharrfnd,
          lt_item_patpharma TYPE STANDARD TABLE OF zpatbh_pharrfnd.


    IF create-zhims_i_zphar_rfnd IS NOT INITIAL.
*      lt_phar_hdr_crt  = CORRESPONDING #( create-zhims_i_zphar_rfnd ).
      LOOP AT create-zhims_i_zphar_rfnd  INTO DATA(ls_hdr_crt).
        ls_phar_hdr_crt-zrefund        = ls_hdr_crt-zrefund.
        ls_phar_hdr_crt-zrfnd_bill_no  = ls_hdr_crt-zrfndbillno.
        ls_phar_hdr_crt-uhid           = ls_hdr_crt-uhid.
        ls_phar_hdr_crt-zpatient_id    = ls_hdr_crt-zpatientid.
        ls_phar_hdr_crt-zpatient_name  = ls_hdr_crt-zpatientname.
        ls_phar_hdr_crt-zcust_status   = ls_hdr_crt-zcuststatus.
*        ls_phar_hdr_crt-zfname         = ls_hdr_crt-
*        ls_phar_hdr_crt-zmname         = ls_hdr_crt-
*        ls_phar_hdr_crt-zlname         = ls_hdr_crt-
        ls_phar_hdr_crt-zdate          = ls_hdr_crt-zdate.
        ls_phar_hdr_crt-ztime          = ls_hdr_crt-ztime.
        ls_phar_hdr_crt-amount         = ls_hdr_crt-amount.
        ls_phar_hdr_crt-total_ref_amt  = ls_hdr_crt-totalrefamt.
        ls_phar_hdr_crt-final_adj_bill_amt = ls_hdr_crt-finaladjbillamt.
        ls_phar_hdr_crt-zpaymnt_mode       = ls_hdr_crt-zpaymntmode.
        ls_phar_hdr_crt-cheque_dd_no       = ls_hdr_crt-chequeddno.
        ls_phar_hdr_crt-ztran_date         = ls_hdr_crt-ztrandate.
        ls_phar_hdr_crt-zbank              = ls_hdr_crt-zbank.
        ls_phar_hdr_crt-zrevsl_resn        = ls_hdr_crt-zrevslresn.
        ls_phar_hdr_crt-cuky               = ls_hdr_crt-cuky.
        ls_phar_hdr_crt-stdrefundno        = ls_hdr_crt-stdrefundno.
        ls_phar_hdr_crt-zlcllastchanged    = ls_hdr_crt-zlcllastchanged.
        ls_phar_hdr_crt-zlastchanged       = ls_hdr_crt-zlastchanged.

        APPEND ls_phar_hdr_crt TO lt_phar_hdr_crt.
        CLEAR: ls_phar_hdr_crt.

      ENDLOOP.
    ENDIF.
    IF update-zhims_i_zphar_rfnd_item IS NOT INITIAL.
      LOOP AT update-zhims_i_zphar_rfnd_item INTO DATA(ls_itm_upd).
        ls_phar_item_crt-item_no           = ls_itm_upd-itemno.
        ls_phar_item_crt-zrefund           = ls_itm_upd-zrefund.
        ls_phar_item_crt-zrfnd_bill_no     = ls_itm_upd-zrfndbillno.
        ls_phar_item_crt-zpatient_id       = ls_itm_upd-zpatientid.
        ls_phar_item_crt-amount            = ls_itm_upd-amount.
        ls_phar_item_crt-drug              = ls_itm_upd-drug.
        ls_phar_item_crt-drugdes           = ls_itm_upd-drugdes.
        ls_phar_item_crt-batch             = ls_itm_upd-batch.
        ls_phar_item_crt-exp_date          = ls_itm_upd-expdate.
        ls_phar_item_crt-zrate             = ls_itm_upd-zrate.
        ls_phar_item_crt-unit_field        = ls_itm_upd-unitfield.
        ls_phar_item_crt-max_rfnd_qty      = ls_itm_upd-maxrfndqty.
        ls_phar_item_crt-rfnd_qty          = ls_itm_upd-rfndqty.
        ls_phar_item_crt-disc              = ls_itm_upd-disc.
        ls_phar_item_crt-cuky              = ls_itm_upd-cuky.
        ls_phar_item_crt-refundstatus      = ls_itm_upd-refundststus.
        ls_phar_item_crt-zchngdby = ls_itm_upd-zchngdby.
        IF ls_itm_upd-%control-stdrefundno = 01.
          DATA(lv_create) = 1.
        ENDIF.
        APPEND ls_phar_item_crt TO lt_phar_item_crt.
        CLEAR :  ls_phar_item_crt.

      ENDLOOP.
*      lt_phar_item_crt = CORRESPONDING #( create-zhims_i_zphar_rfnd_item ).
    ENDIF.
    IF update-zhims_i_zphar_rfnd IS NOT INITIAL.
      LOOP AT update-zhims_i_zphar_rfnd  INTO DATA(ls_hdr_upd).
        ls_phar_hdr_crt-zrefund        = ls_hdr_upd-zrefund.
        ls_phar_hdr_crt-zrfnd_bill_no  = ls_hdr_upd-zrfndbillno.
        ls_phar_hdr_crt-uhid           = ls_hdr_upd-uhid.
        ls_phar_hdr_crt-zpatient_id    = ls_hdr_upd-zpatientid.
        ls_phar_hdr_crt-zpatient_name  = ls_hdr_upd-zpatientname.
        ls_phar_hdr_crt-zcust_status   = ls_hdr_upd-zcuststatus.
*        ls_phar_hdr_crt-zfname         = ls_hdr_crt-
*        ls_phar_hdr_crt-zmname         = ls_hdr_crt-
*        ls_phar_hdr_crt-zlname         = ls_hdr_crt-
        ls_phar_hdr_crt-zdate          = ls_hdr_upd-zdate.
        ls_phar_hdr_crt-ztime          = ls_hdr_upd-ztime.
        ls_phar_hdr_crt-amount         = ls_hdr_upd-amount.
        ls_phar_hdr_crt-total_ref_amt  = ls_hdr_upd-totalrefamt.
        ls_phar_hdr_crt-final_adj_bill_amt = ls_hdr_upd-finaladjbillamt.
        ls_phar_hdr_crt-zpaymnt_mode       = ls_hdr_upd-zpaymntmode.
        ls_phar_hdr_crt-cheque_dd_no       = ls_hdr_upd-chequeddno.
        ls_phar_hdr_crt-ztran_date         = ls_hdr_upd-ztrandate.
        ls_phar_hdr_crt-zbank              = ls_hdr_upd-zbank.
        ls_phar_hdr_crt-zrevsl_resn        = ls_hdr_upd-zrevslresn.
        ls_phar_hdr_crt-cuky               = ls_hdr_upd-cuky.
        ls_phar_hdr_crt-stdrefundno        = ls_hdr_upd-stdrefundno.
        ls_phar_hdr_crt-zlcllastchanged    = ls_hdr_upd-zlcllastchanged.
        ls_phar_hdr_crt-zlastchanged       = ls_hdr_upd-zlastchanged.

        APPEND ls_phar_hdr_crt TO lt_phar_hdr_crt.
        CLEAR: ls_phar_hdr_crt.
      ENDLOOP.
    ENDIF.
********************COMMENT BY ANANNYA HALDER*************14/04/2025****************
*    IF update-zhims_i_zphar_rfnd_item IS NOT INITIAL.
*      LOOP AT  update-zhims_i_zphar_rfnd_item INTO DATA(ls_upd_itm).
*        lt_phar_item_crt = CORRESPONDING #( update-zhims_i_zphar_rfnd_item ).
*
*      ENDLOOP.
*    ENDIF.
************************************************************************************
********************CHANGED BY ANANNYA HALDER*************24/07/2025****************
*    IF lv_create = 1.
*      TRY.
*          DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
*        CATCH cx_abap_context_info_error.
*          "handle exception
*      ENDTRY.
*      GET TIME STAMP FIELD DATA(systime).
*      CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).
*      LOOP AT lt_phar_hdr_crt INTO DATA(ls_hd).
*        SELECT MAX( itemno ) FROM zphrfnd_partial WHERE zrefund = @ls_hd-zrefund AND zrfndbillno = @ls_hd-zrfnd_bill_no
*        INTO @DATA(lv_itempar).
*        LOOP AT lt_phar_item_crt INTO DATA(ls_item).
*
*          IF ls_item-drug IS NOT INITIAL AND ls_item-refundstatus EQ 'DONE'.
*            lv_itempar += 1.
*            ls_phar_par_new-itemno            = lv_itempar.
*            ls_phar_par_new-zrefund           = ls_item-zrefund        .
*            ls_phar_par_new-zrfndbillno       = ls_item-zrfnd_bill_no  .
*            ls_phar_par_new-zpatientid        = ls_item-zpatient_id    .
*            ls_phar_par_new-amount            = ls_item-amount         .
*            ls_phar_par_new-drug              = ls_item-drug           .
*            ls_phar_par_new-drugdes           = ls_item-drugdes        .
*            ls_phar_par_new-batch             = ls_item-batch          .
*            ls_phar_par_new-expdate           = ls_item-exp_date       .
*            ls_phar_par_new-zrate             = ls_item-zrate          .
*            ls_phar_par_new-unitfield         = ls_item-unit_field     .
*            ls_phar_par_new-rfndqty           = ls_item-rfnd_qty       .
*            ls_phar_par_new-disc              = ls_item-disc           .
*            ls_phar_par_new-cuky              = ls_item-cuky           .
*            ls_phar_par_new-refunddate        =         systime_date.
*            ls_phar_par_new-zcreatedby        = ls_item-zchngdby.
*            APPEND ls_phar_par_new TO lt_phar_par_new.
*            CLEAR : ls_phar_par_new.
*          ENDIF.
*
*        ENDLOOP.
*      ENDLOOP.
*    ENDIF.
*    CLEAR : lv_create.
*    MODIFY  zphrfnd_partial FROM TABLE @lt_phar_par_new.
************************************************************************************
    IF lt_phar_hdr_crt IS NOT INITIAL.


      ls_phar_hdr_crt = lt_phar_hdr_crt[ 1 ].
*      DATA(lv_refund_amt) = CONV zamount( ls_phar_hdr_crt-total_ref_amt ).
      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
      WHERE
      patient_id = @ls_phar_hdr_crt-uhid
      AND adm_id = @ls_phar_hdr_crt-zpatient_id
      INTO @DATA(lv_billno).



      SELECT SINGLE * FROM zipd_adm " Whole admission work area
      WHERE    patient_id = @ls_phar_hdr_crt-uhid
      AND adm_id = @ls_phar_hdr_crt-zpatient_id
      INTO @DATA(ls_admission).
      SELECT SINGLE * FROM zipd_discharge " Whole Discharge work area
      WHERE zadmissionid = @ls_phar_hdr_crt-uhid
      AND zpatientid = @ls_phar_hdr_crt-zpatient_id
      INTO @DATA(ls_discharge).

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

*     Fetching pharmacy refund and dates Without Ipd Adm Package
      DATA lt_dates TYPE zcl_adm_pack_billhead_gen=>tt_date.
      DATA lt_excl_srvc_dates TYPE zcl_adm_pack_billhead_gen=>tt_date. " dates of excluded service
      DATA lt_dates_del TYPE zcl_adm_pack_billhead_gen=>tt_date.
      DATA lt_dates_exclude TYPE zcl_adm_pack_billhead_gen=>tt_date.

      DATA : lt_ipdadm_billhead TYPE STANDARD TABLE OF zipd_adm_pack_dt. " Final bill head for decidng create or update

      DATA : lt_ipdadm_subbillhead TYPE STANDARD TABLE OF zipd_adm_bill_sh. " Final Sub Bill Head for decidng create or update

      DATA : lt_ipdadm_service TYPE STANDARD TABLE OF zipd_adm_pck_srv.

      SELECT * FROM zipd_adm_pack_hd
      WHERE patient_id = @ls_phar_hdr_crt-zpatient_id
      AND   adm_id = @lv_billno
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
      IF lt_dates IS INITIAL.
        IF low_date = high_date AND lv_adm_dt = lv_end_dt AND low_date = lv_adm_dt.
          APPEND low_date TO lt_dates.
        ENDIF.
      ENDIF.
      DATA ls_incl_dates LIKE LINE OF lt_dates.
      DATA : lt_ipd_table_dump TYPE TABLE OF zipd_table_dump,
             ls_ipd_table_dump TYPE zipd_table_dump.
      DATA: lt_pobh_pharrfnd TYPE TABLE OF zpobh_pharrfnd,
            ls_pobh_pharrfnd TYPE zpobh_pharrfnd.
      LOOP AT lt_dates INTO ls_incl_dates.
*        LOOP AT lt_phar_hdr_crt INTO DATA(ls_phar_hdr) WHERE zdate = ls_excl_date.
        LOOP AT lt_phar_hdr_crt INTO DATA(ls_phar_hdr) WHERE zdate = ls_incl_dates.
*     Creating BillHead Excl. IPD Package if Exists
          DATA(lv_refund_amt) = CONV zamount( ls_phar_hdr-total_ref_amt ).
          lo_billhead->create_bill_head(
          EXPORTING
          iv_adm_id = ls_phar_hdr-zpatient_id " ls_spr_item-adm_id
          iv_amount = lv_refund_amt
          iv_billhead  = 'PHARMACY REFUND'
          iv_subbillhead  = 'PHARMACY REFUND'
          IMPORTING
            es_bill_head_item = ls_bill_head_item
           ).
          IF ls_admission-adm_id IS NOT INITIAL.
            ls_ipd_table_dump-admid = ls_admission-adm_id.
            ls_ipd_table_dump-patientid = ls_admission-patient_id.
            ls_ipd_table_dump-extrakey = ls_phar_hdr-zrefund.
            ls_ipd_table_dump-currentdate = ls_phar_hdr-zdate .
            ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
* ls_ipd_table_dump-matnr = ls_doc_item-vdate.
* ls_ipd_table_dump-matdesc = ls_doc_item-vdate.
* ls_ipd_table_dump-matgrp = ls_doc_item-vdate.
            ls_ipd_table_dump-billhead = 'PHARMACY REFUND'.
            ls_ipd_table_dump-subbillhead = 'PHARMACY REFUND'.
            ls_ipd_table_dump-payer = ls_admission-payer_cat.
            ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
            ls_ipd_table_dump-payername = ls_admission-payer.
            ls_ipd_table_dump-rate = lv_refund_amt.
* ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
            APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
            CLEAR : ls_ipd_table_dump.
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            " Service Request for Posting Bill
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            "key
*            ls_pobh_pharrfnd-patientid      = ls_phar_hdr-zpatient_id.
*            ls_pobh_pharrfnd-ipdbill        = ''.
*            ls_pobh_pharrfnd-itmno          = 1.
*            ls_pobh_pharrfnd-currentdate    = ls_phar_hdr-zdate.
**            ls_pobh_pharrfnd-matnr          = ls_phar_hdr-matnr.
*
*            ls_pobh_pharrfnd-admid          = ls_admission-adm_id.
*            ls_pobh_pharrfnd-admissiondate  = ls_admission-eff_date.
**            ls_pobh_pharrfnd-matdesc        = ls_phar_hdr-sarvpackage.
**            ls_pobh_pharrfnd-matgrp         = ls_phar_hdr-matgrp.
*            ls_pobh_pharrfnd-billhead       = ls_bill_head_item-bill_head.
*            ls_pobh_pharrfnd-subbillhead    = ls_bill_head_item-bill_subhead.
*            ls_pobh_pharrfnd-payercat       = ls_admission-payer_cat.
*            ls_pobh_pharrfnd-payeruhid      = ls_admission-payeruhid.
*            ls_pobh_pharrfnd-payername      = ls_admission-payer.
*            ls_pobh_pharrfnd-rate           = lv_refund_amt.
          ENDIF.

          COLLECT ls_bill_head_item INTO lt_bill_head_item.
          CLEAR: ls_bill_head_item.
          LOOP AT lt_phar_item_crt INTO ls_phar_item_crt
         WHERE zrefund = ls_phar_hdr-zrefund.
*         AND zrfnd_bill_no = ls_phar_hdr-zrfnd_bill_no.
            ls_item_popharma-admid            =  ls_phar_hdr-zpatient_id.
            ls_item_popharma-patientid        =  ls_phar_hdr-uhid.
*            ls_item_popharma-ipdbill          =
            ls_item_popharma-itmno            = ls_phar_item_crt-item_no.
            ls_item_popharma-currentdate      =  ls_phar_hdr-zdate.
            ls_item_popharma-matnr            =  ls_phar_item_crt-drug.
*            ls_item_popharma-admid            =
            ls_item_popharma-admissiondate    = ls_admission-eff_date.
            ls_item_popharma-matdesc          = ls_phar_item_crt-drugdes.
            ls_item_popharma-matgrp           = 'ZPHAR'.
            ls_item_popharma-billhead         = 'PHARMACY REFUND'.
            ls_item_popharma-subbillhead      = 'PHARMACY REFUND'.
            ls_item_popharma-payercat         = ls_admission-payer.
            ls_item_popharma-payeruhid        = ls_admission-payerid.
            ls_item_popharma-payername        = ls_admission-payeruhid.
            ls_item_popharma-cukyfield        = 'INR'.
            ls_item_popharma-quan             = 'EA'.
            ls_item_popharma-zqty             =  ls_phar_item_crt-rfnd_qty.
            ls_item_popharma-rate             =  ls_phar_item_crt-zrate.
            ls_item_popharma-amount           =  ls_phar_item_crt-amount.
            APPEND ls_item_popharma TO lt_item_popharma.
            CLEAR: ls_item_popharma.
            ls_item_patpharma-admid            =  ls_phar_hdr-zpatient_id.
            ls_item_patpharma-patientid        =  ls_phar_hdr-uhid.
*            ls_item_patpharma-ipdbill          =
            ls_item_patpharma-itmno            = ls_phar_item_crt-item_no.
            ls_item_patpharma-currentdate      =  ls_phar_hdr-zdate.
            ls_item_patpharma-matnr            =  ls_phar_item_crt-drug.
*            ls_item_patpharma-admid            =
            ls_item_patpharma-admissiondate    = ls_admission-eff_date.
            ls_item_patpharma-matdesc          = ls_phar_item_crt-drugdes.
            ls_item_patpharma-matgrp           = 'ZPHAR'.
            ls_item_patpharma-billhead         = 'PHARMACY REFUND'.
            ls_item_patpharma-subbillhead      = 'PHARMACY REFUND'.
            ls_item_patpharma-payercat         = ls_admission-payer.
            ls_item_patpharma-payeruhid        = ls_admission-payerid.
            ls_item_patpharma-payername        = ls_admission-payeruhid.
            ls_item_patpharma-cukyfield        = 'INR'.
            ls_item_patpharma-quan             = 'EA'.
            ls_item_patpharma-zqty             =  ls_phar_item_crt-rfnd_qty.
            ls_item_patpharma-rate             =  ls_phar_item_crt-zrate.
            ls_item_patpharma-amount           =  ls_phar_item_crt-amount.
            APPEND ls_item_patpharma TO lt_item_patpharma.
            CLEAR: ls_item_patpharma.
          ENDLOOP.
        ENDLOOP.
      ENDLOOP.
      DATA(lv_item) = CONV zitm_no( '' ).
      LOOP AT lt_bill_head_item ASSIGNING FIELD-SYMBOL(<fs_billhead_item>).
        SELECT SINGLE * FROM zbill_head_item
        WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
        AND bill_head = @<fs_billhead_item>-bill_head
        AND bill_subhead = @<fs_billhead_item>-bill_subhead
        INTO @DATA(ls_bill_head_item_exist).
        IF sy-subrc IS INITIAL.
*        this is for update scenario
          <fs_billhead_item>-itm_no = ls_bill_head_item_exist-itm_no.
          <fs_billhead_item>-net_amount = <fs_billhead_item>-amount.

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
          <fs_billhead_item>-net_amount = <fs_billhead_item>-amount.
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
      MODIFY zbill_head_item FROM TABLE @lt_bill_head_item.
      " Calculating Gross Amount
      SELECT SUM( net_amount ) FROM zbill_head_item
      WHERE ipd_bill = @lv_billno
      AND patient_id = @ls_admission-patient_id
      AND bill_head = 'PHARMACY REFUND'
      INTO @DATA(lv_totalrefund_amount).
      DATA : lt_ipd_bill TYPE TABLE OF zipd_fbill_hdr.
      SELECT SINGLE * FROM zipd_fbill_hdr
        WHERE ipd_bill EQ @lv_billno
        INTO @DATA(ls_ipd_bill).
      ls_ipd_bill-befr_gross_amount =  lv_gross_amount.
      ls_ipd_bill-gross_amount =  lv_gross_amount - lv_totalrefund_amount.
      APPEND ls_ipd_bill TO lt_ipd_bill.
      CLEAR: ls_ipd_bill.
      MODIFY zipd_fbill_hdr FROM TABLE @lt_ipd_bill.
      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
              WHERE patient_id = @ls_phar_hdr-uhid
              AND adm_id = @ls_admission-adm_id
              INTO @DATA(lv_patbill_no).
      " Calculating Gross Amount Posting Bill
      SELECT SINGLE ipd_bill FROM zipd_postingbill
        WHERE patient_id = @ls_phar_hdr-uhid
        AND adm_id = @ls_admission-adm_id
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
*      LOOP AT lt_pobh_pharrfnd ASSIGNING FIELD-SYMBOL(<fs_pobh_phar>).
*        <fs_pobh_phar>-ipdbill = lv_pobill_no.
*      ENDLOOP.
*      MODIFY zpobh_pharrfnd FROM TABLE @lt_pobh_pharrfnd.
      SELECT MAX( itmno ) FROM zpobh_pharrfnd WHERE
     ipdbill = @lv_pobill_no INTO @DATA(max_itm) .
      LOOP AT lt_item_popharma ASSIGNING FIELD-SYMBOL(<fs_item_pobhphar>).
        max_itm += 1.
        <fs_item_pobhphar>-ipdbill = lv_pobill_no.
        <fs_item_pobhphar>-itmno = max_itm.
      ENDLOOP.
      CLEAR : max_itm.
      MODIFY zpobh_pharrfnd FROM TABLE @lt_item_popharma.

      SELECT MAX( itmno ) FROM zpatbh_pharrfnd WHERE
      ipdbill = @lv_patbill_no INTO @DATA(max_itm_pat) .
      LOOP AT lt_item_patpharma ASSIGNING FIELD-SYMBOL(<fs_item_patbhphar>).
        max_itm_pat += 1.
        <fs_item_patbhphar>-ipdbill = lv_patbill_no.
        <fs_item_patbhphar>-itmno = max_itm_pat.
      ENDLOOP.
      CLEAR : max_itm_pat.
      MODIFY zpatbh_pharrfnd FROM TABLE @lt_item_patpharma.

    ENDIF.
******************************************* Partial Pharmacy Refund ********************************************************
    LOOP AT lt_phar_item_crt INTO DATA(ls_phar_item).

    ENDLOOP.

***************************************************************************************************************************

    "-------------------------------------------------------------
    " Start: LOG Generation for Pharmacy Refund
    "-------------------------------------------------------------

    " Internal tables (declare statically for multi-use)
    DATA: lt_zphar_rfnd      TYPE STANDARD TABLE OF zphar_rfnd,
          ls_zphar_rfnd_c    TYPE zphar_rfnd,
          ls_zphar_rfnd_u    TYPE zphar_rfnd,
          ls_zphar_rfnd_d    TYPE zphar_rfnd,
          lt_rfnd_log        TYPE STANDARD TABLE OF zphar_rfnd_log,
          ls_rfnd_log        TYPE zphar_rfnd_log,

          lt_zphar_rfnd_item TYPE STANDARD TABLE OF zphar_rfnd_item,
          ls_rfnd_item_c     TYPE zphar_rfnd_item,
          ls_rfnd_item_u     TYPE zphar_rfnd_item,
          ls_rfnd_item_d     TYPE zphar_rfnd_item,
          lt_rfnd_itm_log    TYPE STANDARD TABLE OF zrfnd_itm_log,
          ls_rfnd_itm_log    TYPE zrfnd_itm_log,

          lt_zphrfnd_partial TYPE STANDARD TABLE OF zphrfnd_partial,
          ls_rfnd_part_c     TYPE zphrfnd_partial,
          ls_rfnd_part_u     TYPE zphrfnd_partial,
          ls_rfnd_part_d     TYPE zphrfnd_partial,
          lt_rfnd_part_log   TYPE STANDARD TABLE OF zphrfnd_part_log,
          ls_rfnd_part_log   TYPE zphrfnd_part_log.

    DATA: ztime                TYPE tzntstmps,
          lv_object            TYPE c LENGTH 12 VALUE 'ZNR_PHRFND',
          lv_interval          TYPE c LENGTH 2 VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4 VALUE 2025,
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

*    DATA(LO_GET_NUMBER) = CL_NUMBERRANGE_BUFFER=>GET_INSTANCE( ).

    "---------------------- CREATE LOGS ------------------------
    IF create-zhims_i_zphar_rfnd IS NOT INITIAL.
      lt_zphar_rfnd = CORRESPONDING #( create-zhims_i_zphar_rfnd ).
*      TRY.
*          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
*            EXPORTING IV_OBJECT   = |{ LV_OBJECT }|
*                      IV_INTERVAL = LV_INTERVAL
*                      IV_QUANTITY = LV_QUANTITY
*            IMPORTING EV_NUMBER   = LV_NUMBER
*                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
*          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
*        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERR_C).
*      ENDTRY.

      LOOP AT lt_zphar_rfnd INTO ls_zphar_rfnd_c.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_rfnd_log.
        MOVE-CORRESPONDING ls_zphar_rfnd_c TO ls_rfnd_log.
        ls_rfnd_log-logid              = lv_number.
        ls_rfnd_log-zchangedby         = sy-uname.
        ls_rfnd_log-zchangeat          = ztime.
        ls_rfnd_log-changing_operation = 'CREATE'.
        APPEND ls_rfnd_log TO lt_rfnd_log.
      ENDLOOP.

      IF lt_rfnd_log IS NOT INITIAL.
*        INSERT ZPHAR_RFND_LOG FROM TABLE @LT_RFND_LOG.
      ENDIF.

      "--------- Item1 Logs -------------
      IF create-zhims_i_zphar_rfnd_item IS NOT INITIAL.
        lt_zphar_rfnd_item = CORRESPONDING #( create-zhims_i_zphar_rfnd_item ).
        LOOP AT lt_zphar_rfnd_item INTO ls_rfnd_item_c.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rfnd_itm_log.
          MOVE-CORRESPONDING ls_rfnd_item_c TO ls_rfnd_itm_log.
          ls_rfnd_itm_log-logid              = lv_number.
          ls_rfnd_itm_log-zchangedby         = sy-uname.
          ls_rfnd_itm_log-zchangeat          = ztime.
          ls_rfnd_itm_log-changing_operation = 'CREATE'.
          APPEND ls_rfnd_itm_log TO lt_rfnd_itm_log.
        ENDLOOP.
        IF lt_rfnd_itm_log IS NOT INITIAL.
*          INSERT ZRFND_ITM_LOG FROM TABLE @LT_RFND_ITM_LOG. " << updated table name
        ENDIF.
      ENDIF.

      "--------- Item2 Logs -------------
      IF create-zhims_i_phar_refund_partial IS NOT INITIAL.
        lt_zphrfnd_partial = CORRESPONDING #( create-zhims_i_phar_refund_partial ).
        LOOP AT lt_zphrfnd_partial INTO ls_rfnd_part_c.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rfnd_part_log.
          MOVE-CORRESPONDING ls_rfnd_part_c TO ls_rfnd_part_log.
          ls_rfnd_part_log-logid              = lv_number.
          ls_rfnd_part_log-zchangedby         = sy-uname.
          ls_rfnd_part_log-zchangeat          = ztime.
          ls_rfnd_part_log-changing_operation = 'CREATE'.
          APPEND ls_rfnd_part_log TO lt_rfnd_part_log.
        ENDLOOP.
        IF lt_rfnd_part_log IS NOT INITIAL.
*          INSERT ZPHRFND_PART_LOG FROM TABLE @LT_RFND_PART_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

    "---------------------- UPDATE LOGS ------------------------
    IF update-zhims_i_zphar_rfnd IS NOT INITIAL.
      lt_zphar_rfnd = CORRESPONDING #( update-zhims_i_zphar_rfnd ).
*      TRY.
*          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
*            EXPORTING IV_OBJECT   = |{ LV_OBJECT }|
*                      IV_INTERVAL = LV_INTERVAL
*                      IV_QUANTITY = LV_QUANTITY
*            IMPORTING EV_NUMBER   = LV_NUMBER
*                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
*          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
*        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERR_U).
*      ENDTRY.

      LOOP AT lt_zphar_rfnd INTO ls_zphar_rfnd_u.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_rfnd_log.
        MOVE-CORRESPONDING ls_zphar_rfnd_u TO ls_rfnd_log.
        ls_rfnd_log-logid              = lv_number.
        ls_rfnd_log-zchangedby         = sy-uname.
        ls_rfnd_log-zchangeat          = ztime.
        ls_rfnd_log-changing_operation = 'UPDATE'.
        APPEND ls_rfnd_log TO lt_rfnd_log.
      ENDLOOP.

      IF lt_rfnd_log IS NOT INITIAL.
*        INSERT ZPHAR_RFND_LOG FROM TABLE @LT_RFND_LOG.
      ENDIF.

      "--------- Item1 Logs -------------
      IF update-zhims_i_zphar_rfnd_item IS NOT INITIAL.
        lt_zphar_rfnd_item = CORRESPONDING #( update-zhims_i_zphar_rfnd_item ).
        LOOP AT lt_zphar_rfnd_item INTO ls_rfnd_item_u.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rfnd_itm_log.
          MOVE-CORRESPONDING ls_rfnd_item_u TO ls_rfnd_itm_log.
          ls_rfnd_itm_log-logid              = lv_number.
          ls_rfnd_itm_log-zchangedby         = sy-uname.
          ls_rfnd_itm_log-zchangeat          = ztime.
          ls_rfnd_itm_log-changing_operation = 'UPDATE'.
          APPEND ls_rfnd_itm_log TO lt_rfnd_itm_log.
        ENDLOOP.
        IF lt_rfnd_itm_log IS NOT INITIAL.
*          INSERT ZRFND_ITM_LOG FROM TABLE @LT_RFND_ITM_LOG. " << updated table name
        ENDIF.
      ENDIF.

      "--------- Item2 Logs -------------
      IF update-zhims_i_phar_refund_partial IS NOT INITIAL.
        lt_zphrfnd_partial = CORRESPONDING #( update-zhims_i_phar_refund_partial ).
        LOOP AT lt_zphrfnd_partial INTO ls_rfnd_part_u.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rfnd_part_log.
          MOVE-CORRESPONDING ls_rfnd_part_u TO ls_rfnd_part_log.
          ls_rfnd_part_log-logid              = lv_number.
          ls_rfnd_part_log-zchangedby         = sy-uname.
          ls_rfnd_part_log-zchangeat          = ztime.
          ls_rfnd_part_log-changing_operation = 'UPDATE'.
          APPEND ls_rfnd_part_log TO lt_rfnd_part_log.
        ENDLOOP.
        IF lt_rfnd_part_log IS NOT INITIAL.
*          INSERT ZPHRFND_PART_LOG FROM TABLE @LT_RFND_PART_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

    "---------------------- DELETE LOGS ------------------------
    IF delete-zhims_i_zphar_rfnd IS NOT INITIAL.
      lt_zphar_rfnd = CORRESPONDING #( delete-zhims_i_zphar_rfnd ).
*      TRY.
*          LO_GET_NUMBER->IF_NUMBERRANGE_BUFFER~NUMBER_GET_MAIN_MEMORY(
*            EXPORTING IV_OBJECT   = |{ LV_OBJECT }|
*                      IV_INTERVAL = LV_INTERVAL
*                      IV_QUANTITY = LV_QUANTITY
*            IMPORTING EV_NUMBER   = LV_NUMBER
*                      EV_RETURNED_QUANTITY = LV_RETURNED_QUANTITY ).
*          SHIFT LV_NUMBER LEFT DELETING LEADING '0'.
*        CATCH CX_NUMBER_RANGES INTO DATA(LX_NR_ERR_D).
*      ENDTRY.

      LOOP AT lt_zphar_rfnd INTO ls_zphar_rfnd_d.
        GET TIME STAMP FIELD ztime.
        CLEAR ls_rfnd_log.
        MOVE-CORRESPONDING ls_zphar_rfnd_d TO ls_rfnd_log.
        ls_rfnd_log-logid              = lv_number.
        ls_rfnd_log-zchangedby         = sy-uname.
        ls_rfnd_log-zchangeat          = ztime.
        ls_rfnd_log-changing_operation = 'DELETE'.
        APPEND ls_rfnd_log TO lt_rfnd_log.
      ENDLOOP.
      IF lt_rfnd_log IS NOT INITIAL.
*        INSERT ZPHAR_RFND_LOG FROM TABLE @LT_RFND_LOG.
      ENDIF.

      "--------- Item1 Logs -------------
      IF delete-zhims_i_zphar_rfnd_item IS NOT INITIAL.
        lt_zphar_rfnd_item = CORRESPONDING #( delete-zhims_i_zphar_rfnd_item ).
        LOOP AT lt_zphar_rfnd_item INTO ls_rfnd_item_d.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rfnd_itm_log.
          MOVE-CORRESPONDING ls_rfnd_item_d TO ls_rfnd_itm_log.
          ls_rfnd_itm_log-logid              = lv_number.
          ls_rfnd_itm_log-zchangedby         = sy-uname.
          ls_rfnd_itm_log-zchangeat          = ztime.
          ls_rfnd_itm_log-changing_operation = 'DELETE'.
          APPEND ls_rfnd_itm_log TO lt_rfnd_itm_log.
        ENDLOOP.
        IF lt_rfnd_itm_log IS NOT INITIAL.
*          INSERT ZRFND_ITM_LOG FROM TABLE @LT_RFND_ITM_LOG. " << updated table name
        ENDIF.
      ENDIF.

      "--------- Item2 Logs -------------
      IF delete-zhims_i_phar_refund_partial IS NOT INITIAL.
        lt_zphrfnd_partial = CORRESPONDING #( delete-zhims_i_phar_refund_partial ).
        LOOP AT lt_zphrfnd_partial INTO ls_rfnd_part_d.
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rfnd_part_log.
          MOVE-CORRESPONDING ls_rfnd_part_d TO ls_rfnd_part_log.
          ls_rfnd_part_log-logid              = lv_number.
          ls_rfnd_part_log-zchangedby         = sy-uname.
          ls_rfnd_part_log-zchangeat          = ztime.
          ls_rfnd_part_log-changing_operation = 'DELETE'.
          APPEND ls_rfnd_part_log TO lt_rfnd_part_log.
        ENDLOOP.
        IF lt_rfnd_part_log IS NOT INITIAL.
*          INSERT ZPHRFND_PART_LOG FROM TABLE @LT_RFND_PART_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

    "-------------------------------------------------------------
    " End: LOG Generation for Pharmacy Refund
    "-------------------------------------------------------------

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zphar_rfnd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PUBLIC SECTION.
    TYPES: tt_stock_item TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE
                        DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    TYPES to_material_document_item TYPE tt_stock_item.
    TYPES: END OF ty_s_deep_create.

  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 1000000,
               c_max  TYPE i VALUE 1999999,
               c_code TYPE char03 VALUE 'PHR'.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zphar_rfnd RESULT result.

    METHODS calculatenetamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rfnd~calculatenetamount.

    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rfnd~sys_fields.
    METHODS returnprocess FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rfnd~returnprocess.
    METHODS total_refund FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_rfnd~total_refund.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zphar_rfnd RESULT result.

    METHODS refundprocess FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_rfnd~refundprocess.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zphar_rfnd RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_rfnd~print.

    METHODS earlynumbering FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_rfnd.

    METHODS earlynumbering_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_rfnd\_phar_rfnd_item.

    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_MATERIAL_DOCUMENT_REST'.

**********************************************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

**********************************************************************



ENDCLASS.

CLASS lhc_zhims_i_zphar_rfnd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.



  METHOD earlynumbering.
    SELECT SINGLE FROM zphar_rfnd FIELDS MAX( zrefund )  INTO @DATA(max_ph_bill).
    SELECT SINGLE FROM zphar_rfnd_dt FIELDS MAX( zrefund ) INTO @DATA(max_ph_bill_dt).

    DATA(id_max) = CONV i( max_ph_bill+3(7) ).
    DATA(id_max1) = CONV i( max_ph_bill_dt+3(7) ).

    LOOP AT entities INTO DATA(entity).
      IF id_max IS INITIAL.
        id_max = c_min.
      ELSE.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.

      entity-zrefund = |{ c_code }|  && |{ id_max }| .

      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_zphar_rfnd.
*SELECT SINGLE FROM zphar_rfnd FIELDS MAX( zrefund )  INTO @DATA(id_max1).
    ENDLOOP.

  ENDMETHOD.



  METHOD calculatenetamount.
*    DATA: lv_net_amt TYPE zhims_i_zphar_rfnd-amount.
*
*    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
*    ENTITY zhims_i_zphar_rfnd
*       ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lv_header)
*       ENTITY zhims_i_zphar_rfnd BY \_phar_rfnd_item
*       ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lv_item).
*
*
*    IF lv_header IS NOT INITIAL.
*      DATA(lv_patient) = lv_header[ 1 ]-zpatientid.
*      DATA(lv_bill) = lv_header[ 1 ]-zrfndbillno.
*    ENDIF.
*    SELECT SINGLE znet_amt , zcust_status FROM zpharmacy_bill
*           WHERE zpatient_id = @lv_patient AND zphar_bill_no = @lv_bill
*          INTO @DATA(lv_bill_amt).
*
*    SELECT SINGLE FROM zhims_i_patient_reg FIELDS concatenated_name WHERE customerid = @lv_patient  INTO  @DATA(lv_patname).
*
*
*    LOOP AT lv_header ASSIGNING FIELD-SYMBOL(<fs_hdr>).
*      IF <fs_hdr>-zpatientname IS INITIAL.
*        <fs_hdr>-zpatientname = lv_patname.
*      ENDIF.
*      <fs_hdr>-amount = lv_bill_amt-znet_amt.
*      <fs_hdr>-zcuststatus = lv_bill_amt-zcust_status.
*      <fs_hdr>-cuky = 'INR'.
*    ENDLOOP.
*
*    MODIFY ENTITIES OF
*       zhims_i_zphar_rfnd IN LOCAL MODE
*       ENTITY zhims_i_zphar_rfnd
*       UPDATE FIELDS ( amount cuky  zcuststatus zpatientname )
*       WITH CORRESPONDING #( lv_header ).
*       WITH CORRESPONDING #( KEYS )
*       WITH VALUE #( FOR LS_KEY IN KEYS  ( %KEY = LS_KEY-%KEY
*       AMOUNT = LV_BILL_AMT
*       CUKY = 'INR' ) )   .
*     ENDLOOP.
    .

  ENDMETHOD.

  METHOD earlynumbering_child.


    SELECT itemno, zrefund FROM zpharfnd_itm_dt
    FOR ALL ENTRIES IN @entities
    WHERE zrefund = @entities-zrefund
     INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

*    Code refered from OPD CS *
      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE zrefund = @ls_final_key-zrefund
       INTO @DATA(lv_itemno).
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-itemno = lv_itemno.
        ls_item-zrefund = ls_final_key-zrefund.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_zphar_rfnd_item.
      ENDLOOP.
********************************

    ENDLOOP.

  ENDMETHOD.

  METHOD sys_fields.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zphar_rfnd,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zphar_rfnd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zphar_rfnd.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    DATA : lv_pat_id   TYPE zhims_i_zphar_rfnd-zpatientid,
           lv_cust_st  TYPE zhims_i_zphar_rfnd-zcuststatus,
           lv_pat_name TYPE zhims_i_zphar_rfnd-zpatientname.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(phar_rfnd)
     FAILED DATA(phar_rfnd_read_failed).
    LOOP AT phar_rfnd INTO DATA(ls_phar).
      SELECT SINGLE * FROM zpharmacy_bill WHERE zpatient_id = @ls_phar-uhid
      AND zphar_bill_no = @ls_phar-zrfndbillno INTO @DATA(ls_phar_bill).
      SELECT SINGLE concatenated_name FROM zhims_i_patient_reg WHERE customerid = @ls_phar-uhid INTO @lv_pat_name.
      lv_cust_st = ls_phar_bill-zcust_status.
*lv_pat_name = ls_phar_bill-

      IF ls_phar_bill-zcust_status = lv_ipdstat.
        lv_pat_id = ls_phar_bill-zipd_patient_id.

      ELSEIF  ls_phar_bill-zcust_status = lv_opdstat.
        lv_pat_id = ls_phar_bill-zopd_patient_id.

      ELSEIF  ls_phar_bill-zcust_status = lv_extstat.
        lv_pat_id = ls_phar_bill-zext_cust.

      ELSEIF  ls_phar_bill-zcust_status = lv_regstat.
        lv_pat_id = ls_phar_bill-zreg_patient_id.

      ENDIF.
      DATA(lv_total_bill) = ls_phar_bill-znet_amt.
      DATA(lv_cuky) = 'INR'.

    ENDLOOP.
*zpatientname zpatientid zcuststatus zdate ztime amount cuky

    MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
   ENTITY zhims_i_zphar_rfnd

   UPDATE
   FIELDS ( ztrandate ) WITH
     VALUE #( FOR rfnd IN phar_rfnd (

                   %key = rfnd-%key
                   %is_draft = rfnd-%is_draft
*                         zrefund = rfnd-zrefund
*                         zpatientid = rfnd-zpatientid
                   ztrandate    = sys_date
*                   zdate        = sys_date
*                   ztime        = systime_local
*                   zpatientid   = lv_pat_id
*                   zpatientname = lv_pat_name
*                   zcuststatus  = lv_cust_st
*                   amount       = lv_total_bill
                   cuky         = lv_cuky
                %control = VALUE #(
                   ztrandate     = if_abap_behv=>mk-on
*                   zdate         = if_abap_behv=>mk-on
*                   ztime         = if_abap_behv=>mk-on
*                   zpatientid    = if_abap_behv=>mk-on
*                   zpatientname  = if_abap_behv=>mk-on
*                   zcuststatus   = if_abap_behv=>mk-on
*                   amount        = if_abap_behv=>mk-on
                   cuky          = if_abap_behv=>mk-on
                                     ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.

  ENDMETHOD.

  METHOD returnprocess.

  ENDMETHOD.

  METHOD total_refund.

    TYPES: BEGIN OF ty_total_rfnd,
             total_ref_amt TYPE zphar_rfnd-total_ref_amt,
             cuky          TYPE zphar_rfnd-cuky,
           END OF ty_total_rfnd.
    DATA: lt_total_rfnd TYPE TABLE OF ty_total_rfnd.
*          TEMP_KEYS     LIKE ZHIMS_I_ZPHAR_RFND_ITEM.

    DATA: lv_rfnd TYPE zphar_rfnd-total_ref_amt,
          lv_cuky TYPE zphar_rfnd-cuky.
*    TEMP_KEYS  = VALUE #( ( %CID_REF = KEYS[ 1 ]-%CID_REF %IS_DRAFT = IF_ABAP_BEHV=>MK-ON Zrefund = KEYS[ 1 ]-ZREFUND ) ).

    DATA: lv_disc_amt TYPE zphar_rfnd-amount.
    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd
    FIELDS ( zrefund totalrefamt amount cuky )
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_rfnd).

    READ ENTITIES OF zhims_i_zphar_rfnd  IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd BY \_phar_rfnd_item
    FIELDS ( zrefund itemno amount cuky )
    WITH CORRESPONDING #( it_rfnd )
    RESULT DATA(it_rfnd_itm).


    CLEAR : lt_total_rfnd.

    LOOP AT it_rfnd ASSIGNING FIELD-SYMBOL(<wa_rfnd>).
*
      LOOP AT it_rfnd_itm ASSIGNING FIELD-SYMBOL(<wa_rfnd_itm>)
*                                 USING KEY ENTITY
                                 WHERE zrefund = <wa_rfnd>-zrefund
                                 AND zrfndbillno = <wa_rfnd>-zrfndbillno
                                 .

        APPEND VALUE #(   total_ref_amt = <wa_rfnd_itm>-amount cuky = <wa_rfnd_itm>-cuky )
        TO lt_total_rfnd.
      ENDLOOP.
      LOOP AT lt_total_rfnd ASSIGNING FIELD-SYMBOL(<ls_total_rfnd>).

        lv_rfnd  += <ls_total_rfnd>-total_ref_amt.
        <wa_rfnd>-cuky = <ls_total_rfnd>-cuky.

      ENDLOOP.
      <wa_rfnd>-totalrefamt  = round( val = lv_rfnd dec = 0 ).      "Header Total Refund Amount
      <wa_rfnd>-finaladjbillamt  = ( <wa_rfnd>-amount - <wa_rfnd>-totalrefamt ).      "Header Total Refund Amount
      <wa_rfnd>-ztrandate = sys_date.
      MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
      ENTITY zhims_i_zphar_rfnd
      UPDATE FIELDS ( finaladjbillamt totalrefamt cuky ztrandate )
      WITH CORRESPONDING #( it_rfnd ).



    ENDLOOP.

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
     ENTITY zhims_i_zphar_rfnd
     ALL FIELDS WITH CORRESPONDING #( keys )
     RESULT DATA(lt_phar).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARRFND'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).

    LOOP AT lt_phar INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_custstatus-zpatientid INTO @DATA(ls_discharge).
      SELECT SINGLE * FROM zpharmacy_bill WHERE zphar_bill_no = @ls_custstatus-zrfndbillno
                                                 AND zpatient_id = @ls_custstatus-uhid INTO @DATA(ls_pharbill).
      APPEND VALUE #(
        %tky = ls_custstatus-%tky


        %action-refundprocess = COND #(  WHEN  ( ( ( ls_pharbill-med_mov_doc IS NOT INITIAL
                                                               OR ls_pharbill-so IS NOT INITIAL )
                                                               AND ls_auth-readflag = abap_true
                                                            )
                                                            OR ls_discharge IS INITIAL
                                                             )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #( WHEN ( ( ( ls_pharbill-med_mov_doc IS NOT INITIAL
                                   OR ls_pharbill-so IS NOT INITIAL )
                                   OR ls_discharge IS INITIAL )
                                   AND ls_auth-updateflag = abap_true
                                    )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )

       %action-edit = COND #( WHEN  ( ( ( ls_pharbill-med_mov_doc IS NOT INITIAL
                                   OR ls_pharbill-so IS NOT INITIAL )
                                   OR ls_discharge IS INITIAL )
                                   AND ls_auth-updateflag = abap_true
                                    )

                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #( WHEN  ( ( ( ls_pharbill-med_mov_doc IS NOT INITIAL
                                   OR ls_pharbill-so IS NOT INITIAL )
                                   OR ls_discharge IS INITIAL )
                                   AND ls_auth-deleteflag = abap_true
                                    )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )


                  ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD refundprocess.
    DATA: ls_stock_data     TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    DATA: lt_stock_item_data TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE DEFAULT KEY.
    DATA: ls_stock_item_data TYPE ymaterial_document_scom=>tys_a_material_document_item_t.
    DATA: reported_so LIKE LINE OF reported-zhims_i_zphar_rfnd.
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_phar_rfnd_hdr)
    ENTITY zhims_i_zphar_rfnd BY \_phar_rfnd_item
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_phar_rfnd_item).

    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.


    DATA(lv_uhid) = lt_phar_rfnd_hdr[ 1 ]-uhid.
    SELECT SINGLE zloc_detl FROM zpatient_reg WHERE customerid = @lv_uhid
    INTO @DATA(lv_location).

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    DATA(lv_phar_bill) = lt_phar_rfnd_hdr[ 1 ]-zrfndbillno.

    ls_stock_data-document_date = CONV datn( sys_date ).
    ls_stock_data-posting_date = CONV datn( sys_date ).
    ls_stock_data-goods_movement_code = '05'.
    ls_stock_data-reference_document = lt_phar_rfnd_hdr[ 1 ]-zrefund.

    LOOP AT lt_phar_rfnd_item ASSIGNING FIELD-SYMBOL(<fs_phar_item>) WHERE rfndqty GT 0.

      IF lv_location EQ 'KOLKATA'.
        ls_stock_item_data-plant = 'KL01'.
      ELSEIF lv_location EQ 'SILIGURI'.
        ls_stock_item_data-plant = 'SL01'.
      ENDIF.
      IF lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_ipdstat.
        ls_stock_item_data-storage_location = 'KLIP'.

      ELSEIF lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_opdstat.
        ls_stock_item_data-storage_location = 'KLOP'.

      ELSEIF  lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_extstat.
        ls_stock_item_data-storage_location = 'KLOP'.

      ELSEIF  lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_regstat.
        ls_stock_item_data-storage_location = 'KLOP'.

      ENDIF.
*        ls_stock_item_data-plant = 'KL01'.

      ls_stock_item_data-material = <fs_phar_item>-drug.
      ls_stock_item_data-goods_movement_type = '501'.
      SELECT SINGLE * FROM zphr_drug_itm  WHERE zphar_bill_no = @lv_phar_bill
      AND drug_batch = @<fs_phar_item>-drug AND batch = @<fs_phar_item>-batch INTO @DATA(ls_pharmacy_bill).
      IF <fs_phar_item>-rfndqty LE ls_pharmacy_bill-zqty.
        ls_stock_item_data-quantity_in_entry_unit = <fs_phar_item>-rfndqty.
      ELSE.
        APPEND VALUE #( %key =  <fs_phar_item>-%key
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                        text = 'The Drug Quantity ' ) ) TO reported-zhims_i_zphar_rfnd.
      ENDIF.
      ls_stock_item_data-batch = <fs_phar_item>-batch.
      ls_stock_item_data-entry_unit = <fs_phar_item>-unitfield.
*        ls_stock_item_data-issuing_or_receiving_plant = 'KL01'.
*        ls_stock_item_data-issuing_or_receiving_stora = 'KLIP'.
*        ls_stock_item_data-issg_or_rcvg_material = '37'.
*        ls_stock_item_data-issg_or_rcvg_batch = 'BD100'.
*        ls_stock_item_data-cost_center = '2010100000'.

      APPEND ls_stock_item_data TO lt_stock_item_data.
      CLEAR: ls_stock_item_data.

    ENDLOOP.

    DATA:
      ls_business_data TYPE ty_s_deep_create,
      lo_http_client   TYPE REF TO if_web_http_client,
      lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
      lo_request       TYPE REF TO /iwbep/if_cp_request_create,
      lo_response      TYPE REF TO /iwbep/if_cp_response_create,
      ls_deep_data     TYPE ty_s_deep_create,
      result           TYPE ty_s_deep_create.

    TRY.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                            comm_scenario  = comm_scenario
                                                            service_id     = service_id
               ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
          EXPORTING
             is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                 proxy_model_id      = 'YMATERIAL_DOCUMENT_SCOM'
                                                 proxy_model_version = '0001' )
            io_http_client             = lo_http_client
            iv_relative_service_root   = '' ).
        ASSERT lo_http_client IS BOUND.
        DATA it_stock_property TYPE TABLE OF string.
        DATA it_stock_item_property TYPE TABLE OF string.

        it_stock_property = VALUE #(
*                                    ( |MATERIAL_DOCUMENT_YEAR| )
*                                    ( |INVENTORY_TRANSACTION_TYPE| )
                                    ( |DOCUMENT_DATE| )
                                    ( |POSTING_DATE| )
*                                    ( |CREATION_DATE| )
                                    ( |GOODS_MOVEMENT_CODE| )
                                    ( |REFERENCE_DOCUMENT| )

                                     ).
        it_stock_item_property = VALUE #(
                                            ( |PLANT| )
                                            ( |STORAGE_LOCATION| )
                                            ( |MATERIAL| )
                                            ( |GOODS_MOVEMENT_TYPE| )
                                            ( |QUANTITY_IN_ENTRY_UNIT| )
                                            ( |BATCH| )
                                            ( |ENTRY_UNIT| )
*                                            ( |ISSUING_OR_RECEIVING_PLANT| )
*                                            ( |ISSUING_OR_RECEIVING_STORA| )
*                                            ( |ISSG_OR_RCVG_MATERIAL| )
*                                            ( |ISSG_OR_RCVG_BATCH| )
                                            ( |COST_CENTER| )


                                         ).

        MOVE-CORRESPONDING ls_stock_data TO ls_deep_data.
        ls_deep_data-to_material_document_item = lt_stock_item_data.
        lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_MATERIAL_DOCUMENT_HEADER' )->create_request_for_create( ).
        DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
        lo_data_description_node->set_properties( it_stock_property  ).
        lo_data_description_node->add_child( 'TO_MATERIAL_DOCUMENT_ITEM' )->set_properties( it_stock_item_property ).
        lo_request->set_deep_business_data(
        is_business_data    = ls_deep_data
        io_data_description = lo_data_description_node ).
        lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
        lo_request->check_execution( ).
        result = ls_business_data.

        DATA: lv_error TYPE string.
*          MODIFY zhims_i_zphar_rfnd i

      CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
        lv_error = lx_remote->get_longtext(  ).
        " Handle remote Exception
        " It contains details about the problems of your http(s) connection


      CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
        lv_error = lx_gateway->get_longtext(  ).
        " Handle Exception

      CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
        lv_error = lx_web_http_client_error->get_longtext(  ).
        " Handle Exception
        RAISE SHORTDUMP lx_web_http_client_error.

      CATCH cx_http_dest_provider_error.
        "handle exception
    ENDTRY.
    IF  result-material_document IS NOT INITIAL.
      MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
                 ENTITY zhims_i_zphar_rfnd
                 UPDATE
                 FIELDS ( stdrefundno ) WITH
             VALUE #( FOR rfnd IN lt_phar_rfnd_hdr (

                 %key = rfnd-%key
                 %is_draft = rfnd-%is_draft
                 stdrefundno = result-material_document
                 %control = VALUE #(
                 stdrefundno = if_abap_behv=>mk-on ) ) )
MAPPED DATA(mapped_resp)
   FAILED DATA(failed_resp)
   REPORTED DATA(reported_resp).
      reported_so-%msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-success
                         text = |Medicine refund { result-material_document } has been done .| ).
      APPEND reported_so TO reported-zhims_i_zphar_rfnd.
    ENDIF.
    IF lv_error IS NOT INITIAL.
      CLEAR : reported_so.
      reported_so-%msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-error
                           text = lv_error ).
      APPEND reported_so TO reported-zhims_i_zphar_rfnd.
      reported_so-%msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = |Medicine has not refunded.| ).
      APPEND reported_so TO reported-zhims_i_zphar_rfnd.
    ENDIF.
  ENDMETHOD.



  METHOD get_global_authorizations.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PHARRFND'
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
    ENDIF."


  ENDMETHOD.



  METHOD print.

    TYPES: BEGIN OF ty_refund_item,
             drug     TYPE  maktx,
             batch    TYPE c LENGTH 10,
             exp_date TYPE zvdate,
             mrp      TYPE zamount,
             qty      TYPE zquanty,
             disc     TYPE zamount,
             amt      TYPE zamount,

           END OF ty_refund_item,
           BEGIN OF ty_refunamt,
             ref_amt TYPE zamount,
           END OF ty_refunamt,
           BEGIN OF ty_refundby,
             ref_dby TYPE c LENGTH 120,
           END OF ty_refundby.

    DATA : it_refund TYPE STANDARD TABLE OF ty_refund_item,
           wa_refund TYPE ty_refund_item.

    TYPES: BEGIN OF ty_phar_rfnd,
             ref_no      TYPE zdoc_no,
             pat_name    TYPE zpatient_name,
             pat_code    TYPE zpatient_id,
             bill_no     TYPE zadm_id,
             ref_date    TYPE zvdate,
             ref_time    TYPE ztime,
             cust_name   TYPE zpatient_name,
             bill_date   TYPE zvdate,
             billtime    TYPE ztime,
             refund_item TYPE STANDARD TABLE OF ty_refund_item WITH NON-UNIQUE DEFAULT KEY,
             refundamt   TYPE STANDARD TABLE OF ty_refunamt WITH NON-UNIQUE DEFAULT KEY,
             refundby    TYPE STANDARD TABLE OF ty_refundby WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_phar_rfnd.


    DATA: wa_phar_rfnd TYPE ty_phar_rfnd,
          it_refundamt TYPE TABLE OF ty_refunamt,
          it_refundby  TYPE TABLE OF ty_refundby,
          wa_refundamt TYPE ty_refunamt,
          wa_refundby  TYPE ty_refundby.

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
    DATA : lv_total_amt TYPE zamount.
**********************************************************************
    DATA(lt_keys) = keys.
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_phar_pdf).
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd BY \_phar_rfnd_partial
    ALL FIELDS
    WITH CORRESPONDING #( it_phar_pdf )
    RESULT DATA(it_drugitem_pdf).
    .
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
   ENTITY zhims_i_zphar_rfnd BY \_phar_rfnd_item
   ALL FIELDS
   WITH CORRESPONDING #( it_phar_pdf )
   RESULT DATA(it_drugitem1_pdf).
    .
    LOOP AT lt_keys INTO DATA(ls_key).
      LOOP AT it_phar_pdf ASSIGNING FIELD-SYMBOL(<fs_phar_pdf>).
        SELECT SINGLE zfname, zmname, zlname FROM zpatient_reg
          WHERE customerid EQ @<fs_phar_pdf>-uhid INTO ( @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname)  ).

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE  customerid EQ @<fs_phar_pdf>-uhid INTO @DATA(lv_location).
        SELECT SINGLE * FROM zpharmacy_bill WHERE zphar_bill_no = @<fs_phar_pdf>-zrfndbillno INTO @DATA(ls_pharbill).
        IF <fs_phar_pdf>-zcuststatus EQ 'EXT PATIEN'.

          wa_phar_rfnd-pat_name = <fs_phar_pdf>-zpatientname.
        ELSE.
          CONCATENATE lv_fname lv_mname lv_lname INTO wa_phar_rfnd-pat_name SEPARATED BY space.
        ENDIF.


        wa_phar_rfnd-bill_no = <fs_phar_pdf>-zrfndbillno.
        wa_phar_rfnd-ref_no = <fs_phar_pdf>-zrefund.
        wa_phar_rfnd-cust_name = wa_phar_rfnd-pat_name.
        wa_phar_rfnd-pat_code = <fs_phar_pdf>-uhid.
        wa_phar_rfnd-ref_time = <fs_phar_pdf>-ztime.
        wa_phar_rfnd-bill_date = ls_pharbill-zeff_date.
        wa_phar_rfnd-billtime = ls_pharbill-zeff_time.
        IF it_drugitem_pdf IS NOT INITIAL.

          LOOP AT it_drugitem_pdf ASSIGNING FIELD-SYMBOL(<fs_rfnd_pdf>) WHERE
          refunddate = ls_key-%param-zdate
          AND hiderefund = abap_false.
            wa_phar_rfnd-ref_date = ls_key-%param-zdate.
            wa_refund-drug = <fs_rfnd_pdf>-drugdes.
            wa_refund-batch = <fs_rfnd_pdf>-batch.
            wa_refund-exp_date = <fs_rfnd_pdf>-expdate.
            wa_refund-mrp = <fs_rfnd_pdf>-zrate.
            wa_refund-qty = <fs_rfnd_pdf>-rfndqty.
            wa_refund-disc = <fs_rfnd_pdf>-disc.
            wa_refund-amt = <fs_rfnd_pdf>-amount.
            lv_total_amt += <fs_rfnd_pdf>-amount.
            APPEND wa_refund TO it_refund.
            CLEAR: wa_refund.
          ENDLOOP.
        ELSE.
          LOOP AT it_drugitem1_pdf ASSIGNING FIELD-SYMBOL(<fs_rfnd1_pdf>) WHERE
          rfndqty GT 0
          AND refundststus = 'DONE'
          AND hiderefund = abap_false.
            wa_phar_rfnd-ref_date = <fs_phar_pdf>-ztrandate.
            wa_refund-drug = <fs_rfnd1_pdf>-drugdes.
            wa_refund-batch = <fs_rfnd1_pdf>-batch.
            wa_refund-exp_date = <fs_rfnd1_pdf>-expdate.
            wa_refund-mrp = <fs_rfnd1_pdf>-zrate.
            wa_refund-qty = <fs_rfnd1_pdf>-rfndqty.
            wa_refund-disc = <fs_rfnd1_pdf>-disc.
            wa_refund-amt = <fs_rfnd1_pdf>-amount.
            lv_total_amt += <fs_rfnd1_pdf>-amount.
            APPEND wa_refund TO it_refund.
            CLEAR: wa_refund.
          ENDLOOP.
        ENDIF.
        wa_refundamt-ref_amt = lv_total_amt.
        APPEND wa_refundamt TO it_refundamt.
        CLEAR : lv_total_amt.
        TRY.
            wa_refundby-ref_dby   = cl_abap_context_info=>get_user_description( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        APPEND wa_refundby TO it_refundby.

        MOVE-CORRESPONDING it_refund TO wa_phar_rfnd-refund_item.
        MOVE-CORRESPONDING it_refundamt TO  wa_phar_rfnd-refundamt.
        MOVE-CORRESPONDING it_refundby TO   wa_phar_rfnd-refundby.

        DATA: ls_cookies_rcpt TYPE if_web_http_request=>cookies .
        DATA: base64encoder_rcpt TYPE REF TO cl_web_http_utility.
        DATA(demo_mode) = abap_false.

        DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
        DATA tpuser TYPE string.
        DATA tppassword TYPE string.


        http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                      ( name = 'x-csrf-token' value = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                      ).


        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination_rcpt) =
                 cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

            DATA(lo_web_http_client_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_rcpt ) .

            "adding headers
            DATA(lo_web_http_request_rcpt) = lo_web_http_client_rcpt->get_http_request( ).
            lo_web_http_request_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'token_type' value = 'bearer' )
             ) ).


            " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
            lo_web_http_client_rcpt->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
            i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).


            DATA(http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>post ).  "--> works
            DATA(http_status_code_rcpt) = http_response_rcpt->get_status( ).
            DATA(x_csrf_token_rcpt) =  http_response_rcpt->get_header_field( 'x-csrf-token' ).


            DATA(cookies_rcpt) = http_response_rcpt->get_cookies(  ).
            DATA(http_response_body_rcpt) =  http_response_rcpt->get_text( ).

            http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                  ( name = 'x-csrf-token' value =  x_csrf_token_rcpt )
                                  ).
            LOOP AT cookies_rcpt ASSIGNING FIELD-SYMBOL(<fs_cookies_rcpt>).
              lo_web_http_client_rcpt->get_http_request(  )->set_cookie( i_name = <fs_cookies_rcpt>-name i_path = <fs_cookies_rcpt>-path i_value = <fs_cookies_rcpt>-value
                                                             i_domain = <fs_cookies_rcpt>-domain i_expires = <fs_cookies_rcpt>-expires i_secure = <fs_cookies_rcpt>-secure ).
            ENDLOOP.
            lo_web_http_client_rcpt->get_http_request( )->set_header_fields( http_header_fields ).

            "set request method and execute request
            DATA(lo_web_http_response_rcpt) = lo_web_http_client_rcpt->execute( if_web_http_client=>get ).
            DATA(bearer_rcpt) = lo_web_http_response_rcpt->get_header_field( 'access_token' ).
            DATA(lv_response_rcpt) = lo_web_http_response_rcpt->get_text( ).
            DATA(lv_header_rcpt) = lo_web_http_response_rcpt->get_header_field( i_name = 'access_token' ).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        SPLIT lv_response_rcpt AT ',' INTO TABLE DATA(itab_rcpt).

        LOOP AT itab_rcpt INTO DATA(ls_tab_rcpt).

          IF sy-tabix EQ 1.
            SHIFT ls_tab_rcpt BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
            DATA(w_len_rcpt) = strlen( ls_tab_rcpt ).
            w_len_rcpt = w_len_rcpt - 1.
*        subtract 1 from W_LEN.
            DATA(lv_token_rcpt) = ls_tab_rcpt+0(w_len_rcpt).
*        DATA(Bearer_token) = 'Bearer' <token>
            CONCATENATE 'Bearer' lv_token_rcpt INTO DATA(bearer_token_rcpt) SEPARATED BY space.

          ENDIF.

        ENDLOOP.
        "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2_rcpt) =
                 cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_REFUND' ).

            "create HTTP client by destination
            DATA(lo_web_http_client2_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_rcpt ) .

            "adding headers
            DATA(lo_web_http_request2_rcpt) = lo_web_http_client2_rcpt->get_http_request( ).
            lo_web_http_request2_rcpt->set_header_fields( VALUE #(
            (  name = if_web_http_header=>authorization value = bearer_token_rcpt )
            (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
            (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
            (  name = 'DataServiceVersion' value = '2.0' )
            (  name = if_web_http_header=>accept value = 'application/json' )
             ) ).

            "set request method and execute request
            DATA(lo_web_http_response2_rcpt) = lo_web_http_client2_rcpt->execute( if_web_http_client=>get ).
            DATA(lv_response2_rcpt) = lo_web_http_response2_rcpt->get_text( ).


            DATA lr_data_rcpt TYPE REF TO data.
            lr_data_rcpt = /ui2/cl_json=>generate(
              json = lv_response2_rcpt
              pretty_name = /ui2/cl_json=>pretty_mode-camel_case
            ).
            IF lr_data_rcpt IS BOUND.
              ASSIGN lr_data_rcpt->* TO FIELD-SYMBOL(<data_rcpt>).
              __json2abap(
                EXPORTING
                  ir_input_data = <data_rcpt>
                CHANGING
                  cr_abap_data = rs_form_rcpt
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.
            "create http destination by url; API endpoint for API sandbox
            IF lv_location = 'KOLKATA'.
              DATA(lo_http_destination3_rcpt) =
                   cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_REFUND/templates/ZPHARMACY_REFUND' ).
            ELSEIF lv_location = 'SILIGURI'.
              lo_http_destination3_rcpt =
                     cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_REFUND/templates/ZPHARMACY_REFUND_SILIGURI' ).
            ENDIF.
            "create HTTP client by destination
            DATA(lo_web_http_client3_rcpt) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_rcpt ) .

            "adding headers
            DATA(lo_web_http_request3_rcpt) = lo_web_http_client3_rcpt->get_http_request( ).
            lo_web_http_request3_rcpt->set_header_fields( VALUE #(
            (  name = 'Authorization' value = bearer_token_rcpt )
            (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
            (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
            (  name = 'DataServiceVersion' value = '2.0' )
            (  name = 'Accept' value = 'application/json' )
            (  name = 'Content-Type' value = 'application/json' )
             ) ).

            TRY.
              lo_web_http_request3_rcpt->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
              CATCH  cx_web_message_error   INTO DATA(lx_msg_error_rcpt).

            ENDTRY.
            "set request method and execute request
            TRY.
                DATA(lo_web_http_response3_rcpt) = lo_web_http_client3_rcpt->execute( if_web_http_client=>get ).
              CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_rcpt).

            ENDTRY.
            DATA(lv_response3_rcpt) = lo_web_http_response3_rcpt->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.

        DATA lr_data2_rcpt TYPE REF TO data.
        lr_data2_rcpt = /ui2/cl_json=>generate(
          json = lv_response3_rcpt
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data2_rcpt IS BOUND.
          ASSIGN lr_data2_rcpt->* TO FIELD-SYMBOL(<data2_rcpt>).
          __json2abap(
              EXPORTING
                ir_input_data = <data2_rcpt>
              CHANGING
                cr_abap_data = rs_template_rcpt
          ).
        ENDIF.

        DATA: lo_xml_conv2 TYPE REF TO cl_sxml_string_writer.

        lo_xml_conv2 = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

        CALL TRANSFORMATION zpharmacy_refund SOURCE root = wa_phar_rfnd  RESULT XML lo_xml_conv2.

        DATA(ls_output2) = lo_xml_conv2->get_output(  ).

        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*              iv_pq_name      = 'PRINT_QUEUE'
                iv_xml_data     = ls_output2
                iv_xdp_layout   = rs_template_rcpt-xdp_template
                is_options      = VALUE #(
                  trace_level = 2 "Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace_rcpt)
                ev_pdf          = DATA(lv_pdf_rcpt)
            ).

          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.

        <fs_phar_pdf>-attachment = lv_pdf_rcpt.
        <fs_phar_pdf>-mimetype = 'APPLICATION/PDF'.

        CONCATENATE <fs_phar_pdf>-zrfndbillno '.PDF' INTO <fs_phar_pdf>-filename.

        MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
        ENTITY zhims_i_zphar_rfnd
        UPDATE FIELDS (  attachment mimetype filename )
        WITH CORRESPONDING #( it_phar_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

*      DATA : it_phar_rfnd TYPE STANDARD TABLE OF zhims_i_zphar_rfnd WITH UNIQUE SORTED KEY key COMPONENTS zrefund.
*      it_phar_rfnd = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING zrefund = zrefund ).
*
*      MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
*     ENTITY zhims_i_zphar_rfnd
*     EXECUTE refundprocess
*     FROM CORRESPONDING #( keys ).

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

ENDCLASS.

CLASS lhc_zhims_i_zphar_rfnd_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    TYPES: tt_stock_item TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE
                           DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    TYPES to_material_document_item TYPE tt_stock_item.
    TYPES: END OF ty_s_deep_create.

    METHODS calculatetotalamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rfnd_item~calculatetotalamount.
    METHODS netamountchild FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rfnd_item~netamountchild.
    METHODS createbillhead FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rfnd_item~createbillhead.
    METHODS qty FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rfnd_item~qty.
    METHODS refund_print FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rfnd_item~refund_print.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zphar_rfnd_item RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zphar_rfnd_item RESULT result.

    METHODS returnprocess_item FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_rfnd_item~returnprocess_item.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zphar_rfnd_item RESULT result.
    METHODS post_msg FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rfnd_item~post_msg.

    CONSTANTS: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_MATERIAL_DOCUMENT_REST'.

**********************************************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

**********************************************************************

ENDCLASS.

CLASS lhc_zhims_i_zphar_rfnd_item IMPLEMENTATION.

  METHOD calculatetotalamount.

    DATA : it_phar_rfnd TYPE STANDARD TABLE OF zhims_i_zphar_rfnd WITH UNIQUE SORTED KEY key COMPONENTS zrefund.
    it_phar_rfnd = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING zrefund = zrefund ).

    MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
   ENTITY zhims_i_zphar_rfnd
   EXECUTE total_refund
   FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD netamountchild.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2.
    DATA ls_itm_disc TYPE p LENGTH 10 DECIMALS 2.

    READ ENTITY IN LOCAL MODE
     zhims_i_zphar_rfnd_item
     ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lv_item).
*     ALL FIELDS WITH CORRESPONDING #( IT_PHAR_RFND ) RESULT DATA(LV_ITEM).

    LOOP AT lv_item INTO DATA(ls_item).
      IF ls_item-rfndqty IS NOT INITIAL AND ls_item-zrate IS NOT INITIAL.
        ls_itm_disc = ( ( ls_item-zrate * ls_item-rfndqty ) * ls_item-disc / 100 ).
        ls_item-amount = ( ( ls_item-zrate * ls_item-rfndqty ) - ls_itm_disc ).
      ELSE.
        ls_item-amount = 0.
      ENDIF.

      MODIFY ENTITY IN LOCAL MODE
         zhims_i_zphar_rfnd_item
         UPDATE FIELDS ( amount cuky unitfield )
         WITH VALUE #( (
         %key = ls_item-%key
         %is_draft = ls_item-%is_draft
         amount = ls_item-amount
         cuky = 'INR'
         unitfield = 'EA'

        %control = VALUE #( amount    = if_abap_behv=>mk-on
         cuky    = if_abap_behv=>mk-on
         unitfield    = if_abap_behv=>mk-on

        )  )  ).

    ENDLOOP.
  ENDMETHOD.

  METHOD createbillhead.
    DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar)
    ENTITY zhims_i_zphar_rfnd_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar_item).
    LOOP AT lt_phar_item INTO DATA(ls_phar_item).

      DATA(lv_admid) = lt_phar[ 1 ]-zpatientid.
      DATA(lv_patid) = lt_phar[ 1 ]-uhid.
      DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
            lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
            ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @lv_admid INTO @DATA(ls_billhdr).
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = 'ZPHA'  INTO @DATA(ls_spr_billhead).
      SELECT SINGLE * FROM zbill_head_item
       WHERE bill_head = @ls_spr_billhead-billhead
       AND bill_subhead = @ls_spr_billhead-subbillhead
       AND patient_id = @ls_billhdr-patient_id
       AND ipd_bill = @ls_billhdr-ipd_bill
      INTO @DATA(ls_bill_head_item).

      ls_bill_head-patient_id = lv_patid.
      ls_bill_head-ipd_bill = ls_billhdr-ipd_bill.
      ls_bill_head-itm_no = ls_bill_head_item-itm_no.
      ls_bill_head-bill_head = ls_bill_head_item-bill_head.
      ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead    .
      ls_bill_head-amount = ls_bill_head_item-amount + ls_phar_item-amount.
      ls_bill_head-net_amount = ls_bill_head-amount.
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

  METHOD qty.
    DATA report_error LIKE LINE OF reported-zhims_i_zphar_rfnd_item.
    DATA failed_error LIKE LINE OF failed-zhims_i_zphar_rfnd_item.
    DATA lv_exqty TYPE i.
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
      ENTITY zhims_i_zphar_rfnd ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar)
      ENTITY zhims_i_zphar_rfnd_item ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar_item).

    LOOP AT lt_phar_item INTO DATA(ls_phar_item)  .
      DATA error_name TYPE sxco_ad_object_name.

      IF ls_phar_item-maxrfndqty LT  ls_phar_item-alrdy_rfnd_qty .
        lv_exqty = ls_phar_item-rfndqty - ls_phar_item-maxrfndqty.
        failed_error-%key = ls_phar_item-%key.
        report_error-%element-%field-rfndqty = if_abap_behv=>mk-on.
*        report_error-%element-%state_area = 'qty_not_null'
*        report_error-%element-%assoc- = if_abap_behv=>mk-on.
        error_name =  'Quantity'.
        DATA(error_label) = CONV string( '' ).
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = | Exceeded Maximum Refund Quantity { ls_phar_item-maxrfndqty }  | ).
        APPEND report_error  TO reported-zhims_i_zphar_rfnd_item.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhims_i_zphar_rfnd_item.
        CLEAR: failed_error.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD refund_print.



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



  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD returnprocess_item .
    DATA: ls_stock_data     TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    DATA: lt_stock_item_data TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE DEFAULT KEY.
    DATA: ls_stock_item_data TYPE ymaterial_document_scom=>tys_a_material_document_item_t.
    DATA: reported_so  LIKE LINE OF reported-zhims_i_zphar_rfnd,
          failed_error LIKE LINE OF failed-zhims_i_zphar_rfnd_item,
          lv_rfstatus  TYPE c LENGTH 10.
    DATA : lt_keys LIKE keys.
    lt_keys = keys.
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_phar_rfnd_hdr)
    ENTITY zhims_i_zphar_rfnd_item
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_rfnd_item).
    LOOP AT lt_keys INTO DATA(ls_keys).
      IF ls_keys-%param-zyes = abap_true.
        LOOP AT lt_rfnd_item INTO DATA(ls_item).
          lv_rfstatus = 'PROCESSING'.
          IF ls_item-alrdy_rfnd_qty IS INITIAL.
            ls_item-alrdy_rfnd_qty = ls_item-rfndqty.
          ELSE.
            ls_item-alrdy_rfnd_qty += ls_item-rfndqty.
          ENDIF.
          MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
                         ENTITY zhims_i_zphar_rfnd_item
                         UPDATE
                         FIELDS ( refundststus  ) WITH
                     VALUE #(  (

                         %key = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         refundststus = lv_rfstatus

                         %control = VALUE #(
                         refundststus = if_abap_behv=>mk-on
                          ) ) )
                         MAPPED DATA(mapped_resp)
                         FAILED DATA(failed_resp)
                         REPORTED DATA(reported_resp).
        ENDLOOP.
        CLEAR: lv_rfstatus.

        READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
        ENTITY zhims_i_zphar_rfnd_item
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_phar_rfnd_item).

        SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
        SORT: lt_cust_status BY value_position.
        DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
        DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
        DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
        DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.


        DATA(lv_uhid) = lt_phar_rfnd_hdr[ 1 ]-uhid.
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @lv_uhid
        INTO @DATA(lv_location).

        DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
        TRY.
            DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(system_date).
        DATA(lv_phar_bill) = lt_phar_rfnd_hdr[ 1 ]-zrfndbillno.

        ls_stock_data-document_date = CONV datn( sys_date ).
        ls_stock_data-posting_date = CONV datn( sys_date ).
        ls_stock_data-goods_movement_code = '05'.
        ls_stock_data-reference_document = lt_phar_rfnd_hdr[ 1 ]-zrefund.

        LOOP AT lt_phar_rfnd_item ASSIGNING FIELD-SYMBOL(<fs_phar_item>) WHERE rfndqty GT 0
    .
          IF <fs_phar_item>-alrdy_rfnd_qty LE <fs_phar_item>-maxrfndqty.
            IF lv_location EQ 'KOLKATA'.
              ls_stock_item_data-plant = 'KL01'.
            ELSEIF lv_location EQ 'SILIGURI'.
              ls_stock_item_data-plant = 'SL01'.
            ENDIF.
            IF lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_ipdstat AND lv_location EQ 'KOLKATA'.
              ls_stock_item_data-storage_location = 'KLIP'.

            ELSEIF lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_opdstat AND lv_location EQ 'KOLKATA'.
              ls_stock_item_data-storage_location = 'KLOP'.

            ELSEIF  lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_extstat AND lv_location EQ 'KOLKATA'.
              ls_stock_item_data-storage_location = 'KLOP'.

            ELSEIF  lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_regstat AND lv_location EQ 'KOLKATA'.
              ls_stock_item_data-storage_location = 'KLOP'.
            ELSEIF lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_ipdstat AND lv_location EQ 'SILIGURI'.
              ls_stock_item_data-storage_location = 'SLIP'.

            ELSEIF lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_opdstat AND lv_location EQ 'SILIGURI'.
              ls_stock_item_data-storage_location = 'SLOP'.

            ELSEIF  lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_extstat AND lv_location EQ 'SILIGURI'.
              ls_stock_item_data-storage_location = 'SLOP'.

            ELSEIF  lt_phar_rfnd_hdr[ 1 ]-zcuststatus = lv_regstat AND lv_location EQ 'SILIGURI'.
              ls_stock_item_data-storage_location = 'SLOP'.

            ENDIF.
*        ls_stock_item_data-plant = 'KL01'.

            ls_stock_item_data-material = <fs_phar_item>-drug.
            ls_stock_item_data-goods_movement_type = '501'.
            DATA(lv_amount) = <fs_phar_item>-zrate. " Example input

            IF frac( lv_amount ) = 0.
              DATA(lv_char_amount) = |{ trunc( lv_amount ) }|.
            ELSE.
              lv_char_amount = |{ lv_amount }|.
            ENDIF.
            ls_stock_item_data-material_document_item_tex = lv_char_amount.

            SELECT SINGLE * FROM zphr_drug_itm  WHERE zphar_bill_no = @lv_phar_bill
            AND drug_batch = @<fs_phar_item>-drug AND batch = @<fs_phar_item>-batch INTO @DATA(ls_pharmacy_bill).
            IF <fs_phar_item>-rfndqty LE ls_pharmacy_bill-zqty.
              ls_stock_item_data-quantity_in_entry_unit = <fs_phar_item>-rfndqty.
            ELSE.
              APPEND VALUE #( %key =  <fs_phar_item>-%key
                              %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                              text = 'The Drug Quantity ' ) ) TO reported-zhims_i_zphar_rfnd.
            ENDIF.
            ls_stock_item_data-batch = <fs_phar_item>-batch.
            ls_stock_item_data-entry_unit = <fs_phar_item>-unitfield.
*        ls_stock_item_data-issuing_or_receiving_plant = 'KL01'.
*        ls_stock_item_data-issuing_or_receiving_stora = 'KLIP'.
*        ls_stock_item_data-issg_or_rcvg_material = '37'.
*        ls_stock_item_data-issg_or_rcvg_batch = 'BD100'.
*        ls_stock_item_data-cost_center = '2010100000'.

            APPEND ls_stock_item_data TO lt_stock_item_data.
            CLEAR: ls_stock_item_data.
          ELSE.
            failed_error-%key = <fs_phar_item>-%key.
            reported_so-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-error
                                                         text       = | Exceeded Maximum Refund Quantity { <fs_phar_item>-maxrfndqty }  | ).
            APPEND reported_so  TO reported-zhims_i_zphar_rfnd.
            CLEAR: reported_so.
            APPEND failed_error TO failed-zhims_i_zphar_rfnd_item.
            CLEAR: failed_error.
          ENDIF.

        ENDLOOP.

        DATA:
          ls_business_data TYPE ty_s_deep_create,
          lo_http_client   TYPE REF TO if_web_http_client,
          lo_client_proxy  TYPE REF TO /iwbep/if_cp_client_proxy,
          lo_request       TYPE REF TO /iwbep/if_cp_request_create,
          lo_response      TYPE REF TO /iwbep/if_cp_response_create,
          ls_deep_data     TYPE ty_s_deep_create,
          result           TYPE ty_s_deep_create.

        TRY.

            DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                                comm_scenario  = comm_scenario
                                                                service_id     = service_id
                   ).
            lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
            lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
              EXPORTING
                 is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                     proxy_model_id      = 'YMATERIAL_DOCUMENT_SCOM'
                                                     proxy_model_version = '0001' )
                io_http_client             = lo_http_client
                iv_relative_service_root   = '' ).
            ASSERT lo_http_client IS BOUND.
            DATA it_stock_property TYPE TABLE OF string.
            DATA it_stock_item_property TYPE TABLE OF string.

            it_stock_property = VALUE #(
*                                    ( |MATERIAL_DOCUMENT_YEAR| )
*                                    ( |INVENTORY_TRANSACTION_TYPE| )
                                        ( |DOCUMENT_DATE| )
                                        ( |POSTING_DATE| )
*                                    ( |CREATION_DATE| )
                                        ( |GOODS_MOVEMENT_CODE| )
                                        ( |REFERENCE_DOCUMENT| )

                                         ).
            it_stock_item_property = VALUE #(
                                                ( |PLANT| )
                                                ( |STORAGE_LOCATION| )
                                                ( |MATERIAL| )
                                                ( |GOODS_MOVEMENT_TYPE| )
                                                ( |QUANTITY_IN_ENTRY_UNIT| )
                                                ( |BATCH| )
                                                ( |ENTRY_UNIT| )
                                                ( |MATERIAL_DOCUMENT_ITEM_TEX| )
*                                            ( |ISSUING_OR_RECEIVING_PLANT| )
*                                            ( |ISSUING_OR_RECEIVING_STORA| )
*                                            ( |ISSG_OR_RCVG_MATERIAL| )
*                                            ( |ISSG_OR_RCVG_BATCH| )
                                                ( |COST_CENTER| )


                                             ).

            MOVE-CORRESPONDING ls_stock_data TO ls_deep_data.
            ls_deep_data-to_material_document_item = lt_stock_item_data.
            lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_MATERIAL_DOCUMENT_HEADER' )->create_request_for_create( ).
            DATA(lo_data_description_node) = lo_request->create_data_descripton_node( ).
            lo_data_description_node->set_properties( it_stock_property  ).
            lo_data_description_node->add_child( 'TO_MATERIAL_DOCUMENT_ITEM' )->set_properties( it_stock_item_property ).
            lo_request->set_deep_business_data(
            is_business_data    = ls_deep_data
            io_data_description = lo_data_description_node ).
            lo_request->execute( )->get_business_data( IMPORTING es_business_data = ls_business_data ).
            lo_request->check_execution( ).
            result = ls_business_data.

            DATA: lv_error TYPE string.
*          MODIFY zhims_i_zphar_rfnd i

          CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
            lv_error = lx_remote->get_longtext(  ).
            " Handle remote Exception
            " It contains details about the problems of your http(s) connection


          CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
            lv_error = lx_gateway->get_longtext(  ).
            " Handle Exception

          CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
            lv_error = lx_web_http_client_error->get_longtext(  ).
            " Handle Exception
            RAISE SHORTDUMP lx_web_http_client_error.

          CATCH cx_http_dest_provider_error.
            "handle exception
        ENDTRY.

        IF  result-material_document IS NOT INITIAL.
          reported_so-%msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-success
                             text = |Medicine refund { result-material_document } has been done .| ).
          APPEND reported_so TO reported-zhims_i_zphar_rfnd.
        ENDIF.
        IF lv_error IS NOT INITIAL.
          CLEAR : reported_so.
          reported_so-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text = lv_error ).
          APPEND reported_so TO reported-zhims_i_zphar_rfnd.
          reported_so-%msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text = |Medicine has not refunded.| ).
          APPEND reported_so TO reported-zhims_i_zphar_rfnd.
        ENDIF.


        LOOP AT lt_phar_rfnd_item ASSIGNING <fs_phar_item> WHERE rfndqty GT 0
    .
          IF  result-material_document IS NOT INITIAL.
            lv_rfstatus = 'DONE'.
            MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
                       ENTITY zhims_i_zphar_rfnd_item
                       UPDATE
                       FIELDS ( refundststus stdrefundno alrdy_rfnd_qty ) WITH
                   VALUE #( (

                       %key = <fs_phar_item>-%key
                       %is_draft = <fs_phar_item>-%is_draft
                       stdrefundno = result-material_document
                       refundststus = lv_rfstatus
                       alrdy_rfnd_qty = ls_item-alrdy_rfnd_qty
                       %control = VALUE #(
                       stdrefundno = if_abap_behv=>mk-on
                       refundststus = if_abap_behv=>mk-on
                       alrdy_rfnd_qty = if_abap_behv=>mk-on ) ) )
                       MAPPED mapped_resp
                       FAILED failed_resp
                       REPORTED reported_resp.
            SELECT MAX( itemno ) FROM zphrfnd_partial
            WHERE zrefund = @<fs_phar_item>-zrefund
            AND zrfndbillno = @<fs_phar_item>-zrfndbillno
            INTO @DATA(lv_itempar).
            lv_itempar += 1.
            MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
             ENTITY zhims_i_zphar_rfnd
               CREATE BY \_phar_rfnd_partial
                 AUTO FILL CID

                 FIELDS ( itemno zrefund zrfndbillno zpatientid amount drug stdrefundno
                          drugdes batch expdate zrate unitfield rfndqty disc cuky
                          refunddate zcreatedby zcreatedat )
                 WITH VALUE #(

                     ( %is_draft = <fs_phar_item>-%is_draft
                       %key = lt_phar_rfnd_hdr[ 1 ]-%key
                       %target   = VALUE #(
                         ( %is_draft        = <fs_phar_item>-%is_draft
                         %key-zrefund       = <fs_phar_item>-%key-zrefund
                         %key-zrfndbillno   = <fs_phar_item>-%key-zrfndbillno
                         %key-itemno        = lv_itempar
                         stdrefundno        = result-material_document
                         zpatientid         = <fs_phar_item>-zpatientid
                         amount             = <fs_phar_item>-amount
                         drug               = <fs_phar_item>-drug
                         drugdes            = <fs_phar_item>-drugdes
                         batch              = <fs_phar_item>-batch
                         expdate            = <fs_phar_item>-expdate
                         zrate              = <fs_phar_item>-zrate
                         unitfield          = <fs_phar_item>-unitfield
                         rfndqty            = <fs_phar_item>-rfndqty
                         disc               = <fs_phar_item>-disc
                         cuky               = <fs_phar_item>-cuky
                         refunddate         = system_date
                         zcreatedby         = <fs_phar_item>-zchngdby
                         zcreatedat         = <fs_phar_item>-zlastchanged
                           %control = VALUE #(
                            zrefund       = if_abap_behv=>mk-on
                            zrfndbillno   = if_abap_behv=>mk-on
                            itemno        = if_abap_behv=>mk-on
                            zpatientid    = if_abap_behv=>mk-on
                            stdrefundno   = if_abap_behv=>mk-on
                            amount        = if_abap_behv=>mk-on
                            drug          = if_abap_behv=>mk-on
                            drugdes       = if_abap_behv=>mk-on
                            batch         = if_abap_behv=>mk-on
                            expdate       = if_abap_behv=>mk-on
                            zrate         = if_abap_behv=>mk-on
                            unitfield     = if_abap_behv=>mk-on
                            rfndqty       = if_abap_behv=>mk-on
                            disc          = if_abap_behv=>mk-on
                            cuky          = if_abap_behv=>mk-on
                            refunddate    = if_abap_behv=>mk-on
                            zcreatedby    = if_abap_behv=>mk-on
                            zcreatedat    = if_abap_behv=>mk-on
                           )
                         )
                       )
                     )
                 )
                 REPORTED DATA(it_reported)
                 FAILED DATA(it_failed)
                 MAPPED DATA(it_mapped).
          ENDIF.

        ENDLOOP.
        CLEAR: lv_rfstatus, lv_itempar .
      ELSE.
        CLEAR : reported_so.
        reported_so-%msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text = lv_error ).
        APPEND reported_so TO reported-zhims_i_zphar_rfnd.
        reported_so-%msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-error
                           text = |Acknowledgement Needed.| ).
        APPEND reported_so TO reported-zhims_i_zphar_rfnd.
      ENDIF.
      MODIFY ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
      ENTITY zhims_i_zphar_rfnd UPDATE FIELDS ( ztime )
      WITH VALUE #( FOR ls_hdr  IN lt_phar_rfnd_hdr (
      %tky  = ls_hdr-%tky
      ztime = systime_local
      %control = VALUE #(
      ztime = if_abap_behv=>mk-on
      ) ) ).
    ENDLOOP.

*    DATA: lt_spr_item TYPE TABLE OF zipd_spr_item,
*          ls_spr_item TYPE zipd_spr_item.

    LOOP AT lt_phar_rfnd_item ASSIGNING FIELD-SYMBOL(<ls_rfnd_item>).
      IF  <ls_rfnd_item>-refundststus = 'PROCESSING' AND <ls_rfnd_item>-maxrfndqty = ls_item-alrdy_rfnd_qty.
        SELECT SINGLE * FROM zpharmacy_bill
        WHERE adm_id = @<ls_rfnd_item>-zpatientid
        AND zphar_bill_no = @<ls_rfnd_item>-zrfndbillno
        INTO @DATA(ls_phar_bill).

        SELECT SINGLE * FROM zphr_drug_itm
        WHERE adm_id = @<ls_rfnd_item>-zpatientid
        AND zphar_bill_no = @<ls_rfnd_item>-zrfndbillno
        AND drug_batch = @<ls_rfnd_item>-drug
        AND zsprflag = 'SPR'
        INTO @DATA(ls_phar_item).

        SELECT SINGLE * FROM zphar_indent_itm
        WHERE indno = @ls_phar_bill-indentno
        AND admid = @ls_phar_bill-adm_id
        AND molecule = @ls_phar_item-matkl
        INTO @DATA(ls_inde_item).

        SELECT SINGLE * FROM zipd_spr_item
        WHERE adm_id = @ls_phar_bill-adm_id
        AND pharbill = @<ls_rfnd_item>-zrfndbillno
        AND matnr = @ls_inde_item-smatnr
        AND zdate  = @ls_phar_bill-zeff_date
        INTO @DATA(ls_spr).

        READ ENTITIES OF zhims_i_zipd_spr
        ENTITY zhims_i_zipd_spr
        ALL FIELDS
        WITH VALUE #( (
          %key-patientid = ls_phar_bill-zpatient_id
          %key-admid     = ls_phar_bill-adm_id
          %key-zdate     = ls_phar_bill-zeff_date
          %key-sprno     = ls_spr-sprno
        ) )
        RESULT DATA(lt_spr_hdr)
        FAILED DATA(ls_failed_hdr)
        REPORTED DATA(ls_reported_hdr).

        DATA ls_spr_hdr LIKE LINE OF lt_spr_hdr.
        DATA lt_spr_item TYPE TABLE FOR UPDATE zhims_i_zipd_spr_item.

        READ ENTITIES OF zhims_i_zipd_spr
        ENTITY zhims_i_zipd_spr BY \_child
        ALL FIELDS
        WITH VALUE #( (
          %key-patientid = ls_phar_bill-zpatient_id
          %key-admid     = ls_phar_bill-adm_id
          %key-zdate     = ls_phar_bill-zeff_date
          %key-sprno     = ls_spr-sprno
        ) )
        RESULT DATA(lt_spr_item_i)
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).

*        LOOP AT lt_spr_hdr INTO ls_spr_hdr.
        LOOP AT lt_spr_item_i INTO DATA(ls_spr_item) WHERE pharbill = <ls_rfnd_item>-zrfndbillno AND matnr = ls_inde_item-smatnr.
          IF ls_spr_item-cancle IS  INITIAL.

            DATA lv_cancel TYPE zipd_spr_item-cancle VALUE 'CANCEL'.
            DATA lv_can_rem TYPE zipd_spr_item-calremarks VALUE 'Cancel for Pharmacy Refund'.
            MODIFY
           ENTITY zhims_i_zipd_spr_item
           UPDATE FIELDS ( cancle calremarks candt cancelby )
           WITH VALUE #( (
                        %tky = ls_spr_item-%tky
                        cancle         = lv_cancel
                        calremarks     = lv_can_rem
                        candt          = cl_abap_context_info=>get_system_date( )
                        cancelby       = sy-uname
                    ) )
                  FAILED DATA(ls_update_failed)
                  REPORTED DATA(ls_update_reported).


          ENDIF.
        ENDLOOP.
*        ENDLOOP.
      ENDIF.
    ENDLOOP.

*    MODIFY zipd_spr_item FROM TABLE @lt_spr_item.


  ENDMETHOD.

  METHOD get_instance_features.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    SELECT SINGLE item_no FROM zphar_rcpt_itm
    WHERE  bill_no = @<ls_keys>-zrfndbillno
    INTO  @DATA(lv_rcpt).
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
   ENTITY zhims_i_zphar_rfnd
   ALL FIELDS WITH CORRESPONDING #( keys )
   RESULT DATA(lt_phar_hdr).
    DATA(ls_phar_hdr)  = lt_phar_hdr[ 1 ].

    SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_phar_hdr-zpatientid INTO @DATA(ls_discharge).
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
       ENTITY zhims_i_zphar_rfnd_item
       ALL FIELDS
       WITH CORRESPONDING #( keys )
       RESULT DATA(lt_phar).
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARRFND'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).

    LOOP AT lt_phar INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zpharmacy_bill WHERE zphar_bill_no = @ls_custstatus-zrfndbillno
                                             AND zpatient_id = @ls_phar_hdr-uhid INTO @DATA(ls_pharbill).
      IF ls_pharbill-zcust_status = lv_ipdstat.
        lv_rcpt += 1.
      ENDIF.
      APPEND VALUE #(
        %tky = ls_custstatus-%tky
        %action-returnprocess_item = COND #( WHEN  ( ( ( ls_pharbill-med_mov_doc IS NOT INITIAL
                                                         OR ls_pharbill-so IS NOT INITIAL )
                                                         AND ls_auth-readflag = abap_true
                                                        )
                                                         OR ls_custstatus-alrdy_rfnd_qty NE ls_custstatus-maxrfndqty
                                                         OR ls_discharge IS INITIAL
                                                       )
                                                       AND lv_rcpt IS NOT INITIAL
                                                       AND ls_custstatus-maxrfndqty GT 0
                                                       AND ls_custstatus-%is_draft = if_abap_behv=>mk-off
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )
        %field-rfndqty = COND #( WHEN
                                       (
                                          ls_custstatus-alrdy_rfnd_qty EQ ls_custstatus-maxrfndqty
                                          OR ls_discharge IS NOT INITIAL
                                         )
                                        THEN if_abap_behv=>fc-f-read_only
                                        ELSE if_abap_behv=>fc-f-mandatory )
        %update = COND #( WHEN (     ls_auth-updateflag = abap_true
*                                        AND ls_custstatus-alrdy_rfnd_qty NE ls_custstatus-maxrfndqty
                                        AND ls_discharge IS INITIAL
                                         )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )
       %delete = COND #( WHEN (     ls_auth-deleteflag = abap_true
                                        AND ls_custstatus-alrdy_rfnd_qty NE ls_custstatus-maxrfndqty
                                        AND ls_discharge IS INITIAL
                                         )
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD post_msg.
    DATA: reported_so LIKE LINE OF reported-zhims_i_zphar_rfnd.
    READ ENTITIES OF zhims_i_zphar_rfnd IN LOCAL MODE
    ENTITY zhims_i_zphar_rfnd_item
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_phar_pdf).
    LOOP AT it_phar_pdf INTO DATA(ls_item).

      reported_so-%msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-information
                         text = |Click Post Button For Stock Return| ).
      APPEND reported_so TO reported-zhims_i_zphar_rfnd.
      CLEAR : reported_so.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
