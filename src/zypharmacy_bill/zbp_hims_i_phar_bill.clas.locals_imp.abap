CLASS lhc_zhims_i_ipd_phar_drug DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_phar_drug RESULT result.

    METHODS createbillhead FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_phar_drug~createbillhead.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_phar_drug RESULT result.

    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_phar_drug~calculatenetamt.

    METHODS checkdrugqty FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_phar_drug~checkdrugqty.

    METHODS netamtchild FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_phar_drug~netamtchild.

    METHODS phar_bill_print FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_phar_drug~phar_bill_print.

    METHODS quantity FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_phar_drug~quantity.
    METHODS cancelipd FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_phar_drug~cancelipd RESULT result.
    METHODS setstlocation FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_phar_drug~setstlocation.

ENDCLASS.

CLASS lhc_zhims_i_ipd_phar_drug IMPLEMENTATION.
  METHOD createbillhead.
    DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar)
    ENTITY zhims_i_ipd_phar_drug ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar_item).
    LOOP AT lt_phar_item INTO DATA(ls_phar_item).

      DATA(lv_admid) = lt_phar[ 1 ]-zipdpatientid.

      DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
            lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
            ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @lv_admid INTO @DATA(ls_billhdr).
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = 'ZPHAR'  INTO @DATA(ls_spr_billhead).
      SELECT SINGLE * FROM zbill_head_item
       WHERE bill_head = @ls_spr_billhead-billhead
       AND bill_subhead = @ls_spr_billhead-subbillhead
       AND patient_id = @ls_billhdr-patient_id

       AND ipd_bill = @ls_billhdr-ipd_bill
      INTO @DATA(ls_bill_head_item).

      ls_bill_head-patient_id = ls_phar_item-zpatientid.
      ls_bill_head-ipd_bill = ls_billhdr-ipd_bill.
      ls_bill_head-itm_no = ls_bill_head_item-itm_no.
      ls_bill_head-bill_head = ls_bill_head_item-bill_head.
      ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead    .
      ls_bill_head-amount = ls_bill_head_item-amount + ls_phar_item-znetamt.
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
  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_ipd_phar_drug
    ALL  FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_drug).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
     ENTITY zhims_i_phar_bill
     ALL  FIELDS
     WITH CORRESPONDING #( keys )
     RESULT DATA(lt_bill).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARMABILL'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).

    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    LOOP AT lt_bill INTO DATA(ls_bill).
      SELECT SINGLE * FROM zpharmacy_bill
       WHERE zpatient_id = @ls_bill-zpatientid
       AND zphar_bill_no = @ls_bill-zpharbillno
       AND adm_id = @ls_bill-admid
       AND stlocation = @ls_bill-stlocation INTO @DATA(pat_db).

      LOOP AT lt_drug INTO DATA(ls_drug).
        APPEND VALUE #(
          %tky = ls_drug-%tky



          %field-drugdes = COND #( WHEN ls_drug-moleculedes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-mandatory
                                         ELSE if_abap_behv=>fc-f-read_only )
          %field-batch = COND #( WHEN ls_drug-drugdes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
          %field-expdt = COND #( WHEN ls_drug-drugdes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
          %field-zrate = COND #( WHEN ls_drug-drugdes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
          %field-zdiscper = COND #( WHEN ls_auth-discountflag = abap_false
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )

           %update = COND #( WHEN (     ls_auth-updateflag = abap_true
                                        AND ls_bill-medmovdoc IS INITIAL
                                        AND  ls_bill-so IS INITIAL )

                                        OR  pat_db IS INITIAL

                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )

           %delete = COND #( WHEN (     ls_auth-deleteflag = abap_true
                                        AND ls_bill-medmovdoc IS INITIAL
                                        AND  ls_bill-so IS INITIAL )

                                        OR  pat_db IS INITIAL
                                        THEN if_abap_behv=>fc-o-disabled
                                        ELSE if_abap_behv=>fc-o-enabled )

        %action-cancelipd  = COND #( WHEN ls_drug-cancel_rsn IS INITIAL
                                          AND ls_bill-medmovdoc IS INITIAL
                                          AND ls_drug-%is_draft = if_abap_behv=>mk-off
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )

                    ) TO result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD calculatenetamt.
    DATA : it_pharbill TYPE STANDARD TABLE OF zhims_i_phar_bill WITH UNIQUE SORTED KEY key COMPONENTS zpatientid zpharbillno admid.
    it_pharbill = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING zpatientid = zpatientid zpharbillno = zpharbillno admid = admid ).

    MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
   ENTITY zhims_i_phar_bill
   EXECUTE recalcnetamt
   FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD checkdrugqty.
    DATA report_error LIKE LINE OF reported-zhims_i_phar_drug_itm.
*    DATA failed_error LIKE LINE OF failed-zhims_i_phar_bill.
    DATA lv_exqty TYPE i.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar)
      ENTITY zhims_i_phar_drug_itm ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar_item).

    LOOP AT lt_phar_item INTO DATA(ls_phar_item)  .
      IF ls_phar_item-batch IS NOT INITIAL.
        DATA error_name TYPE sxco_ad_object_name.
        SELECT SINGLE * FROM zvh_phar_drug WHERE material = @ls_phar_item-drugbatch
                                             AND  batch = @ls_phar_item-batch
                                             AND storagelocation = @ls_phar_item-stlocation
                                             INTO @DATA(lv_stoc).
        LOOP AT lt_phar_item INTO DATA(ls_phar_item1) WHERE batch = ls_phar_item-batch
                                                      AND drugdes = ls_phar_item-drugdes .
          DATA lv_net_qty TYPE i.
          lv_net_qty += ls_phar_item1-zqty.

        ENDLOOP.
        IF lv_net_qty GT lv_stoc-qty.
          error_name =  'Quantity'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | exceeded stock quantity | ).
          APPEND report_error  TO reported-zhims_i_phar_drug_itm.
          CLEAR lv_net_qty.
        ENDIF.
        CLEAR lv_net_qty.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD netamtchild.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2.

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
  ENTITY zhims_i_phar_bill BY \_drugitemipd
  FIELDS ( zrate zqty zdiscper  znetamt zdiscamt cukyfield )
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_drugs2).


    LOOP AT it_drugs2 INTO DATA(ls_item).
      SELECT SINGLE * FROM zipd_adm
      WHERE adm_id = @ls_item-admid
      AND patient_id = @ls_item-zpatientid INTO @DATA(ipd_adm).
*      SELECT SINGLE * FROM zbillhead_disc
*      WHERE billhead = 'PHARMACY'
*      AND payer = @ipd_adm-payer
*      AND payeruhid = @ipd_adm-payerid INTO @DATA(ls_billhead_dis).
*      IF ls_item-zdiscper IS INITIAL.
*        ls_item-zdiscper = ls_billhead_dis-discount.
*      ENDIF.
      IF ls_item-zqty IS NOT INITIAL.
        lv_total_amt = ( ls_item-zrate * ls_item-zqty ) .
      ELSE.
        lv_total_amt = 0.
      ENDIF.
      ls_item-zdiscamt = ( lv_total_amt * ( ls_item-zdiscper / 100 ) ).
      ls_item-znetamt = lv_total_amt - ls_item-zdiscamt.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_phar_drug
         UPDATE FIELDS ( zdiscper znetamt zdiscamt )
         WITH VALUE #( ( %key      = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         zdiscper  = ls_item-zdiscper
                         zdiscamt  = ls_item-zdiscamt
                         znetamt   = ls_item-znetamt
                     %control = VALUE #(
                     zdiscper   = if_abap_behv=>mk-on
                     znetamt    = if_abap_behv=>mk-on
                     zdiscamt   = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD phar_bill_print.
  ENDMETHOD.

  METHOD quantity.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_phar_drug.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_phar_drug.
    DATA it_phar_item TYPE STANDARD TABLE OF zhims_i_ipd_phar_drug .

    DATA lv_exqty TYPE i.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar)
      ENTITY zhims_i_ipd_phar_drug ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar_item).

    MOVE-CORRESPONDING lt_phar_item TO it_phar_item.

    LOOP AT lt_phar_item INTO DATA(ls_phar_item)  .
      IF ls_phar_item-drugdes IS NOT INITIAL.
        DATA error_name TYPE sxco_ad_object_name.
        SELECT SINGLE * FROM zvh_phar_drug WHERE material = @ls_phar_item-drugbatch
                                             AND  batch = @ls_phar_item-batch
                                             AND storagelocation = @ls_phar_item-stlocation
                                             INTO @DATA(lv_stoc).
        LOOP AT lt_phar_item INTO DATA(ls_phar_item1) WHERE batch = ls_phar_item-batch
              AND drugdes = ls_phar_item-drugdes .
          DATA lv_net_qty TYPE i.
          lv_net_qty += ls_phar_item1-zqty.



        ENDLOOP.
        IF lv_net_qty GT lv_stoc-qty.
          error_name =  'Quantity'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = ls_phar_item1-drugdes ).

          APPEND report_error  TO reported-zhims_i_ipd_phar_drug.
          CLEAR: report_error.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | exceeded { ls_phar_item1-batch  } stock quantity | ).

          APPEND report_error  TO reported-zhims_i_ipd_phar_drug.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_phar_drug.
          CLEAR: failed_error.
          CLEAR: lv_net_qty.
        ENDIF.

        IF ls_phar_item-zqty IS INITIAL.
          error_name =  'Quantity'.
          error_label = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       =  ls_phar_item-drugdes  ).

          APPEND report_error  TO reported-zhims_i_ipd_phar_drug.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | Quantity is initial | ).

          APPEND report_error  TO reported-zhims_i_ipd_phar_drug.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_phar_drug.
          CLEAR: failed_error.
        ENDIF.
        SORT it_phar_item BY drugbatch.
        LOOP AT it_phar_item INTO DATA(ls_pharitem) WHERE drugbatch = ls_phar_item-drugbatch AND batch = ls_phar_item-batch.
          DATA lv_count TYPE i.
          lv_count += 1.
          IF lv_count = 2.
            error_label = CONV string( '' ).
            failed_error-%key = ls_phar_item-%key.
            TRY.
                error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
              CATCH cx_root.
                error_label = error_name.
            ENDTRY.
            report_error-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-error
                                                         text       = | Duplicate { ls_pharitem-drugdes } Entry | ).

            APPEND report_error  TO reported-zhims_i_ipd_phar_drug.
            CLEAR: report_error.
            APPEND failed_error TO failed-zhims_i_ipd_phar_drug.
            CLEAR: failed_error.
          ENDIF.
        ENDLOOP.
        CLEAR : lv_count.
      ENDIF.
      CLEAR: lv_net_qty.

    ENDLOOP.

  ENDMETHOD.

  METHOD cancelipd.

    DATA: cancel TYPE zhims_i_ipd_phar_drug-cancel.
    DATA : cancel_rsn TYPE zhims_i_ipd_phar_drug-cancel_rsn.
    DATA : remarks TYPE zhims_i_ipd_phar_drug-remarks.

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY  zhims_i_phar_bill
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(it_phr_hdr).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY  zhims_i_ipd_phar_drug
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_opddrug).
    DATA(lt_keys) = keys.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(valid_date).
    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    LOOP AT lt_keys INTO DATA(wa_opdkeys).
      cancel = 'CANCEL'.
      cancel_rsn = wa_opdkeys-%param-cancel_reson.
      remarks = wa_opdkeys-%param-remarks.

      MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_phar_drug
         UPDATE FIELDS ( cancel cancel_rsn remarks candt cancelby )
         WITH VALUE #( FOR ls_item IN it_opddrug (
                         %key = wa_opdkeys-%key
                         %is_draft = wa_opdkeys-%is_draft
                         cancel = cancel
                         cancel_rsn   = cancel_rsn
                         remarks   = remarks
                         candt     = valid_date
                         cancelby  = username
                     %control = VALUE #(

                    cancel   = if_abap_behv=>mk-on
                    cancel_rsn   = if_abap_behv=>mk-on
                    remarks   = if_abap_behv=>mk-on
                    candt     = if_abap_behv=>mk-on
                    cancelby  = if_abap_behv=>mk-on

                   ) ) ) .

    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    EXECUTE recancelnetamt
    FROM CORRESPONDING #( keys ).

    """"""""""""""""""""""""""""""""""""""""""""""""""Modify IPD Service on 08.04.26 by Sudipta"""""""""""""""""""""""""""""""""""""""""""""""""""
    LOOP AT it_phr_hdr INTO DATA(ls_phr_hdr).
      LOOP AT it_opddrug INTO DATA(ls_ipd_drug).
        IF ls_ipd_drug-zsprflag IS NOT INITIAL.

          SELECT SINGLE * FROM zphar_indent_itm
          WHERE indno = @ls_phr_hdr-indentno
          AND admid = @ls_ipd_drug-admid
          AND molecule = @ls_ipd_drug-moleculedes
          INTO @DATA(ls_inde_item).

          SELECT SINGLE * FROM zipd_spr_item
          WHERE adm_id = @ls_ipd_drug-admid
          AND pharbill = @ls_ipd_drug-zpharbillno
          AND matnr = @ls_inde_item-smatnr
          AND zdate  = @ls_phr_hdr-zeffdate
          INTO @DATA(ls_spr).

          READ ENTITIES OF zhims_i_zipd_spr
        ENTITY zhims_i_zipd_spr BY \_child
        ALL FIELDS
        WITH VALUE #( (
          %key-patientid = ls_phr_hdr-zpatientid
          %key-admid     = ls_phr_hdr-admid
          %key-zdate     = ls_phr_hdr-zeffdate
          %key-sprno     = ls_spr-sprno
        ) )
        RESULT DATA(lt_spr_item_i)
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).

          LOOP AT lt_spr_item_i INTO DATA(ls_spr_item) WHERE pharbill = ls_ipd_drug-zpharbillno AND matnr = ls_inde_item-smatnr.
            IF ls_spr_item-cancle IS  INITIAL.

              DATA lv_cancel TYPE zipd_spr_item-cancle VALUE 'CANCEL'.
              DATA lv_can_rem TYPE zipd_spr_item-calremarks VALUE 'Cancel Pharmacy Medicine'.
              MODIFY "ENTITIES OF zhims_i_zipd_spr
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

        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD setstlocation.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitemipd
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_drugs2).
    DATA(quan) = 'EA'.
    LOOP AT it_drugs2 INTO DATA(ls_item).
      IF  ls_item-quanfield = '0'.
        MODIFY ENTITY IN LOCAL MODE zhims_i_ipd_phar_drug
                 UPDATE FIELDS ( quanfield )
                 WITH VALUE #( ( %key = ls_item-%key
                                 %is_draft = ls_item-%is_draft
                                 quanfield = quan
                             %control = VALUE #(
                            quanfield    = if_abap_behv=>mk-on

                           ) ) ) .
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.



CLASS lsc_zhims_i_phar_bill DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.



**********************************************************************

ENDCLASS.

CLASS lsc_zhims_i_phar_bill IMPLEMENTATION.

  METHOD save_modified.
    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: lt_bill_head_item TYPE TABLE OF zbill_head_item.
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen( ).
    DATA : lt_phar_hdr_crt TYPE STANDARD TABLE OF zpharmacy_bill,
           lt_phar_hdr_old TYPE STANDARD TABLE OF zpharmacy_bill,
           lt_phar_hdr_new TYPE STANDARD TABLE OF zpharmacy_bill,
           ls_phar_hdr_crt TYPE  zpharmacy_bill,
           lt_phar_hdr_upd TYPE STANDARD TABLE OF zpharmacy_bill.
    DATA : lt_phar_item_crt TYPE STANDARD TABLE OF zphr_drug_itm,
           lt_phar_item_old TYPE STANDARD TABLE OF zphr_drug_itm,
           lt_phar_item_new TYPE STANDARD TABLE OF zphr_drug_itm,
           ls_phar_item_crt TYPE zphr_drug_itm,
           lt_phar_item_upd TYPE STANDARD TABLE OF zphr_drug_itm.
    DATA: lt_phar_rcpt_crt TYPE STANDARD TABLE OF zphar_rcpt_bill,
          ls_phar_rcpt_crt TYPE zphar_rcpt_bill,
          lt_phar_rcpt_upd TYPE STANDARD TABLE OF zphar_rcpt_bill.
    DATA: lv_identifier TYPE char03.
    DATA: ls_item_crt       LIKE LINE OF create-zhims_i_ipd_phar_drug,
          ls_item_popharma  TYPE zpobh_pharma,
          ls_item_patpharma TYPE zpatbh_pharma,
          lt_item_popharma  TYPE STANDARD TABLE OF zpobh_pharma,
          lt_item_patpharma TYPE STANDARD TABLE OF zpatbh_pharma.
    DATA : lt_rfnd_item_new TYPE STANDARD TABLE OF zphar_rfnd_item,
           lt_rfnd_hdr_new  TYPE STANDARD TABLE OF zphar_rfnd.
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    IF create-zhims_i_phar_bill IS NOT INITIAL
    .
*      lt_phar_hdr_crt  = CORRESPONDING #( create-zhims_i_phar_bill ).
      LOOP AT create-zhims_i_phar_bill INTO DATA(ls_hdr_crt).
        ls_phar_hdr_crt-adm_id            = ls_hdr_crt-admid.
        ls_phar_hdr_crt-zipd_patient_id   = ls_hdr_crt-zipdpatientid.
        ls_phar_hdr_crt-zopd_patient_id   = ls_hdr_crt-zopdpatientid.
        ls_phar_hdr_crt-zreg_patient_id   = ls_hdr_crt-zregpatientid.
        ls_phar_hdr_crt-zext_cust         = ls_hdr_crt-zextcust.
        ls_phar_hdr_crt-pat_name          = ls_hdr_crt-patname.
        ls_phar_hdr_crt-zphar_bill_no     = ls_hdr_crt-zpharbillno.
        ls_phar_hdr_crt-zpatient_id       = ls_hdr_crt-zpatientid.
        ls_phar_hdr_crt-cuky_field        = ls_hdr_crt-cukyfield.
        ls_phar_hdr_crt-znet_amt          = ls_hdr_crt-znetamt.
        ls_phar_hdr_crt-zeff_date         = ls_hdr_crt-zeffdate.
        ls_phar_hdr_crt-zdate             = ls_hdr_crt-zdate.
        ls_phar_hdr_crt-payername         = ls_hdr_crt-payername.
        ls_phar_hdr_crt-zeff_time         =    ls_hdr_crt-zefftime.
        ls_phar_hdr_crt-zprv_bill_no      =   ls_hdr_crt-zprvbillno .
        ls_phar_hdr_crt-zprv_bill_desc    =   ls_hdr_crt-zprvbilldesc   .
        ls_phar_hdr_crt-zcust_status      =   ls_hdr_crt-zcuststatus     .
        ls_phar_hdr_crt-customer_status   =   ls_hdr_crt-customer_status .
        ls_phar_hdr_crt-zipd_patient_id   =   ls_hdr_crt-zipdpatientid  .
        ls_phar_hdr_crt-zref_dr           =   ls_hdr_crt-zrefdr          .
        ls_phar_hdr_crt-zhosp_dr          =   ls_hdr_crt-zhospdr         .
        ls_phar_hdr_crt-zbill_setlmnt     =   ls_hdr_crt-zbillsetlmnt    .
        ls_phar_hdr_crt-zbased_on         =   ls_hdr_crt-zbasedon        .
        ls_phar_hdr_crt-zmanual_bill_no   =   ls_hdr_crt-zmanualbillno  .
        ls_phar_hdr_crt-cuky_field        =   ls_hdr_crt-cukyfield       .
        ls_phar_hdr_crt-zgross_amt        =   ls_hdr_crt-zgrossamt       .
        ls_phar_hdr_crt-zdisc_amt         =   ls_hdr_crt-zdiscamt        .
        ls_phar_hdr_crt-znet_amt          =   ls_hdr_crt-znetamt         .
        ls_phar_hdr_crt-zdue_amt          =   ls_hdr_crt-zdueamt         .
        ls_phar_hdr_crt-zrcpt_amt         =   ls_hdr_crt-zrcptamt        .
        ls_phar_hdr_crt-zcreatedby        =   ls_hdr_crt-zcreatedby       .
        ls_phar_hdr_crt-zcreatedat        =   ls_hdr_crt-zcreatedat       .
        ls_phar_hdr_crt-zchngdby          =   ls_hdr_crt-zchangedby         .
        ls_phar_hdr_crt-zlcllastchanged   =   ls_hdr_crt-zlcllastchanged  .
        ls_phar_hdr_crt-zlastchanged      =   ls_hdr_crt-zlastchanged     .
        lv_identifier = 'CRT'.

        APPEND ls_phar_hdr_crt TO lt_phar_hdr_crt.
        CLEAR: ls_phar_hdr_crt.
      ENDLOOP.
    ENDIF.

*    IF create-zhims_i_ipd_phar_drug IS NOT INITIAL.
*      LOOP AT create-zhims_i_ipd_phar_drug INTO ls_item_crt.
*
*      ENDLOOP.
*    ENDIF.
    IF update-zhims_i_phar_bill IS NOT INITIAL.
*      lt_phar_hdr_crt  = CORRESPONDING #( create-zhims_i_phar_bill ).
      LOOP AT update-zhims_i_phar_bill INTO DATA(ls_hdr_upd).
        ls_phar_hdr_crt-adm_id            = ls_hdr_upd-admid.
        ls_phar_hdr_crt-zipd_patient_id   = ls_hdr_upd-zipdpatientid.
        ls_phar_hdr_crt-zpatient_id       = ls_hdr_upd-zpatientid.
        ls_phar_hdr_crt-zext_cust         = ls_hdr_upd-zextcust.
        ls_phar_hdr_crt-pat_name          = ls_hdr_upd-patname.
        ls_phar_hdr_crt-cuky_field        = ls_hdr_upd-cukyfield.
        ls_phar_hdr_crt-zphar_bill_no     = ls_hdr_upd-zpharbillno.
        ls_phar_hdr_crt-znet_amt          = ls_hdr_upd-znetamt.
        ls_phar_hdr_crt-zeff_date         = ls_hdr_upd-zeffdate.
        ls_phar_hdr_crt-zdate             = ls_hdr_upd-zdate.
        ls_phar_hdr_crt-zeff_time         = ls_hdr_upd-zefftime.
        ls_phar_hdr_crt-payername         = ls_hdr_upd-payername.
        ls_phar_hdr_crt-zprv_bill_no      = ls_hdr_upd-zprvbillno .
        ls_phar_hdr_crt-zprv_bill_desc    = ls_hdr_upd-zprvbilldesc   .
        ls_phar_hdr_crt-zcust_status      = ls_hdr_upd-zcuststatus     .
        ls_phar_hdr_crt-customer_status   = ls_hdr_upd-customer_status .
        ls_phar_hdr_crt-zipd_patient_id   = ls_hdr_upd-zipdpatientid  .
        ls_phar_hdr_crt-zref_dr           = ls_hdr_upd-zrefdr          .
        ls_phar_hdr_crt-zhosp_dr          = ls_hdr_upd-zhospdr         .
        ls_phar_hdr_crt-zbill_setlmnt     = ls_hdr_upd-zbillsetlmnt    .
        ls_phar_hdr_crt-zbased_on         = ls_hdr_upd-zbasedon        .
        ls_phar_hdr_crt-zmanual_bill_no   = ls_hdr_upd-zmanualbillno  .
        ls_phar_hdr_crt-cuky_field        = ls_hdr_upd-cukyfield       .
        ls_phar_hdr_crt-zgross_amt        = ls_hdr_upd-zgrossamt       .
        ls_phar_hdr_crt-zdisc_amt         = ls_hdr_upd-zdiscamt        .
        ls_phar_hdr_crt-znet_amt          = ls_hdr_upd-znetamt         .
        ls_phar_hdr_crt-zdue_amt          = ls_hdr_upd-zdueamt         .
        ls_phar_hdr_crt-zrcpt_amt         = ls_hdr_upd-zrcptamt        .
*        ls_phar_hdr_crt-rcpt_attachment   = ls_hdr_upd-rcpt_attachment.
*        ls_phar_hdr_crt-rcpt_filename     = ls_hdr_upd-rcpt_filename.
*        ls_phar_hdr_crt-rcpt_mtype        = ls_hdr_upd-rcpt_mtype.
        ls_phar_hdr_crt-zcreatedby        = ls_hdr_upd-zcreatedby       .
        ls_phar_hdr_crt-zcreatedat        = ls_hdr_upd-zcreatedat       .
        ls_phar_hdr_crt-zchngdby          = ls_hdr_upd-zchangedby         .
        ls_phar_hdr_crt-zlcllastchanged   = ls_hdr_upd-zlcllastchanged  .
        ls_phar_hdr_crt-zlastchanged      = ls_hdr_upd-zlastchanged     .
        lv_identifier = 'UPD'.
        APPEND ls_phar_hdr_crt TO lt_phar_hdr_crt.
        CLEAR: ls_phar_hdr_crt.
      ENDLOOP.
    ENDIF.
    IF update-zhims_i_ipd_phar_drug IS NOT INITIAL.
      LOOP AT update-zhims_i_ipd_phar_drug INTO DATA(ls_item_upd).
        ls_phar_item_crt-zpatient_id      = ls_item_upd-zpatientid      .
        ls_phar_item_crt-zphar_bill_no    = ls_item_upd-zpharbillno     .
        ls_phar_item_crt-adm_id           = ls_item_upd-admid           .
        ls_phar_item_crt-itm_no           = ls_item_upd-itmno           .
        ls_phar_item_crt-stlocation       = ls_item_upd-stlocation      .
        ls_phar_item_crt-matkl            = ls_item_upd-moleculedes   .
        ls_phar_item_crt-drug_batch       = ls_item_upd-drugbatch       .
        ls_phar_item_crt-drug_des         = ls_item_upd-drugdes         .
        ls_phar_item_crt-batch            = ls_item_upd-batch           .
        ls_phar_item_crt-exp_dt           = ls_item_upd-expdt           .
*         ls_phar_item_crt-cuky_field      = ls_itemupdrt-CukyField       .
        ls_phar_item_crt-quan_field       = ls_item_upd-quanfield       .
        ls_phar_item_crt-zrate            = ls_item_upd-zrate           .
        ls_phar_item_crt-zqty             = ls_item_upd-zqty            .
        ls_phar_item_crt-zdisc_per        = ls_item_upd-zdiscper        .
        ls_phar_item_crt-zdisc_amt        = ls_item_upd-zdiscamt        .
        ls_phar_item_crt-znet_amt         = ls_item_upd-znetamt         .
        ls_phar_item_crt-cancel           = ls_item_upd-cancel          .
        ls_phar_item_crt-cancel_rsn       = ls_item_upd-cancel_rsn      .
        ls_phar_item_crt-zcreatedby       = ls_item_upd-zcreatedby      .
        ls_phar_item_crt-zcreatedat       = ls_item_upd-zcreatedat      .
        ls_phar_item_crt-zchngdby         = ls_item_upd-zchangedby      .
        ls_phar_item_crt-zchngdat         = ls_item_upd-zchngdat        .
        ls_phar_item_crt-zlcllastchanged  = ls_item_upd-zlcllastchanged .
        ls_phar_item_crt-zlastchanged     = ls_item_upd-zlastchanged    .
        APPEND ls_phar_item_crt TO lt_phar_item_crt.
      ENDLOOP.
      CLEAR : ls_phar_item_crt.
    ENDIF.
    IF update-zhims_i_phar_drug_itm IS NOT INITIAL.
      LOOP AT update-zhims_i_phar_drug_itm INTO DATA(ls_item_upd1).
        ls_phar_item_crt-zpatient_id      = ls_item_upd1-zpatientid      .
        ls_phar_item_crt-zphar_bill_no    = ls_item_upd1-zpharbillno     .
        ls_phar_item_crt-adm_id           = ls_item_upd1-admid           .
        ls_phar_item_crt-itm_no           = ls_item_upd1-itmno           .
        ls_phar_item_crt-stlocation       = ls_item_upd1-stlocation      .
*        ls_phar_item_crt-matkl            = ls_item_upd1-moleculedes   .
        ls_phar_item_crt-drug_batch       = ls_item_upd1-drugbatch       .
        ls_phar_item_crt-drug_des         = ls_item_upd1-drugdes         .
        ls_phar_item_crt-batch            = ls_item_upd1-batch           .
        ls_phar_item_crt-exp_dt           = ls_item_upd1-expdt           .
*         ls_phar_item_crt-cuky_field      = ls_itemupd1rt-CukyField       .
        ls_phar_item_crt-quan_field       = ls_item_upd1-quanfield       .
        ls_phar_item_crt-zrate            = ls_item_upd1-zrate           .
        ls_phar_item_crt-zqty             = ls_item_upd1-zqty            .
        ls_phar_item_crt-zdisc_per        = ls_item_upd1-zdiscper        .
        ls_phar_item_crt-zdisc_amt        = ls_item_upd1-zdiscamt        .
        ls_phar_item_crt-znet_amt         = ls_item_upd1-znetamt         .
        ls_phar_item_crt-cancel_rsn       = ls_item_upd1-cancel_rsn      .
        ls_phar_item_crt-cancel           = ls_item_upd1-cancel          .
        ls_phar_item_crt-returned         = ls_item_upd1-returned.
        ls_phar_item_crt-zcreatedby       = ls_item_upd1-zcreatedby      .
        ls_phar_item_crt-zcreatedat       = ls_item_upd1-zcreatedat      .
        ls_phar_item_crt-zchngdby         = ls_item_upd1-zchangedby      .
        ls_phar_item_crt-zchngdat         = ls_item_upd1-zchngdat        .
        ls_phar_item_crt-zlcllastchanged  = ls_item_upd1-zlcllastchanged .
        ls_phar_item_crt-zlastchanged     = ls_item_upd1-zlastchanged    .
        APPEND ls_phar_item_crt TO lt_phar_item_crt.
      ENDLOOP.
      CLEAR : ls_phar_item_crt.
    ENDIF.
    IF create-zhims_i_ipd_phar_drug IS NOT INITIAL.
      CLEAR : ls_phar_item_crt.
      LOOP AT create-zhims_i_ipd_phar_drug INTO ls_item_crt.

        ls_phar_item_crt-zpatient_id      = ls_item_crt-zpatientid      .
        ls_phar_item_crt-zphar_bill_no    = ls_item_crt-zpharbillno     .
        ls_phar_item_crt-adm_id           = ls_item_crt-admid           .
        ls_phar_item_crt-itm_no           = ls_item_crt-itmno           .
        ls_phar_item_crt-stlocation       = ls_item_crt-stlocation      .
        ls_phar_item_crt-matkl            = ls_item_crt-moleculedes     .
        ls_phar_item_crt-drug_batch       = ls_item_crt-drugbatch       .
        ls_phar_item_crt-drug_des         = ls_item_crt-drugdes         .
        ls_phar_item_crt-batch            = ls_item_crt-batch           .
        ls_phar_item_crt-exp_dt           = ls_item_crt-expdt           .
*         ls_phar_item_crt-cuky_field      = ls_item-_crt-CukyField       .
        ls_phar_item_crt-quan_field       = ls_item_crt-quanfield       .
        ls_phar_item_crt-zrate            = ls_item_crt-zrate           .
        ls_phar_item_crt-zqty             = ls_item_crt-zqty            .
        ls_phar_item_crt-zdisc_per        = ls_item_crt-zdiscper        .
        ls_phar_item_crt-zdisc_amt        = ls_item_crt-zdiscamt        .
        ls_phar_item_crt-znet_amt         = ls_item_crt-znetamt         .
        ls_phar_item_crt-cancel           = ls_item_crt-cancel          .
        ls_phar_item_crt-cancel_rsn       = ls_item_crt-cancel_rsn      .
        ls_phar_item_crt-zcreatedby       = ls_item_crt-zcreatedby      .
        ls_phar_item_crt-zcreatedat       = ls_item_crt-zcreatedat      .
        ls_phar_item_crt-zchngdby         = ls_item_crt-zchangedby      .
        ls_phar_item_crt-zchngdat         = ls_item_crt-zchngdat        .
        ls_phar_item_crt-zlcllastchanged  = ls_item_crt-zlcllastchanged .
        ls_phar_item_crt-zlastchanged     = ls_item_crt-zlastchanged    .
        APPEND ls_phar_item_crt TO lt_phar_item_crt.
      ENDLOOP.
    ENDIF.
    IF create-zhims_i_phar_drug_itm IS NOT INITIAL.
      CLEAR : ls_phar_item_crt.
      LOOP AT create-zhims_i_phar_drug_itm INTO DATA(ls_item_crt1).

        ls_phar_item_crt-zpatient_id      = ls_item_crt1-zpatientid      .
        ls_phar_item_crt-zphar_bill_no    = ls_item_crt1-zpharbillno     .
        ls_phar_item_crt-adm_id           = ls_item_crt1-admid           .
        ls_phar_item_crt-itm_no           = ls_item_crt1-itmno           .
        ls_phar_item_crt-stlocation       = ls_item_crt1-stlocation      .
*     ls_phar_item_crt-matkl            = ls_item_crt1-moleculedes     .
        ls_phar_item_crt-drug_batch       = ls_item_crt1-drugbatch       .
        ls_phar_item_crt-drug_des         = ls_item_crt1-drugdes         .
        ls_phar_item_crt-batch            = ls_item_crt1-batch           .
        ls_phar_item_crt-exp_dt           = ls_item_crt1-expdt           .
*       ls_phar_item_crt-cuky_field      = ls_item-_1crt-CukyField
        ls_phar_item_crt-quan_field       = ls_item_crt1-quanfield       .
        ls_phar_item_crt-zrate            = ls_item_crt1-zrate           .
        ls_phar_item_crt-zqty             = ls_item_crt1-zqty            .
        ls_phar_item_crt-zdisc_per        = ls_item_crt1-zdiscper        .
        ls_phar_item_crt-zdisc_amt        = ls_item_crt1-zdiscamt        .
        ls_phar_item_crt-znet_amt         = ls_item_crt1-znetamt         .
        ls_phar_item_crt-cancel_rsn       = ls_item_crt1-cancel_rsn       .
        ls_phar_item_crt-cancel           = ls_item_crt1-cancel          .
        ls_phar_item_crt-returned         = ls_item_crt1-returned.
        ls_phar_item_crt-zcreatedby       = ls_item_crt1-zcreatedby      .
        ls_phar_item_crt-zcreatedat       = ls_item_crt1-zcreatedat      .
        ls_phar_item_crt-zchngdby         = ls_item_crt1-zchangedby      .
        ls_phar_item_crt-zchngdat         = ls_item_crt1-zchngdat        .
        ls_phar_item_crt-zlcllastchanged  = ls_item_crt1-zlcllastchanged .
        ls_phar_item_crt-zlastchanged     = ls_item_crt1-zlastchanged    .
        APPEND ls_phar_item_crt TO lt_phar_item_crt.
      ENDLOOP.
    ENDIF.
    IF lt_phar_hdr_crt IS NOT INITIAL.


      ls_phar_hdr_crt = lt_phar_hdr_crt[ 1 ].
      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
      WHERE
      patient_id = @ls_phar_hdr_crt-zpatient_id
      AND adm_id = @ls_phar_hdr_crt-zipd_patient_id
      INTO @DATA(lv_billno).



      SELECT SINGLE * FROM zipd_adm " Whole admission work area
      WHERE adm_id = @ls_phar_hdr_crt-zipd_patient_id
      AND patient_id = @ls_phar_hdr_crt-zpatient_id
      INTO @DATA(ls_admission).
      SELECT SINGLE * FROM zipd_discharge " Whole Discharge work area
      WHERE zadmissionid = @ls_phar_hdr_crt-zipd_patient_id
      AND zpatientid = @ls_phar_hdr_crt-zpatient_id
      INTO @DATA(ls_discharge).

*      DATA admitted_days TYPE i.

      TRY.
          DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(today).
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

*     Fetching pharmacy and dates Without Ipd Adm Package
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


      DATA ls_incl_dates LIKE LINE OF lt_dates.
*      check lt_excl_dates is not initial.
      IF lt_dates IS INITIAL.
        IF low_date = high_date AND lv_adm_dt = lv_end_dt AND low_date = lv_adm_dt.
          APPEND low_date TO lt_dates.
        ENDIF.
      ENDIF.
      DATA : lt_ipd_table_dump TYPE TABLE OF zipd_table_dump,
             ls_ipd_table_dump TYPE zipd_table_dump.
      DATA: lt_pobh_pharma TYPE TABLE OF zpobh_pharma,
            ls_pobh_pharma TYPE zpobh_pharma.
      LOOP AT lt_dates INTO ls_incl_dates.
        LOOP AT lt_phar_hdr_crt INTO DATA(ls_phar_hdr) WHERE zeff_date = ls_incl_dates.
*     Creating BillHead Excl. IPD Package if Exists
          lo_billhead->create_bill_head(
          EXPORTING
          iv_adm_id = ls_phar_hdr-zipd_patient_id " ls_spr_item-adm_id
          iv_amount = ls_phar_hdr-znet_amt
          iv_billhead  = 'PHARMACY'
          iv_subbillhead  = 'PHARMACY'
          IMPORTING
            es_bill_head_item = ls_bill_head_item
           ).
          IF ls_admission-adm_id IS NOT INITIAL.
            ls_ipd_table_dump-admid         = ls_admission-adm_id.
            ls_ipd_table_dump-patientid     = ls_admission-patient_id.
            ls_ipd_table_dump-extrakey      = ls_phar_hdr-zphar_bill_no.
            ls_ipd_table_dump-currentdate   = ls_phar_hdr-zeff_date .
            ls_ipd_table_dump-admissiondate = ls_admission-eff_date.

            ls_ipd_table_dump-billhead = 'PHARMACY'.
            ls_ipd_table_dump-subbillhead = 'PHARMACY'.
            ls_ipd_table_dump-payer = ls_admission-payer_cat.
            ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
            ls_ipd_table_dump-payername = ls_admission-payer.
            ls_ipd_table_dump-rate = ls_phar_hdr-znet_amt.
* ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
            APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
            CLEAR : ls_ipd_table_dump.
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            " Service Request for Posting Bill
            """"""""""""""""""""""""""""""""""""""""""""""""""""""""
            "key
*            ls_pobh_pharma-patientid      = ls_phar_hdr-zpatient_id.
*            ls_pobh_pharma-ipdbill        = ''.
*            ls_pobh_pharma-itmno          = 1.
*            ls_pobh_pharma-currentdate    = ls_phar_hdr-zdate.
**            ls_pobh_pharma-matnr          = ls_phar_hdr-matnr.
*
*            ls_pobh_pharma-admid          = ls_admission-adm_id.
*            ls_pobh_pharma-admissiondate  = ls_admission-eff_date.
**            ls_pobh_pharma-matdesc        = ls_phar_hdr-sarvpackage.
**            ls_pobh_pharma-matgrp         = ls_phar_hdr-matgrp.
*            ls_pobh_pharma-billhead       = ls_bill_head_item-bill_head.
*            ls_pobh_pharma-subbillhead    = ls_bill_head_item-bill_subhead.
*            ls_pobh_pharma-payercat       = ls_admission-payer.
*            ls_pobh_pharma-payeruhid      = ls_admission-payerid.
*            ls_pobh_pharma-payername      = ls_admission-payeruhid.
*            ls_pobh_pharma-rate           = ls_phar_hdr-znet_amt.
**              ls_ipd_table_dump-consumflag = ls_pharma_item-vdate.
*            APPEND ls_pobh_pharma TO lt_pobh_pharma.
*            CLEAR : ls_pobh_pharma.
          ENDIF.

          COLLECT ls_bill_head_item INTO lt_bill_head_item.
          CLEAR: ls_bill_head_item.
          CLEAR: ls_phar_item_crt.
          LOOP AT lt_phar_item_crt INTO ls_phar_item_crt
          WHERE zphar_bill_no = ls_phar_hdr-zphar_bill_no
          AND zpatient_id = ls_phar_hdr-zpatient_id.

            ls_item_popharma-admid            =  ls_phar_hdr-zipd_patient_id.
            ls_item_popharma-patientid        =  ls_phar_item_crt-zpatient_id.
*            ls_item_popharma-ipdbill          =
            ls_item_popharma-itmno            = ls_phar_item_crt-itm_no.
            ls_item_popharma-currentdate      =  ls_phar_hdr-zeff_date.
            ls_item_popharma-matnr            =  ls_phar_item_crt-drug_batch.
            ls_item_popharma-zphar_bill_no    = ls_phar_item_crt-zphar_bill_no.
*            ls_item_popharma-admid            =
            ls_item_popharma-admissiondate    = ls_admission-eff_date.
            ls_item_popharma-matdesc          = ls_phar_item_crt-drug_des.
            ls_item_popharma-matgrp           = 'ZPHAR'.
            ls_item_popharma-billhead         = 'PHARMACY'.
            ls_item_popharma-subbillhead      = 'PHARMACY'.
            ls_item_popharma-payercat         = ls_admission-payer.
            ls_item_popharma-payeruhid        = ls_admission-payerid.
            ls_item_popharma-payername        = ls_admission-payeruhid.
            ls_item_popharma-cukyfield        = 'INR'.
            ls_item_popharma-quan             = 'EA'.
            ls_item_popharma-zqty             =  ls_phar_item_crt-zqty.
            ls_item_popharma-rate             =  ls_phar_item_crt-zrate.
            ls_item_popharma-amount           =  ls_phar_item_crt-znet_amt.
            APPEND ls_item_popharma TO lt_item_popharma.
            CLEAR: ls_item_popharma.
            ls_item_patpharma-admid            =  ls_phar_hdr-zipd_patient_id.
            ls_item_patpharma-patientid        =  ls_phar_item_crt-zpatient_id.
*            ls_item_patpharma-ipdbill          =
            ls_item_patpharma-itmno            = ls_phar_item_crt-itm_no.
            ls_item_patpharma-currentdate      =  ls_phar_hdr-zeff_date.
            ls_item_patpharma-matnr            =  ls_phar_item_crt-drug_batch.
            ls_item_patpharma-zphar_bill_no    = ls_phar_item_crt-zphar_bill_no.
*            ls_item_patpharma-admid            =
            ls_item_patpharma-admissiondate    = ls_admission-eff_date.
            ls_item_patpharma-matdesc          = ls_phar_item_crt-drug_des.
            ls_item_patpharma-matgrp           = 'ZPHAR'.
            ls_item_patpharma-billhead         = 'PHARMACY'.
            ls_item_patpharma-subbillhead      = 'PHARMACY'.
            ls_item_patpharma-payercat         = ls_admission-payer.
            ls_item_patpharma-payeruhid        = ls_admission-payerid.
            ls_item_patpharma-payername        = ls_admission-payeruhid.
            ls_item_patpharma-cukyfield        = 'INR'.
            ls_item_patpharma-quan             = 'EA'.
            ls_item_patpharma-zqty             =  ls_phar_item_crt-zqty.
            ls_item_patpharma-rate             =  ls_phar_item_crt-zrate.
            ls_item_patpharma-amount           =  ls_phar_item_crt-znet_amt.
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
        SELECT SINGLE discount FROM zbillhead_disc
          WHERE payer = @ls_admission-payer
           AND payeruhid = @ls_admission-payerid
           AND mtart = 'ZPHAR'
           INTO @DATA(lv_discount).
        IF lv_discount IS INITIAL.
          SELECT SINGLE discount FROM zbillhead_disc
         WHERE payer = @ls_admission-payer
          AND payeruhid IS INITIAL
          AND mtart = 'ZPHAR'
          INTO @lv_discount.
        ENDIF.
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
      DATA: lv_pharamt TYPE zamount.
      LOOP AT lt_item_popharma INTO DATA(ls_patpharitem).
        lv_pharamt += ls_patpharitem-amount.
      ENDLOOP.
      SELECT SUM( amount ) FROM zpatbh_pharma
      WHERE patientid = @ls_admission-patient_id
      AND ipdbill = @lv_billno
      INTO @DATA(lv_pharamtold).


      LOOP AT lt_bill_head_item ASSIGNING FIELD-SYMBOL(<ls_billhead>).
        <ls_billhead>-amount = lv_pharamt + lv_pharamtold.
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
      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
              WHERE patient_id = @ls_phar_hdr-zpatient_id
              AND adm_id = @ls_phar_hdr-adm_id
              INTO @DATA(lv_patbill_no).
      " Calculating Gross Amount Posting Bill
      SELECT SINGLE ipd_bill FROM zipd_postingbill
        WHERE patient_id = @ls_phar_hdr-zpatient_id
        AND adm_id = @ls_phar_hdr-adm_id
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
*********************************NEED TO CHECK**************************************
*      LOOP AT lt_pobh_pharma ASSIGNING FIELD-SYMBOL(<fs_pobh_phar>).               "
*        <fs_pobh_phar>-ipdbill = lv_pobill_no.                                     "
*      ENDLOOP.                                                                     "
*      MODIFY zpobh_pharma FROM TABLE @lt_pobh_pharma.                              "
************************************************************************************
      IF lt_item_popharma IS NOT INITIAL. " Fetch Old Data ( Edited By : Anannya Halder 10-04-2025 )
        SELECT * FROM zpobh_pharma FOR ALL ENTRIES IN @lt_item_popharma
        WHERE ipdbill = @lv_pobill_no
        AND currentdate = @lt_item_popharma-currentdate
        AND matnr =  @lt_item_popharma-matnr
        AND zphar_bill_no = @lt_item_popharma-zphar_bill_no
        INTO TABLE @DATA(lt_item_popharma_old).
      ENDIF.
      SELECT MAX( itmno ) FROM zpobh_pharma WHERE
     ipdbill = @lv_pobill_no INTO @DATA(max_itm) .
      LOOP AT lt_item_popharma ASSIGNING FIELD-SYMBOL(<fs_item_pobhphar>).
        max_itm += 1.
        <fs_item_pobhphar>-ipdbill = lv_pobill_no.
        <fs_item_pobhphar>-itmno = max_itm.
      ENDLOOP.
      CLEAR : max_itm.
      DELETE zpobh_pharma FROM TABLE @lt_item_popharma_old. "Delete OLD Data
      MODIFY zpobh_pharma FROM TABLE @lt_item_popharma.     "Save Updated Data

      IF lt_item_patpharma IS NOT INITIAL. " Fetch Old Data ( Edited By : Anannya Halder 10-04-2025 )
        SELECT * FROM zpatbh_pharma FOR ALL ENTRIES IN @lt_item_patpharma
        WHERE ipdbill = @lv_patbill_no
        AND currentdate = @lt_item_patpharma-currentdate
        AND matnr =  @lt_item_patpharma-matnr
        AND zphar_bill_no = @lt_item_patpharma-zphar_bill_no
        INTO TABLE @DATA(lt_item_patpharma_old).
      ENDIF.
      SELECT MAX( itmno ) FROM zpatbh_pharma WHERE
      ipdbill = @lv_patbill_no INTO @DATA(max_itm_pat) .
      LOOP AT lt_item_patpharma ASSIGNING FIELD-SYMBOL(<fs_item_patbhphar>).
        max_itm_pat += 1.
        <fs_item_patbhphar>-ipdbill = lv_patbill_no.
        <fs_item_patbhphar>-itmno = max_itm_pat.
        SELECT SINGLE * FROM zbm_pharapp
        WHERE material = @<fs_item_patbhphar>-matnr
        INTO @DATA(ls_pharapp).
        IF ls_pharapp IS NOT INITIAL.
          IF ls_pharapp-approved = 'YES'.
            <fs_item_patbhphar>-consumflag = abap_true.
          ELSE.
            <fs_item_patbhphar>-consumflag = abap_false.
          ENDIF.
        ENDIF.

      ENDLOOP.
      CLEAR : max_itm_pat.
      DELETE zpatbh_pharma FROM TABLE @lt_item_patpharma_old.  "Delete OLD Data
      MODIFY zpatbh_pharma FROM TABLE @lt_item_patpharma.      "Save Updated Data

    ENDIF.
******************************* For Pharmacy Refund and Pharmacy Receipt. Edited By : Anannya Halder 24-12-2024 ***********************
    DATA: ls_rfnd_hdr TYPE zphar_rfnd.
    DATA: lt_rfnd_hdr TYPE TABLE OF zphar_rfnd.
    DATA: ls_rcpt_hdr TYPE zphar_rcpt.
    DATA: lt_rcpt_hdr TYPE TABLE OF zphar_rcpt.

    CONSTANTS: c_min  TYPE i VALUE 1000000,
               c_max  TYPE i VALUE 1999999,
               c_code TYPE char03 VALUE 'PHR'.

    CONSTANTS: c_min_r  TYPE i VALUE 50000000,
               c_max_r  TYPE i VALUE 59999999,
               c_code_r TYPE char03 VALUE 'PR'.
    DATA: ls_rfnd_item TYPE zphar_rfnd_item.
    DATA: lt_rfnd_item TYPE TABLE OF zphar_rfnd_item.
    DATA : lv_pat_id   TYPE zhims_i_zphar_rfnd-zpatientid,
           lv_pat_name TYPE zhims_i_zphar_rfnd-zpatientname.

    SELECT SINGLE FROM zphar_rfnd FIELDS MAX( zrefund )  INTO @DATA(max_ph_bill).
    SELECT SINGLE FROM zphar_rfnd_dt FIELDS MAX( zrefund ) INTO @DATA(max_ph_bill_dt).
    DATA(id_max) = CONV i( max_ph_bill+3(7) ).
    DATA(id_max1) = CONV i( max_ph_bill_dt+3(7) ).

    SELECT SINGLE FROM zphar_rcpt FIELDS MAX( rcptno ) INTO @DATA(max_rcpt).
    SELECT SINGLE FROM zphar_rcptdt FIELDS MAX( rcptno ) INTO @DATA(max_rcpt_dt).
    DATA(id_max_r) = CONV i( max_rcpt+2(8) ).
    DATA(id_max1_r) = CONV i( max_rcpt_dt+2(8) ).
    IF id_max IS INITIAL OR id_max LT c_min.
      id_max = c_min.
    ELSE.
      IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
        id_max = id_max1.
        id_max += 1.
      ELSE.
        id_max += 1.
      ENDIF.
    ENDIF.

    IF id_max_r IS INITIAL OR id_max_r LT c_min_r.
      id_max_r = c_min_r.
    ELSE.
      IF id_max1_r IS NOT INITIAL AND id_max1_r GT id_max_r.
        id_max_r = id_max1_r.
        id_max_r += 1.
      ELSE.
        id_max_r += 1.
      ENDIF.
    ENDIF.

    LOOP AT lt_phar_hdr_crt INTO DATA(ls_hdr).
      SELECT SINGLE concatenated_name FROM zhims_i_patient_reg WHERE customerid = @ls_hdr-zpatient_id INTO @lv_pat_name.
      IF ls_hdr-zcust_status = lv_ipdstat.
        lv_pat_id = ls_hdr-zipd_patient_id.

      ELSEIF  ls_hdr-zcust_status = lv_opdstat.
        lv_pat_id = ls_hdr-zopd_patient_id.

      ELSEIF  ls_hdr-zcust_status = lv_extstat.
        lv_pat_id = ls_hdr-zext_cust.

      ELSEIF  ls_hdr-zcust_status = lv_regstat.
        lv_pat_id = ls_hdr-zreg_patient_id.
      ENDIF.
      SELECT MAX( zrefund  ) FROM zphar_rfnd WHERE uhid = @ls_hdr-zpatient_id
                                               AND      zrfnd_bill_no            = @ls_hdr-zphar_bill_no
*                                               AND zpatient_id   = @ls_hdr-zipd_patient_id
           INTO @DATA(lv_rbillno).

      SELECT MAX( rcptno  ) FROM zphar_rcpt WHERE zpatient_id = @ls_hdr-zpatient_id
                                               AND      bill_no            = @ls_hdr-zphar_bill_no
*                                               AND zpatient_id   = @ls_hdr-zipd_patient_id
           INTO @DATA(lv_rcpbillno).

      DATA : lv_bill_no TYPE zphar_rfnd-zrefund,
             lv_rcpt_no TYPE zphar_rcpt-rcptno.
      IF lv_identifier = 'CRT'.

        lv_bill_no = |{ c_code }|  && |{ id_max }|.

      ELSEIF lv_identifier = 'UPD' AND lv_rbillno IS INITIAL.
        lv_bill_no = lv_bill_no = |{ c_code }|  && |{ id_max }|.
      ELSE.
        lv_bill_no = lv_rbillno.
      ENDIF.
      IF lv_identifier = 'CRT'.
        lv_rcpt_no = |{ c_code_r }|  && |{ id_max_r }|.
      ELSEIF lv_identifier = 'UPD' AND lv_rcpbillno IS INITIAL.
        lv_rcpt_no = |{ c_code_r }|  && |{ id_max_r }|.
      ELSEIF lv_identifier = 'UPD' AND  lv_rcpbillno IS NOT INITIAL .
        lv_rcpt_no = lv_rcpbillno.
      ENDIF.

      ls_rfnd_hdr-zpatient_id          = lv_pat_id.
      ls_rfnd_hdr-uhid                 = ls_hdr-zpatient_id.
      ls_rfnd_hdr-zrfnd_bill_no        = ls_hdr-zphar_bill_no.
      ls_rfnd_hdr-zrefund              = lv_bill_no .
      ls_rfnd_hdr-zpatient_name        = ls_hdr-pat_name.
      ls_rfnd_hdr-payername            = ls_hdr-payername.
      ls_rfnd_hdr-zcust_status         = ls_hdr-zcust_status.
      ls_rfnd_hdr-zdate                = ls_hdr-zeff_date.
      ls_rfnd_hdr-ztime                = ls_hdr-zeff_time.
      ls_rfnd_hdr-amount               = round( val = ls_hdr-znet_amt dec = 0 ).

*************************RECEIPT HEADER********************************
      ls_rcpt_hdr-bill_no        = ls_hdr-zphar_bill_no.
      ls_rcpt_hdr-zpatient_id    = ls_hdr-zpatient_id.
      ls_rcpt_hdr-rcptno         = lv_rcpt_no.
      ls_rcpt_hdr-zpatient_name  = ls_hdr-pat_name.
      ls_rcpt_hdr-customer_status = ls_hdr-zcust_status.
      ls_rcpt_hdr-zdate          = ls_hdr-zeff_date.
      ls_rcpt_hdr-ztime          = ls_hdr-zeff_time.
      ls_rcpt_hdr-total_due_amt  = round( val = ls_hdr-znet_amt dec = 0 ).
*        ls_rcpt_hdr-recpt_amt      =
*        ls_rcpt_hdr-zrevsl_resn    =
      ls_rcpt_hdr-cuky           = 'INR'.
*    ls_rfnd_hdr-total_ref_amt        = ls_hdr-
*    ls_rfnd_hdr-final_adj_bill_amt   = ls_hdr-
*    ls_rfnd_hdr-zpaymnt_mode         = ls_hdr-
*    ls_rfnd_hdr-cheque_dd_no         = ls_hdr-
*    ls_rfnd_hdr-ztran_date           = ls_hdr-
*    ls_rfnd_hdr-zbank               = ls_hdr-
*    ls_rfnd_hdr-zrevsl_resn         = ls_hdr-
*    ls_rfnd_hdr-cuky                 = ls_hdr-
*    ls_rfnd_hdr-stdrefundno          = ls_hdr-
*    ls_rfnd_hdr-zlcllastchanged      = ls_hdr-
*    ls_rfnd_hdr-zlastchanged         = ls_hdr-
      APPEND ls_rfnd_hdr TO lt_rfnd_hdr.
      APPEND ls_rcpt_hdr TO lt_rcpt_hdr.
    ENDLOOP.
    MODIFY zphar_rfnd FROM TABLE @lt_rfnd_hdr.
    MODIFY zphar_rcpt FROM TABLE @lt_rcpt_hdr.

    LOOP AT lt_rfnd_hdr INTO DATA(ls_phdr).
      SELECT MAX( item_no ) FROM zphar_rfnd_item
    WHERE zrefund = @ls_phdr-zrefund
     INTO  @DATA(lv_itemno).
      IF lv_itemno IS INITIAL.

      ENDIF.
      LOOP AT lt_phar_item_crt INTO DATA(ls_item).
        lv_itemno += 1.
        IF ls_item-cancel IS INITIAL AND ls_item-returned IS INITIAL .

          ls_rfnd_item-zpatient_id       = ls_phdr-zpatient_id  .
          ls_rfnd_item-zrfnd_bill_no     = ls_phdr-zrfnd_bill_no  .
          ls_rfnd_item-zrefund           = ls_phdr-zrefund  .
          ls_rfnd_item-item_no           = ls_item-itm_no .
          ls_rfnd_item-drugdes            = ls_item-drug_des  .
          ls_rfnd_item-drug              = ls_item-drug_batch  .
          ls_rfnd_item-exp_date          = ls_item-exp_dt  .
          ls_rfnd_item-batch             = ls_item-batch  .
          ls_rfnd_item-zrate             = ls_item-zrate  .
          ls_rfnd_item-max_rfnd_qty      = ls_item-zqty  .
*         ls_rfnd_item-rfnd_qty          = ls_item-  .
          ls_rfnd_item-disc              = ls_item-zdisc_per  .
          ls_rfnd_item-cuky              = ls_item-cuky_field  .
          ls_rfnd_item-unit_field        = ls_item-quan_field  .
          ls_rfnd_item-zcreatedby        = ls_item-zcreatedby  .
          ls_rfnd_item-zcreatedat        = ls_item-zcreatedat  .
          ls_rfnd_item-zchngdby          = ls_item-zchngdby  .
          ls_rfnd_item-zlcllastchanged   = ls_item-zlcllastchanged  .
          ls_rfnd_item-zlastchanged      = ls_item-zlastchanged  .
          APPEND ls_rfnd_item TO lt_rfnd_item.
          CLEAR ls_rfnd_item.
        ELSE.
          ls_rfnd_item-zpatient_id       = ls_phdr-zpatient_id  .
          ls_rfnd_item-zrfnd_bill_no     = ls_phdr-zrfnd_bill_no  .
          ls_rfnd_item-zrefund           = ls_phdr-zrefund  .
          ls_rfnd_item-item_no           = ls_item-itm_no .
          ls_rfnd_item-drugdes           = ls_item-drug_des  .
          ls_rfnd_item-drug              = ls_item-drug_batch  .
          ls_rfnd_item-exp_date          = ls_item-exp_dt  .
          ls_rfnd_item-batch             = ls_item-batch  .
          ls_rfnd_item-zrate             = 0  .
          ls_rfnd_item-max_rfnd_qty      = 0  .
          ls_rfnd_item-disc              = 0  .
          ls_rfnd_item-cuky              = ls_item-cuky_field  .
          ls_rfnd_item-unit_field        = ls_item-quan_field  .
          ls_rfnd_item-zcreatedby        = ls_item-zcreatedby  .
          ls_rfnd_item-zcreatedat        = ls_item-zcreatedat  .
          ls_rfnd_item-zchngdby          = ls_item-zchngdby  .
          ls_rfnd_item-zlcllastchanged   = ls_item-zlcllastchanged  .
          ls_rfnd_item-zlastchanged      = ls_item-zlastchanged  .
          APPEND ls_rfnd_item TO lt_rfnd_item.
          CLEAR ls_rfnd_item.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    MODIFY zphar_rfnd_item FROM TABLE @lt_rfnd_item.

******************************* For Pharmacy Consumable items more than 3000. Edited By : Anannya Halder 08-09-2025 ***********************
    DATA : ls_con_item TYPE zyipd_phar_con,
           lt_con_item TYPE STANDARD TABLE OF zyipd_phar_con.


    LOOP AT lt_phar_hdr_crt INTO DATA(ls_hdr_con).
      IF ls_hdr_con-zcust_status = lv_ipdstat.
        LOOP AT lt_phar_item_crt INTO DATA(ls_item_con).
          IF ls_item_con-zrate >= 3000.
            SELECT SINGLE * FROM zipd_adm
              WHERE adm_id = @ls_hdr_con-adm_id
              AND patient_id = @ls_hdr_con-zpatient_id
              INTO @DATA(ls_adm).

            SELECT SINGLE * FROM zbm_pharapp
              WHERE material = @ls_item_con-drug_batch
              AND payercat = @ls_adm-payer
              AND payer = @ls_adm-payerid
              INTO @DATA(ls_consum).

            IF sy-subrc NE 0 OR ls_consum IS INITIAL.    "If Payer name not available, only Payer category is available.
              SELECT SINGLE * FROM zpayer_rate_hd
               WHERE payer = @ls_admission-payer
               AND uhid = ''
               INTO @DATA(payer_hd) .
              SELECT SINGLE * FROM zbm_pharapp
               WHERE material = @ls_item_con-drug_batch
               AND payercat = @ls_adm-payer
               AND payername = @payer_hd-name
               INTO @ls_consum.
            ENDIF.
            IF ls_consum-approved EQ 'YES' OR ls_consum-approved EQ 'CON'.
              ls_con_item-admid            = ls_item_con-adm_id  .
              ls_con_item-patientid        = ls_item_con-zpatient_id  .
              ls_con_item-patname          = ls_hdr_con-pat_name  .
              ls_con_item-billno           = ls_item_con-zphar_bill_no.
              ls_con_item-billdate         = ls_hdr_con-zeff_date .
              ls_con_item-slno             = ls_item_con-itm_no.
              ls_con_item-material         = ls_item_con-drug_batch  .
              ls_con_item-matdes           = ls_item_con-drug_des  .
              ls_con_item-cuky_field       = 'INR' .
              ls_con_item-rate             = ls_item_con-zrate  .
              ls_con_item-unit_field       = 'EA'  .
              ls_con_item-billqty          = ls_item_con-zqty  .
              ls_con_item-zcreatedby       = ls_item_con-zcreatedby  .
              ls_con_item-zcreatedat       = ls_item_con-zcreatedat  .
              ls_con_item-zchngdby         = ls_item_con-zchngdby  .
              ls_con_item-zlcllastchanged  = ls_item_con-zlastchanged.
              ls_con_item-zlastchanged     = ls_item_con-zlcllastchanged  .
              APPEND ls_con_item TO lt_con_item.
              CLEAR: ls_con_item, ls_consum, ls_adm.
            ENDIF.

          ENDIF.
        ENDLOOP.
        MODIFY zyipd_phar_con FROM TABLE @lt_con_item.
        CLEAR: lt_con_item.
      ENDIF.
    ENDLOOP.
    """""""""""""""""""""""""""""""""""""""""Create IPD Service Package | Sudipta |""""""""""""""""""""""""""""""""""""""""""""
    DATA: lt_spr_hdr  TYPE TABLE OF zipd_spr,
          ls_spr_hdr  TYPE zipd_spr,
          lt_spr_itm  TYPE TABLE OF zipd_spr_item,
          ls_spr_itm  TYPE zipd_spr_item,
          lt_phar_spr TYPE TABLE OF zphr_drug_itm,
          ls_phar_spr TYPE zphr_drug_itm.

*    DATA: ls_ipphar_hdr TYPE zpharmacy_bill.
    DATA: lv_sprno TYPE zspno.

    SELECT SINGLE FROM zipd_spr FIELDS MAX( sprno ) INTO @DATA(max_spr).
    lv_sprno = max_spr + 1.

    LOOP AT update-zhims_i_phar_bill INTO DATA(ls_ipphar_hdr).
      SELECT SINGLE * FROM zipd_adm
      WHERE adm_id = @ls_ipphar_hdr-admid
      INTO @DATA(ls_ipd_adm).

      SELECT SINGLE * FROM zphar_indent
      WHERE indno = @ls_ipphar_hdr-indentno
      AND admid = @ls_ipphar_hdr-admid
      INTO @DATA(ls_phar_hd).

      LOOP AT update-zhims_i_ipd_phar_drug INTO DATA(ls_ipphar_item) WHERE moleculedes IS NOT INITIAL.
        IF ls_ipphar_item-zsprflag IS INITIAL.
          SELECT SINGLE * FROM zphar_indent_itm
          WHERE indno = @ls_ipphar_hdr-indentno
          AND admid = @ls_ipphar_item-admid
          AND upper( molecule ) = upper( @ls_ipphar_item-moleculedes )
          INTO @DATA(ls_ind_item).

          SELECT SINGLE * FROM zphar_ipd_serv
          WHERE smatnr = @ls_ind_item-smatnr
          AND sarvpackage  = @ls_ind_item-servpackage
          INTO @DATA(ls_ipd_serv).

          IF ls_ind_item-servpackage IS NOT INITIAL.

            DATA(flag) = abap_true.

            ls_spr_hdr-adm_id   =  ls_ipphar_hdr-admid.
            ls_spr_hdr-patientid = ls_ipphar_hdr-zpatientid.
            ls_spr_hdr-sprno    = lv_sprno.
            ls_spr_hdr-zdate    = ls_ipphar_hdr-zeffdate.
            ls_spr_hdr-payerdes       = ls_ipd_adm-payeruhid.
            ls_spr_hdr-payer          = ls_ipd_adm-payer.
            ls_spr_hdr-payeruhid      = ls_ipd_adm-payerid.
            ls_spr_hdr-admissionid    = ''.
            ls_spr_hdr-name           = ls_ipphar_hdr-patname.
            ls_spr_hdr-manualrefno    = 'X'.
            ls_spr_hdr-ztime          = ls_ipphar_hdr-zefftime.
            ls_spr_hdr-zsystdate      = ls_ipphar_hdr-zdate.
            ls_spr_hdr-zsysttime      = ls_ipphar_hdr-zefftime.
            ls_spr_hdr-refby          = ls_phar_hd-doctor.
*         ls_spr_hdr-prepareby      =
*         ls_spr_hdr-attachment     =
*         ls_spr_hdr-mimetype       =
*         ls_spr_hdr-filename       =
*         ls_spr_hdr-clinicalhist   =
            ls_spr_hdr-boolean        = 'P'.
            ls_spr_hdr-zcreatedby     = ls_ipphar_hdr-zcreatedby.
            ls_spr_hdr-zcreatedat     = ls_ipphar_hdr-zcreatedat.
            ls_spr_hdr-zchngdby       = ls_ipphar_hdr-zchangedby.
            ls_spr_hdr-zlcllastchanged  = ls_ipphar_hdr-zlcllastchanged.
            ls_spr_hdr-zlastchanged   = ls_ipphar_hdr-zlastchanged.

            """"""""""""""""""""""""""""""""""""""Item Create"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
            DATA: lv_charge   TYPE zhims_i_zipd_spr_item-charge,
                  lv_cuky     TYPE zhims_i_zipd_spr_item-cukyfield,
                  lv_bed      TYPE zhims_i_zipd_spr_item-bedno,
                  lv_bedty    TYPE zhims_i_zipd_spr_item-bedtyp,
                  lv_ratetype TYPE zi_payer_bed_item-ratetype,
                  lv_spr_item TYPE zhims_i_zipd_spr_item-slno.

            DATA: lv_text TYPE zhims_i_zipd_spr_item-servicetypetag.

            " Default Values (Internal)
            lv_text  = ''.  "'Internal Service'.
            DATA(lv_color) = 0. " Neutral (Grey)

            " 3. Check ZSERVICE_CONFIG table
            SELECT SINGLE service_type
            FROM zservice_config
            WHERE material = @ls_ipd_serv-smatnr
            INTO @DATA(lv_type).

            " If Config found AND is External ('E')
            IF sy-subrc = 0 AND lv_type = 'E'.
              lv_text  = 'External Service'.
              lv_color = 1. " Red (Negative)
            ENDIF.

            SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
            WHERE customerid = @ls_ipphar_hdr-zpatientid
            INTO @DATA(lv_location).

            SELECT SINGLE * FROM zipd_bed
            WHERE adm_id = @ls_ipphar_hdr-admid
            AND patient_id = @ls_ipphar_hdr-zpatientid
            INTO @DATA(ls_bhdr).

            SELECT MAX( sl_no ) FROM zipd_bed_item      "Changed By Sudipta- 17.03.25
            WHERE adm_id = @ls_ipphar_hdr-admid
            AND patient_id = @ls_ipphar_hdr-zpatientid
            AND fromdt LE @ls_ipphar_hdr-zdate
            AND ( todt GE @ls_ipphar_hdr-zdate OR todt LT @ls_ipphar_hdr-zdate )
            INTO @DATA(max_sl).

            SELECT SINGLE * FROM zipd_bed_item
            WHERE adm_id = @ls_ipphar_hdr-admid
            AND patient_id = @ls_ipphar_hdr-zpatientid
*        AND todt GE @ls_spr-zdate
*        AND todt LE @lv_date
            AND sl_no = @max_sl
            INTO @DATA(ls_bed).

            SELECT SINGLE * FROM zipd_adm
            WHERE adm_id = @ls_ipphar_hdr-admid
            AND patient_id = @ls_ipphar_hdr-zpatientid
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
            AND matnr = @ls_ipd_serv-smatnr
            AND validfo <= @ls_ipphar_hdr-zdate             "changed for validate date range on 28.08.25
            AND validto >= @ls_ipphar_hdr-zdate
            AND location = @lv_location                    "Add location for Siliguri and Kolkata
*        AND matgrp = @ls_spr_item-matgrp
            INTO @DATA(ls_spr_rate).

***********************************changed by Sudipta 20.02.2025*************************************

            IF ls_spr_rate IS INITIAL.
              SELECT SINGLE * FROM zpayer_rate_itm
              WHERE payer = @ls_payer-payer
              AND uhid IS INITIAL
              AND matnr = @ls_ipd_serv-smatnr
              AND validfo <= @ls_ipphar_hdr-zdate           "changed for validate date range on 28.08.25
              AND validto >= @ls_ipphar_hdr-zdate
              AND location = @lv_location                    "Add location for Siliguri and Kolkata
              INTO @ls_spr_rate.
            ENDIF.

*********************************************Sudipta- 04.02.2025******************************************************

            IF ls_bed-todt LE ls_ipphar_hdr-zdate AND ls_bed-sl_no <> '3301'.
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

            ENDIF.

            lv_spr_item = 1 + lv_spr_item.

            ls_spr_itm-patientid = ls_ipphar_hdr-zpatientid.
            ls_spr_itm-adm_id = ls_ipphar_hdr-admid.
            ls_spr_itm-sprno = lv_sprno.
            ls_spr_itm-zdate = ls_ipphar_hdr-zeffdate.
            ls_spr_itm-slno = lv_spr_item.
            ls_spr_itm-bedno = lv_bed.
            ls_spr_itm-bedtyp = lv_bedty.
            ls_spr_itm-payer = ls_ipd_adm-payer.
            ls_spr_itm-payeruhid = ls_ipd_adm-payerid.
            ls_spr_itm-payerdes = ls_ipd_adm-payeruhid.
            ls_spr_itm-quan_field = 'EA'.
            ls_spr_itm-matnr = ls_ipd_serv-smatnr.
            ls_spr_itm-sarvpackage = ls_ipd_serv-sarvpackage.
            ls_spr_itm-matgrp = ls_ipd_serv-matgrp.
            ls_spr_itm-service_tag = lv_text.
            ls_spr_itm-criticality = lv_color.
*         ls_spr_itm-form =
            ls_spr_itm-zqty = 1.
            ls_spr_itm-cuky_field = 'INR'.
            ls_spr_itm-charge = lv_charge.
            ls_spr_itm-amt = lv_charge.
*         ls_spr_itm-remark =
*         ls_spr_itm-cancle =
*         ls_spr_itm-cancel_rsn =
*         ls_spr_itm-calremarks =
*         ls_spr_itm-candt =
*         ls_spr_itm-cancelby =
*         ls_spr_itm-boolean = ''.
*         ls_spr_itm-apprv =
*         ls_spr_itm-display =
*         ls_spr_itm-zadd = ''.
*         ls_spr_itm-doctorname=
*         ls_spr_itm-doctorid=
            ls_spr_itm-pharbill = ls_ipphar_item-zpharbillno.
            ls_spr_itm-zcreatedby =       ls_ipphar_hdr-zcreatedby.
            ls_spr_itm-zcreatedat =       ls_ipphar_hdr-zcreatedat.
            ls_spr_itm-zchngdby =         ls_ipphar_hdr-zchangedby.
            ls_spr_itm-zlcllastchanged =  ls_ipphar_hdr-zlcllastchanged.
            ls_spr_itm-zlastchanged =     ls_ipphar_hdr-zlastchanged.
            APPEND ls_spr_itm TO lt_spr_itm.
            CLEAR: ls_spr_itm.

            SELECT SINGLE * FROM zphr_drug_itm
            WHERE zphar_bill_no = @ls_ipphar_item-zpharbillno
            AND adm_id = @ls_ipphar_item-admid
            AND itm_no = @ls_ipphar_item-itmno
            INTO @ls_phar_spr.
            ls_phar_spr-zsprflag = 'SPR'.

            APPEND ls_phar_spr TO lt_phar_spr.
            CLEAR: ls_phar_spr.
          ENDIF.

        ENDIF.
      ENDLOOP.
    ENDLOOP.

    IF flag IS NOT INITIAL.
      APPEND ls_spr_hdr TO lt_spr_hdr.
      CLEAR: flag.
    ENDIF.
    MODIFY zipd_spr FROM TABLE @lt_spr_hdr.
    MODIFY zipd_spr_item FROM TABLE @lt_spr_itm.
    MODIFY zphr_drug_itm FROM TABLE @lt_phar_spr.
    CLEAR : lv_identifier.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    """"""""""""""""""""""""""" Start of: LOG Generation | Pritam Chattopadhyay """""""""""""""""""""""""""""""

    "Data table declarations for header, items, and logs"
    DATA: lt_phar_bill   TYPE STANDARD TABLE OF zpharmacy_bill,
          ls_phar_bill   TYPE zpharmacy_bill,
          lt_bill_log    TYPE STANDARD TABLE OF zphar_bill_log,
          ls_bill_log    TYPE zphar_bill_log,
          lt_phar_dritem TYPE STANDARD TABLE OF zphr_drug_itm,
          ls_phar_dritem TYPE zphr_drug_itm,
          lt_dritem_log  TYPE STANDARD TABLE OF zphar_dritm_log,
          ls_dritem_log  TYPE zphar_dritm_log.

    DATA: lv_time            TYPE tzntstmps.
    DATA: lv_object       TYPE c LENGTH 12 VALUE 'ZNR_PHBLOG',
          lv_interval     TYPE c LENGTH 2 VALUE '1',
          lv_quantity     TYPE n LENGTH 20 VALUE '1',
          lv_year         TYPE n LENGTH 4 VALUE 2025,
          lv_number       TYPE n LENGTH 20,
          lv_returned_qty TYPE n LENGTH 20.

    "Get Number Range Instance for logid"
    DATA(lo_get_number) = cl_numberrange_buffer=>get_instance( ).

    "---------------------- CREATE ------------------------"
    IF create-zhims_i_phar_bill IS NOT INITIAL.

      lt_phar_bill = CORRESPONDING #( create-zhims_i_phar_bill
                                      MAPPING
                                 zpatient_id   = zpatientid
                                 zphar_bill_no = zpharbillno
                                 adm_id        = admid
                                 stlocation    = stlocation
                                 so            = so
                                 med_mov_doc   = medmovdoc
                                 pat_name      = patname
                                 mobile        = mobile
                                 address       = address
                                 pincode       = pincode
                                 payername     = payername
                                 bedid         = bedid
                                 packagedets   = packagedets
                                 zdate         = zdate
                                 zeff_date     = zeffdate
                                 zeff_time     = zefftime
                                 zprv_bill_no  = zprvbillno
                                 zprv_bill_desc = zprvbilldesc
                                 zcust_status  = zcuststatus
                                 medrequired   = medrequired
                                 indentno      = indentno
                                 indentfloor   = indentfloor
                                 indentstatus  = indentstatus
                                 indentcond    = indentcond
                                 indentauthcheck = indentauthcheck
                                 customer_status = customer_status
                                 zipd_patient_id = zipdpatientid
                                 zopd_patient_id = zopdpatientid
                                 zreg_patient_id = zregpatientid
                                 zext_cust     = zextcust
                                 zref_dr       = zrefdr
                                 zhosp_dr      = zhospdr
                                 zbill_setlmnt = zbillsetlmnt
                                 zbased_on     = zbasedon
                                 zmanual_bill_no = zmanualbillno
                                 cuky_field    = cukyfield
                                 zgross_amt    = zgrossamt
                                 zdisc_amt     = zdiscamt
                                 znet_amt      = znetamt
                                 zdue_amt      = zdueamt
                                 zrcpt_amt     = zrcptamt
                                 zcancel_amt   = zcancel_amt
                                 attachment    = attachment
                                 mimetype      = mimetype
                                 filename      = filename
                                 zcreatedby    = zcreatedby
                                 zcreatedat    = zcreatedat
                                 zchngdby      = zchangedby
                                 zlcllastchanged = zlcllastchanged
                                 zlastchanged  = zlastchanged

      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_qty ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error).
      ENDTRY.

      LOOP AT lt_phar_bill INTO ls_phar_bill.
        GET TIME STAMP FIELD lv_time.
        CLEAR ls_bill_log.
        MOVE-CORRESPONDING ls_phar_bill TO ls_bill_log.
        ls_bill_log-logid              = lv_number.
        ls_bill_log-zchangedby         = sy-uname.
        ls_bill_log-zchangeat          = lv_time.
        ls_bill_log-changing_operation = 'CREATE'.
        APPEND ls_bill_log TO lt_bill_log.
      ENDLOOP.

      IF lt_bill_log IS NOT INITIAL.
        INSERT zphar_bill_log FROM TABLE @lt_bill_log.
      ENDIF.

      IF create-zhims_i_ipd_phar_drug IS NOT INITIAL.
        lt_phar_dritem = CORRESPONDING #( create-zhims_i_ipd_phar_drug
                                          MAPPING
                                   zpatient_id   = zpatientid
                                   zphar_bill_no = zpharbillno
                                   adm_id        = admid
                                   itm_no        = itmno
                                   stlocation    = stlocation
                                   drug_batch    = drugbatch
                                   drug_des      = drugdes
*                                   matkl         = MoleculeDes
                                   batch         = batch
                                   exp_dt        = expdt
                                   cuky_field    = cukyfield
                                   quan_field    = quanfield
                                   zrate         = zrate
                                   zqty          = zqty
                                   zdisc_per     = zdiscper
                                   zdisc_amt     = zdiscamt
                                   znet_amt      = znetamt
                                   cancel_rsn    = cancel_rsn
                                   remarks       = remarks
                                   cancel        = cancel
                                   candt         = candt
                                   cancelby      = cancelby
*                                   display       = display
*                                   zadd          = zadd
                                   zcreatedby    = zcreatedby
                                   zcreatedat    = zcreatedat
                                   zchngdby      = zchangedby
                                   zchngdat      = zchngdat
                                   zlcllastchanged = zlcllastchanged
                                   zlastchanged  = zlastchanged

        ).
        LOOP AT lt_phar_dritem INTO ls_phar_dritem.
          GET TIME STAMP FIELD lv_time.
          CLEAR ls_dritem_log.
          MOVE-CORRESPONDING ls_phar_dritem TO ls_dritem_log.
          ls_dritem_log-logid              = lv_number.
          ls_dritem_log-zchangedby         = sy-uname.
          ls_dritem_log-zchangeat          = lv_time.
          ls_dritem_log-changing_operation = 'CREATE'.
          APPEND ls_dritem_log TO lt_dritem_log.
        ENDLOOP.
        IF lt_dritem_log IS NOT INITIAL.
          INSERT zphar_dritm_log FROM TABLE @lt_dritem_log.
        ENDIF.
      ENDIF.
    ENDIF.

    "---------------------- UPDATE ------------------------"
    IF update-zhims_i_phar_bill IS NOT INITIAL.

      lt_phar_bill = CORRESPONDING #( update-zhims_i_phar_bill
                                      MAPPING
                                 zpatient_id   = zpatientid
                                 zphar_bill_no = zpharbillno
                                 adm_id        = admid
                                 stlocation    = stlocation
                                 so            = so
                                 med_mov_doc   = medmovdoc
                                 pat_name      = patname
                                 mobile        = mobile
                                 address       = address
                                 pincode       = pincode
                                 payername     = payername
                                 bedid         = bedid
                                 packagedets   = packagedets
                                 zdate         = zdate
                                 zeff_date     = zeffdate
                                 zeff_time     = zefftime
                                 zprv_bill_no  = zprvbillno
                                 zprv_bill_desc = zprvbilldesc
                                 zcust_status  = zcuststatus
                                 medrequired   = medrequired
                                 indentno      = indentno
                                 indentfloor   = indentfloor
                                 indentstatus  = indentstatus
                                 indentcond    = indentcond
                                 indentauthcheck = indentauthcheck
                                 customer_status = customer_status
                                 zipd_patient_id = zipdpatientid
                                 zopd_patient_id = zopdpatientid
                                 zreg_patient_id = zregpatientid
                                 zext_cust     = zextcust
                                 zref_dr       = zrefdr
                                 zhosp_dr      = zhospdr
                                 zbill_setlmnt = zbillsetlmnt
                                 zbased_on     = zbasedon
                                 zmanual_bill_no = zmanualbillno
                                 cuky_field    = cukyfield
                                 zgross_amt    = zgrossamt
                                 zdisc_amt     = zdiscamt
                                 znet_amt      = znetamt
                                 zdue_amt      = zdueamt
                                 zrcpt_amt     = zrcptamt
                                 zcancel_amt   = zcancel_amt
                                 attachment    = attachment
                                 mimetype      = mimetype
                                 filename      = filename
                                 zcreatedby    = zcreatedby
                                 zcreatedat    = zcreatedat
                                 zchngdby      = zchangedby
                                 zlcllastchanged = zlcllastchanged
                                 zlastchanged  = zlastchanged

      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_qty ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_update).
      ENDTRY.

      LOOP AT lt_phar_bill INTO ls_phar_bill.
        GET TIME STAMP FIELD lv_time.
        CLEAR ls_bill_log.
        MOVE-CORRESPONDING ls_phar_bill TO ls_bill_log.
        ls_bill_log-logid              = lv_number.
        ls_bill_log-zchangedby         = sy-uname.
        ls_bill_log-zchangeat          = lv_time.
        ls_bill_log-changing_operation = 'UPDATE'.
        APPEND ls_bill_log TO lt_bill_log.
      ENDLOOP.

      IF lt_bill_log IS NOT INITIAL.
        INSERT zphar_bill_log FROM TABLE @lt_bill_log.
      ENDIF.

      IF update-zhims_i_ipd_phar_drug IS NOT INITIAL.
        lt_phar_dritem = CORRESPONDING #( update-zhims_i_ipd_phar_drug
                                          MAPPING
                                   zpatient_id   = zpatientid
                                   zphar_bill_no = zpharbillno
                                   adm_id        = admid
                                   itm_no        = itmno
                                   stlocation    = stlocation
                                   drug_batch    = drugbatch
                                   drug_des      = drugdes
*                                   matkl         = MoleculeDes
                                   batch         = batch
                                   exp_dt        = expdt
                                   cuky_field    = cukyfield
                                   quan_field    = quanfield
                                   zrate         = zrate
                                   zqty          = zqty
                                   zdisc_per     = zdiscper
                                   zdisc_amt     = zdiscamt
                                   znet_amt      = znetamt
                                   cancel_rsn    = cancel_rsn
                                   remarks       = remarks
                                   cancel        = cancel
                                   candt         = candt
                                   cancelby      = cancelby
*                                   display       = display
*                                   zadd          = zadd
                                   zcreatedby    = zcreatedby
                                   zcreatedat    = zcreatedat
                                   zchngdby      = zchangedby
                                   zchngdat      = zchngdat
                                   zlcllastchanged = zlcllastchanged
                                   zlastchanged  = zlastchanged

        ).
        LOOP AT lt_phar_dritem INTO ls_phar_dritem.
          GET TIME STAMP FIELD lv_time.
          CLEAR ls_dritem_log.
          MOVE-CORRESPONDING ls_phar_dritem TO ls_dritem_log.
          ls_dritem_log-logid              = lv_number.
          ls_dritem_log-zchangedby         = sy-uname.
          ls_dritem_log-zchangeat          = lv_time.
          ls_dritem_log-changing_operation = 'UPDATE'.
          APPEND ls_dritem_log TO lt_dritem_log.
        ENDLOOP.
        IF lt_dritem_log IS NOT INITIAL.
          INSERT zphar_dritm_log FROM TABLE @lt_dritem_log.
        ENDIF.
      ENDIF.
    ENDIF.

    "---------------------- DELETE ------------------------"
    IF delete-zhims_i_phar_bill IS NOT INITIAL.

      lt_phar_bill = CORRESPONDING #( delete-zhims_i_phar_bill
                                      MAPPING
                                 zpatient_id   = zpatientid
                                 zphar_bill_no = zpharbillno
                                 adm_id        = admid
                                 stlocation    = stlocation
*                                 SO            = SO
*                                 MED_MOV_DOC   = MEDMOVDOC
*                                 PAT_NAME      = PATNAME
*                                 MOBILE        = MOBILE
*                                 ADDRESS       = ADDRESS
*                                 PINCODE       = PINCODE
*                                 PAYERNAME     = PAYERNAME
*                                 BEDID         = BEDID
*                                 PACKAGEDETS   = PACKAGEDETS
*                                 ZDATE         = ZDATE
*                                 ZEFF_DATE     = ZEFFDATE
*                                 ZEFF_TIME     = ZEFFTIME
*                                 ZPRV_BILL_NO  = ZPRVBILLNO
*                                 ZPRV_BILL_DESC = ZPRVBILLDESC
*                                 ZCUST_STATUS  = ZCUSTSTATUS
*                                 MEDREQUIRED   = MEDREQUIRED
*                                 INDENTNO      = INDENTNO
*                                 INDENTFLOOR   = INDENTFLOOR
*                                 INDENTSTATUS  = INDENTSTATUS
*                                 INDENTCOND    = INDENTCOND
*                                 INDENTAUTHCHECK = INDENTAUTHCHECK
*                                 CUSTOMER_STATUS = CUSTOMER_STATUS
*                                 ZIPD_PATIENT_ID = ZIPDPATIENTID
*                                 ZOPD_PATIENT_ID = ZOPDPATIENTID
*                                 ZREG_PATIENT_ID = ZREGPATIENTID
*                                 ZEXT_CUST     = ZEXTCUST
*                                 ZREF_DR       = ZREFDR
*                                 ZHOSP_DR      = ZHOSPDR
*                                 ZBILL_SETLMNT = ZBILLSETLMNT
*                                 ZBASED_ON     = ZBASEDON
*                                 ZMANUAL_BILL_NO = ZMANUALBILLNO
*                                 CUKY_FIELD    = CUKYFIELD
*                                 ZGROSS_AMT    = ZGROSSAMT
*                                 ZDISC_AMT     = ZDISCAMT
*                                 ZNET_AMT      = ZNETAMT
*                                 ZDUE_AMT      = ZDUEAMT
*                                 ZRCPT_AMT     = ZRCPTAMT
*                                 ZCANCEL_AMT   = ZCANCEL_AMT
*                                 ATTACHMENT    = ATTACHMENT
*                                 MIMETYPE      = MIMETYPE
*                                 FILENAME      = FILENAME
*                                 ZCREATEDBY    = ZCREATEDBY
*                                 ZCREATEDAT    = ZCREATEDAT
*                                 ZCHNGDBY      = ZCHANGEDBY
*                                 ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                 ZLASTCHANGED  = ZLASTCHANGED

      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_qty ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_delete).
      ENDTRY.

      LOOP AT lt_phar_bill INTO ls_phar_bill.
        GET TIME STAMP FIELD lv_time.
        CLEAR ls_bill_log.
        MOVE-CORRESPONDING ls_phar_bill TO ls_bill_log.
        ls_bill_log-logid              = lv_number.
        ls_bill_log-zchangedby         = sy-uname.
        ls_bill_log-zchangeat          = lv_time.
        ls_bill_log-changing_operation = 'DELETE'.
        APPEND ls_bill_log TO lt_bill_log.
      ENDLOOP.

      IF lt_bill_log IS NOT INITIAL.
        INSERT zphar_bill_log FROM TABLE @lt_bill_log.
      ENDIF.

      IF delete-zhims_i_ipd_phar_drug IS NOT INITIAL.
        lt_phar_dritem = CORRESPONDING #( delete-zhims_i_ipd_phar_drug
                                          MAPPING
                                   zpatient_id   = zpatientid
                                   zphar_bill_no = zpharbillno
                                   adm_id        = admid
                                   itm_no        = itmno
                                   stlocation    = stlocation
*                                   DRUG_BATCH    = DRUGBATCH
*                                   DRUG_DES      = DRUGDES
**                                   matkl         = MoleculeDes
*                                   BATCH         = BATCH
*                                   EXP_DT        = EXPDT
*                                   CUKY_FIELD    = CUKYFIELD
*                                   QUAN_FIELD    = QUANFIELD
*                                   ZRATE         = ZRATE
*                                   ZQTY          = ZQTY
*                                   ZDISC_PER     = ZDISCPER
*                                   ZDISC_AMT     = ZDISCAMT
*                                   ZNET_AMT      = ZNETAMT
*                                   CANCEL_RSN    = CANCEL_RSN
*                                   REMARKS       = REMARKS
*                                   CANCEL        = CANCEL
*                                   CANDT         = CANDT
*                                   CANCELBY      = CANCELBY
**                                   display       = display
**                                   zadd          = zadd
*                                   ZCREATEDBY    = ZCREATEDBY
*                                   ZCREATEDAT    = ZCREATEDAT
*                                   ZCHNGDBY      = ZCHANGEDBY
*                                   ZCHNGDAT      = ZCHNGDAT
*                                   ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                   ZLASTCHANGED  = ZLASTCHANGED

        ).
        LOOP AT lt_phar_dritem INTO ls_phar_dritem.
          GET TIME STAMP FIELD lv_time.
          CLEAR ls_dritem_log.
          MOVE-CORRESPONDING ls_phar_dritem TO ls_dritem_log.
          ls_dritem_log-logid              = lv_number.
          ls_dritem_log-zchangedby         = sy-uname.
          ls_dritem_log-zchangeat          = lv_time.
          ls_dritem_log-changing_operation = 'DELETE'.
          APPEND ls_dritem_log TO lt_dritem_log.
        ENDLOOP.
        IF lt_dritem_log IS NOT INITIAL.
          INSERT zphar_dritm_log FROM TABLE @lt_dritem_log.
        ENDIF.
      ENDIF.
    ENDIF.

    """"""""""""""""""""""""""" End of: LOG Generation | Pritam Chattopadhyay """""""""""""""""""""""""""""""

  ENDMETHOD.



ENDCLASS.

CLASS lhc_zhims_i_phar_drug_itm DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.
    TYPES: tt_stock_item TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE
                              DEFAULT KEY.

    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    TYPES to_material_document_item TYPE tt_stock_item.
    TYPES: END OF ty_s_deep_create.

    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_drug_itm~calculatenetamt.
    METHODS netamtchild FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_drug_itm~netamtchild.
    METHODS setstlocation FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_drug_itm~setstlocation.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_phar_drug_itm RESULT result.
    METHODS quantity FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_drug_itm~quantity.
    METHODS phar_bill_print FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_drug_itm~phar_bill_print.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_phar_drug_itm RESULT result.

    METHODS checkdrugqty FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_drug_itm~checkdrugqty.
    METHODS cancelopd FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_drug_itm~cancelopd RESULT result.
    METHODS returnopd FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_drug_itm~returnopd .
*    METHODS refund FOR MODIFY
*      IMPORTING keys FOR ACTION zhims_i_phar_drug_itm~refund RESULT result.
*    METHODS get_instance_features FOR INSTANCE FEATURES
*      IMPORTING keys REQUEST requested_features FOR zhims_i_phar_drug_itm RESULT result.

*    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
*      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_phar_drug_itm RESULT result.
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

CLASS lhc_zhims_i_phar_drug_itm IMPLEMENTATION.

  METHOD calculatenetamt.

    DATA : it_pharbill TYPE STANDARD TABLE OF zhims_i_phar_bill WITH UNIQUE SORTED KEY key COMPONENTS zpatientid zpharbillno admid.
    it_pharbill = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING zpatientid = zpatientid zpharbillno = zpharbillno admid = admid ).

    MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
   ENTITY zhims_i_phar_bill
   EXECUTE recalcnetamt
   FROM CORRESPONDING #( keys ).
  ENDMETHOD.

  METHOD netamtchild.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2.

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
  ENTITY zhims_i_phar_bill BY \_drugitem
  FIELDS ( zrate zqty zdiscper  znetamt zdiscamt cukyfield )
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_drugs2).


    LOOP AT it_drugs2 INTO DATA(ls_item).

      IF ls_item-zqty IS NOT INITIAL.
        lv_total_amt = ( ls_item-zrate * ls_item-zqty ) .

      ELSE.
        lv_total_amt = 0.
      ENDIF.
      ls_item-zdiscamt = ( lv_total_amt * ( ls_item-zdiscper / 100 ) ).
      ls_item-znetamt = lv_total_amt - ls_item-zdiscamt.



      MODIFY ENTITY IN LOCAL MODE zhims_i_phar_drug_itm
         UPDATE FIELDS ( znetamt zdiscamt )
         WITH VALUE #( ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft
                         zdiscamt = ls_item-zdiscamt
                         znetamt = ls_item-znetamt
                     %control = VALUE #(
                    znetamt    = if_abap_behv=>mk-on
                    zdiscamt = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD setstlocation.

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
   ENTITY zhims_i_phar_bill BY \_drugitem
  ALL FIELDS
   WITH CORRESPONDING #( keys )
   RESULT DATA(it_drugs2).
    DATA(quan) = 'EA'.
    LOOP AT it_drugs2 INTO DATA(ls_item).
      IF  ls_item-quanfield = '0'.
        MODIFY ENTITY IN LOCAL MODE zhims_i_phar_drug_itm
                 UPDATE FIELDS ( quanfield )
                 WITH VALUE #( ( %key = ls_item-%key
                                 %is_draft = ls_item-%is_draft
                                 quanfield = quan
                             %control = VALUE #(
                            quanfield    = if_abap_behv=>mk-on

                           ) ) ) .
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD quantity.
    DATA report_error LIKE LINE OF reported-zhims_i_phar_drug_itm.
    DATA failed_error LIKE LINE OF failed-zhims_i_phar_drug_itm.
    DATA it_phar_item TYPE STANDARD TABLE OF zhims_i_phar_drug_itm .

    DATA lv_exqty TYPE i.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar)
      ENTITY zhims_i_phar_drug_itm ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar_item).

    MOVE-CORRESPONDING lt_phar_item TO it_phar_item.

    LOOP AT lt_phar_item INTO DATA(ls_phar_item)  .
      IF ls_phar_item-drugdes IS NOT INITIAL.
        DATA error_name TYPE sxco_ad_object_name.
        SELECT SINGLE * FROM zvh_phar_drug WHERE material = @ls_phar_item-drugbatch
                                             AND  batch = @ls_phar_item-batch
                                             AND storagelocation = @ls_phar_item-stlocation
                                             INTO @DATA(lv_stoc).
        LOOP AT lt_phar_item INTO DATA(ls_phar_item1) WHERE batch = ls_phar_item-batch
              AND drugdes = ls_phar_item-drugdes .
          DATA lv_net_qty TYPE i.
          lv_net_qty += ls_phar_item1-zqty.



        ENDLOOP.
        IF lv_net_qty GT lv_stoc-qty.
          error_name =  'Quantity'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       =  ls_phar_item1-drugdes   ).

          APPEND report_error  TO reported-zhims_i_phar_drug_itm.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | exceeded { ls_phar_item1-batch  } stock quantity | ).

          APPEND report_error  TO reported-zhims_i_phar_drug_itm.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_phar_drug_itm.
          CLEAR: failed_error.
          CLEAR: lv_net_qty.

        ELSEIF ls_phar_item-zqty IS INITIAL.
          error_name =  'Quantity'.
          error_label = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       =  ls_phar_item-drugdes  ).

          APPEND report_error  TO reported-zhims_i_phar_drug_itm.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | Quantity is initial | ).

          APPEND report_error  TO reported-zhims_i_phar_drug_itm.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_phar_drug_itm.
          CLEAR: failed_error.

        ENDIF.
        SORT it_phar_item BY drugbatch.
        LOOP AT it_phar_item INTO DATA(ls_pharitem) WHERE drugbatch = ls_phar_item-drugbatch AND batch = ls_phar_item-batch.
          DATA lv_count TYPE i.
          lv_count += 1.
          IF lv_count = 2.
            error_label = CONV string( '' ).
            failed_error-%key = ls_phar_item-%key.
            TRY.
                error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
              CATCH cx_root.
                error_label = error_name.
            ENDTRY.
            report_error-%msg = new_message_with_text(
                                                         severity = if_abap_behv_message=>severity-error
                                                         text       = | Duplicate { ls_pharitem-drugdes } Entry | ).

            APPEND report_error  TO reported-zhims_i_phar_drug_itm.
            CLEAR: report_error.
            APPEND failed_error TO failed-zhims_i_phar_drug_itm.
            CLEAR: failed_error.
          ENDIF.
        ENDLOOP.
        CLEAR : lv_count.
      ENDIF.
      CLEAR: lv_net_qty.
    ENDLOOP.







  ENDMETHOD.

  METHOD phar_bill_print.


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

  METHOD get_instance_features.
    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    SELECT SINGLE * FROM zphar_rcpt_itm
    WHERE  bill_no = @<ls_keys>-zpharbillno
    AND zpatient_id = @<ls_keys>-zpatientid
    INTO @DATA(lt_rcpt).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_drug_itm
      ALL  FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(lt_drug).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
     ENTITY zhims_i_phar_bill
     ALL  FIELDS
     WITH CORRESPONDING #( keys )
     RESULT DATA(lt_bill).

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
    WHERE appname = 'PHARMABILL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT lt_bill INTO DATA(ls_bill).
      LOOP AT lt_drug INTO DATA(ls_drug).

        APPEND VALUE #(
          %tky = ls_drug-%tky

          %field-batch = COND #( WHEN ls_drug-drugdes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
          %field-expdt = COND #( WHEN ls_drug-drugdes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
          %field-zrate = COND #( WHEN ls_drug-drugdes IS NOT INITIAL
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
         %field-zdiscper = COND #( WHEN ls_auth-discountflag = abap_false
                                         THEN if_abap_behv=>fc-f-read_only
                                         ELSE if_abap_behv=>fc-f-unrestricted )
           %update = COND #( WHEN (  ( ls_bill-zcuststatus = lv_ipdstat AND
                                          ls_bill-medmovdoc IS NOT INITIAL
                                          AND ls_bill-zpharbillno NE 'PH10018968' )
                                        OR
                                        ( ls_bill-zcuststatus NE lv_ipdstat AND
                                         ls_bill-so IS NOT INITIAL ) )
                                        THEN if_abap_behv=>fc-o-disabled
                                        ELSE if_abap_behv=>fc-o-enabled )
           %delete = COND #( WHEN (  ( ls_bill-zcuststatus = lv_ipdstat AND
                                          ls_bill-medmovdoc IS NOT INITIAL )
                                        OR
                                        ( ls_bill-zcuststatus NE lv_ipdstat AND
                                         ls_bill-so IS NOT INITIAL ) )
                                        THEN if_abap_behv=>fc-o-disabled
                                        ELSE if_abap_behv=>fc-o-enabled )
           %action-cancelopd  = COND #( WHEN ls_drug-cancel_rsn IS INITIAL
                                          AND ls_bill-so IS INITIAL
                                          AND ls_drug-%is_draft = if_abap_behv=>mk-off
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
          %action-returnopd  = COND #( WHEN ls_drug-cancel IS INITIAL
                                          AND lt_rcpt IS INITIAL
                                          AND ls_bill-so IS NOT INITIAL
                                          AND ls_drug-%is_draft = if_abap_behv=>mk-off
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )

                    ) TO result.
        CLEAR: ls_drug.
      ENDLOOP.
      CLEAR : ls_bill, lt_rcpt.
    ENDLOOP.
  ENDMETHOD.

  METHOD checkdrugqty.
    DATA report_error LIKE LINE OF reported-zhims_i_phar_drug_itm.
*    DATA failed_error LIKE LINE OF failed-zhims_i_phar_bill.
    DATA lv_exqty TYPE i.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar)
      ENTITY zhims_i_phar_drug_itm ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_phar_item).

    LOOP AT lt_phar_item INTO DATA(ls_phar_item)  .

      DATA error_name TYPE sxco_ad_object_name.
      IF ls_phar_item-batch IS NOT INITIAL.
        SELECT SINGLE * FROM zvh_phar_drug WHERE material = @ls_phar_item-drugbatch
                                             AND  batch = @ls_phar_item-batch
                                             AND storagelocation = @ls_phar_item-stlocation
                                             INTO @DATA(lv_stoc).
        LOOP AT lt_phar_item INTO DATA(ls_phar_item1) WHERE batch = ls_phar_item-batch
                                                      AND drugdes = ls_phar_item-drugdes .
          DATA lv_net_qty TYPE i.
          lv_net_qty += ls_phar_item1-zqty.

        ENDLOOP.
        IF lv_net_qty GT lv_stoc-qty.
          error_name =  'Quantity'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |ZQTY| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | exceeded stock quantity | ).
          APPEND report_error  TO reported-zhims_i_phar_drug_itm.
          CLEAR lv_net_qty.
        ENDIF.
        CLEAR lv_net_qty.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD cancelopd.
    DATA : cancel TYPE zhims_i_phar_drug_itm-cancel.
    DATA : cancel_rsn TYPE zhims_i_phar_drug_itm-cancel_rsn.
    DATA : remarks TYPE zhims_i_phar_drug_itm-remarks.

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY  zhims_i_phar_drug_itm
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_opddrug).
    DATA(lt_keys) = keys.


    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(valid_date).

    LOOP AT lt_keys INTO DATA(wa_opdkeys).
      cancel = 'CANCEL'.
      cancel_rsn = wa_opdkeys-%param-cancel_reson.
      remarks = wa_opdkeys-%param-remarks.

      MODIFY ENTITY IN LOCAL MODE zhims_i_phar_drug_itm
         UPDATE FIELDS ( cancel cancel_rsn remarks candt cancelby canceltime )
         WITH VALUE #( FOR ls_item IN it_opddrug (
                         %key = wa_opdkeys-%key
                         %is_draft = wa_opdkeys-%is_draft
                         cancel = cancel
                         cancel_rsn   = cancel_rsn
                         remarks   = remarks
                         candt     = valid_date
                         cancelby  = username
                         canceltime = systime
                     %control = VALUE #(

                    cancel   = if_abap_behv=>mk-on
                    cancel_rsn   = if_abap_behv=>mk-on
                    remarks   = if_abap_behv=>mk-on
                    candt     = if_abap_behv=>mk-on
                    cancelby  = if_abap_behv=>mk-on
                    canceltime = if_abap_behv=>mk-on

                   ) ) ) .
      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
      EXECUTE recancelnetamt
      FROM CORRESPONDING #( keys ).
    ENDLOOP.
  ENDMETHOD.

  METHOD returnopd.
    DATA : returned TYPE zhims_i_phar_drug_itm-returned.
    DATA : return_rsn TYPE zhims_i_phar_drug_itm-return_rsn.
    DATA : remarks TYPE zhims_i_phar_drug_itm-remarks.
    DATA: ls_stock_data     TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    DATA: lt_stock_item_data TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE DEFAULT KEY.
    DATA: ls_stock_item_data TYPE ymaterial_document_scom=>tys_a_material_document_item_t.
    DATA: reported_so  LIKE LINE OF reported-zhims_i_phar_drug_itm,
          failed_error LIKE LINE OF failed-zhims_i_phar_drug_itm,
          lv_rfstatus  TYPE c LENGTH 10.
    DATA : lt_keys LIKE keys.
    lt_keys = keys.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY  zhims_i_phar_drug_itm
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_opddrug).


    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(sys_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.
    ls_stock_data-document_date = CONV datn( sys_date ).
    ls_stock_data-posting_date = CONV datn( sys_date ).
    ls_stock_data-goods_movement_code = '05'.


    LOOP AT lt_opddrug ASSIGNING FIELD-SYMBOL(<fs_phar_item>).
      ls_stock_data-reference_document = <fs_phar_item>-zpharbillno.
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @<fs_phar_item>-zpatientid
          INTO @DATA(lv_location).

      IF lv_location EQ 'KOLKATA'.
        ls_stock_item_data-plant = 'KL01'.
        ls_stock_item_data-storage_location = 'KLOP'.
      ELSEIF lv_location EQ 'SILIGURI'.
        ls_stock_item_data-plant = 'SL01'.
        ls_stock_item_data-storage_location = 'SLOP'.
      ENDIF.

      ls_stock_item_data-material = <fs_phar_item>-drugbatch.
      ls_stock_item_data-quantity_in_entry_unit = <fs_phar_item>-zqty.
      ls_stock_item_data-goods_movement_type = '501'.
      DATA(lv_amount) = <fs_phar_item>-zrate. " Example input

      IF frac( lv_amount ) = 0.
        DATA(lv_char_amount) = |{ trunc( lv_amount ) }|.
      ELSE.
        lv_char_amount = |{ lv_amount }|.
      ENDIF.
      ls_stock_item_data-material_document_item_tex = lv_char_amount.


      ls_stock_item_data-batch = <fs_phar_item>-batch.
      ls_stock_item_data-entry_unit = <fs_phar_item>-quanfield.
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
                         text = |Medicine return { result-material_document } has been done .| ).
      APPEND reported_so TO reported-zhims_i_phar_drug_itm.
    ENDIF.
    IF lv_error IS NOT INITIAL.
      CLEAR : reported_so.
      reported_so-%msg = new_message_with_text(
                           severity = if_abap_behv_message=>severity-error
                           text = lv_error ).
      APPEND reported_so TO reported-zhims_i_phar_drug_itm.
      reported_so-%msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text = |Medicine has not returned.| ).
      APPEND reported_so TO reported-zhims_i_phar_drug_itm.
    ENDIF.

    LOOP AT lt_opddrug ASSIGNING FIELD-SYMBOL(<fs_opd_item>).
      return_rsn = lt_keys[ 1 ]-%param-return_reson.
      remarks = result-material_document.
      returned = 'RETURN'.
      MODIFY ENTITY IN LOCAL MODE zhims_i_phar_drug_itm
          UPDATE FIELDS ( returned return_rsn remarks returntime returnby  )
          WITH VALUE #(  (
                          %key = <fs_opd_item>-%key
                          %is_draft = <fs_opd_item>-%is_draft
                          returned   = returned
                          return_rsn   = return_rsn
                          remarks     = remarks
                          returntime  = systime
                          returnby    = username

                      %control = VALUE #(

                    returned    = if_abap_behv=>mk-on
                    return_rsn  = if_abap_behv=>mk-on
                    remarks     =  if_abap_behv=>mk-on
                    returntime  =  if_abap_behv=>mk-on
                    returnby    =  if_abap_behv=>mk-on

                    ) ) ) .
      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
      EXECUTE returnnetamt
      FROM CORRESPONDING #( keys ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.




CLASS lhc_zhims_i_phar_bill DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 10000000,
               c_max  TYPE i VALUE 19999999,
               c_code TYPE char03 VALUE 'PH'.

    DATA : lv_storage TYPE zhims_i_phar_bill-stlocation.
    DATA: comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
          service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SALESORDER_REST'.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_phar_bill RESULT result.
    METHODS gen_bill_no FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~gen_bill_no.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_phar_bill RESULT result.

    METHODS dynamicui FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_bill~dynamicui RESULT result.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~mandatory_field_check.
    METHODS recalcnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_bill~recalcnetamt.
    METHODS posting FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~posting.
    METHODS submitinvoice FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_bill~submitinvoice.
    METHODS set_date_time FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_bill~set_date_time.
    METHODS bill_settlement FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_bill~bill_settlement.
*    METHODS earlynumbering_cba_rcpt FOR NUMBERING
*      IMPORTING entities FOR CREATE zhims_i_phar_bill\_rcpt.

    METHODS ipd_phar_billhead FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~ipd_phar_billhead.
    METHODS latest_id FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_bill~latest_id.
*    METHODS recaldueamt FOR MODIFY
*      IMPORTING keys FOR ACTION zhims_i_phar_bill~recaldueamt.
*    METHODS checkrcptamt FOR VALIDATE ON SAVE
*      IMPORTING keys FOR zhims_i_phar_bill~checkrcptamt.
    METHODS opd_payername FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_bill~opd_payername.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_phar_bill RESULT result.
    METHODS stockdeduct FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~stockdeduct.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_bill~print RESULT result.
    METHODS recancelnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_bill~recancelnetamt.
    METHODS empty_netamount FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~empty_netamount.
    METHODS setbed FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_phar_bill~setbed.
    METHODS returnnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_phar_bill~returnnetamt.
    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE zhims_i_phar_bill.
    METHODS api_integration FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_phar_bill~api_integration.





    METHODS earlynumbering_create_bill_no FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_phar_bill.
    METHODS earlynumbering_create_item FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_phar_bill\_drugitem.
    METHODS earlynumbering_create_itemipd FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_phar_bill\_drugitemipd.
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

CLASS lhc_zhims_i_phar_bill IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create_item.
    SELECT zpatientid AS pat_id, itmno AS slno, zpharbillno AS bill_no FROM zphr_drug_draft
      FOR ALL ENTRIES IN @entities
      WHERE zpharbillno = @entities-zpharbillno
       INTO TABLE @DATA(lt_tab_draft).


    SELECT zpatient_id AS pat_id, zphar_bill_no AS bill_no, itm_no AS slno FROM zphr_drug_itm
  FOR ALL ENTRIES IN @entities
  WHERE zphar_bill_no = @entities-zpharbillno
   INTO TABLE @DATA(lt_tab_db).

    DATA lv_itemno TYPE zphr_drug_itm-itm_no.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
      SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
         WHERE bill_no = @ls_final_key-zpharbillno
         INTO @DATA(lv_itemno_db) .

      SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
      WHERE  bill_no = @ls_final_key-zpharbillno
      INTO @DATA(lv_itemno_draft) .

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          IF lv_itemno_draft IS NOT INITIAL AND lv_itemno_draft GT lv_itemno_db .
            lv_itemno = lv_itemno_draft + 1.
          ELSE.
            lv_itemno = lv_itemno_db + 1.
          ENDIF.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-itmno = lv_itemno.
        ls_item-zpatientid = ls_final_key-zpatientid.
*        ls_item-Stlocation = lv_stlocation.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_phar_drug_itm.

      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_create_itemipd.

    SELECT zpatientid AS pat_id, itmno AS slno, zpharbillno AS bill_no FROM zphr_drug_ipdt
      FOR ALL ENTRIES IN @entities
      WHERE zpharbillno = @entities-zpharbillno
       AND zpatientid = @entities-zpatientid
      AND admid      = @entities-admid
       INTO TABLE @DATA(lt_tab_draft).

    SELECT zpatient_id AS pat_id, zphar_bill_no AS bill_no, itm_no AS slno FROM zphr_drug_itm
  FOR ALL ENTRIES IN @entities
  WHERE zphar_bill_no = @entities-zpharbillno
*     AND zpatient_id = @entities-zpatientid
*     AND adm_id      = @entities-admid
   INTO TABLE @DATA(lt_tab_db).
    DATA lv_itemno TYPE zphr_drug_itm-itm_no.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
         WHERE bill_no = @ls_final_key-zpharbillno
         INTO @DATA(lv_itemno_db) .


      SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
      WHERE  bill_no = @ls_final_key-zpharbillno
      INTO @DATA(lv_itemno_draft) .

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        IF ls_item-%is_draft = if_abap_behv=>mk-on.
          IF lv_itemno_draft IS NOT INITIAL AND lv_itemno_draft GT lv_itemno_db .
            lv_itemno = lv_itemno_draft + 1.
          ELSE.
            lv_itemno = lv_itemno_db + 1.
          ENDIF.
        ELSE.
          lv_itemno = lv_itemno_db + 1.
          lv_itemno_db += 1.
        ENDIF.
        ls_item-itmno = lv_itemno.
        ls_item-zpatientid = ls_final_key-zpatientid.
*        ls_item-admid = lv_ipd_id.
*        ls_item-Stlocation = lv_stlocation.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_ipd_phar_drug.

      ENDLOOP.
      CLEAR : lv_itemno_db.
    ENDLOOP.


  ENDMETHOD.

  METHOD earlynumbering_create_bill_no.     "Pharmacy Bill No.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_bill, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_bill,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_bill.


    LOOP AT entities INTO DATA(entity).

      DATA lv_stlocation TYPE char13.
      SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
      SORT: lt_cust_status BY value_position.
      DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
      DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
      DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
      DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.
      SELECT FROM zvh_customerlocation FIELDS value_position, value_low INTO TABLE @DATA(lt_location).
      SORT: lt_location BY value_position.
      DATA(lv_kol) = lt_location[ 1 ]-value_low.
      DATA(lv_sili) = lt_location[ 2 ]-value_low.

      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @entity-zpatientid
      INTO   @DATA(lv_location).

      IF entity-zcuststatus = lv_ipdstat AND lv_location = lv_kol.
        lv_stlocation = 'KLIP'.
        SELECT MAX( admissionid ) FROM zipd_adm_vh WHERE uhid = @entity-zpatientid
       INTO @DATA(lv_ipdid).
        SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @lv_ipdid INTO @DATA(ls_discharge).
      ELSEIF ( entity-zcuststatus = lv_opdstat
      OR entity-zcuststatus = lv_extstat
      OR entity-zcuststatus = lv_regstat )
      AND lv_location = lv_kol .
        lv_stlocation = 'KLOP'.
      ELSEIF entity-zcuststatus = lv_ipdstat AND lv_location = lv_sili.
        lv_stlocation = 'SLIP'.
        SELECT MAX( admissionid ) FROM zipd_adm_vh WHERE uhid = @entity-zpatientid
      INTO @lv_ipdid.
      ELSEIF ( entity-zcuststatus = lv_opdstat
     OR entity-zcuststatus = lv_extstat
     OR entity-zcuststatus = lv_regstat )
     AND lv_location = lv_sili .
        lv_stlocation = 'SLOP'.
      ENDIF.
      lv_storage  = lv_stlocation.
      IF entity-zcuststatus = lv_extstat.
        SELECT SINGLE customerid FROM zpatient_reg WHERE zfname = 'EXTERNAL'
        INTO @DATA(lv_extid).
        entity-zpatientid = lv_extid.
      ELSE.
        entity-zpatientid = entity-zpatientid.
      ENDIF.
      SELECT MAX( zphar_bill_no ) FROM zpharmacy_bill INTO @DATA(max_ph_bill).


      SELECT SINGLE MAX( zpharbillno ) FROM zphar_bill_draft INTO @DATA(max_ph_bill_dt).
      DATA(id_max) = CONV i( max_ph_bill+2(8) ).
      DATA(id_max1) = CONV i( max_ph_bill_dt+2(8) ).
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
          IF ls_discharge IS INITIAL.
            entity-zpharbillno = |{ c_code }|  && |{ id_max }| .
            entity-stlocation = lv_stlocation.
            entity-admid = lv_ipdid.

            APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_phar_bill.
          ENDIF.
        ELSE.

          DATA: lv_object TYPE c LENGTH 10  VALUE  'ZPHR_BILL'.
          DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
          DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
                lv_year     TYPE n LENGTH 4 VALUE 2025.

          DATA: lv_number            TYPE n LENGTH 20,
                lv_returned_quantity TYPE n LENGTH 20.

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
              entity-zpharbillno = |{ c_code }|  && |{ lv_number }| .
              entity-stlocation = lv_stlocation.
              entity-admid = lv_ipdid.

              APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft  %key = entity-%key ) TO mapped-zhims_i_phar_bill.


            CATCH cx_number_ranges INTO DATA(lr_error).

          ENDTRY.

        ENDIF.

      ENDIF.

    ENDLOOP.
    CLEAR id_max.
    CLEAR lv_ipdid.

  ENDMETHOD.


  METHOD gen_bill_no.
    DATA(test) = abap_true.
  ENDMETHOD.

  METHOD get_instance_features.
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.
**********************************************************************
*** For Based On
    SELECT FROM zvh_basedon FIELDS value_position, text INTO TABLE @DATA(lt_basedon).
    SORT lt_basedon BY value_position.
    DATA(lv_hims) = lt_basedon[ 1 ]-text.
    DATA(lv_manual) = lt_basedon[ 2 ]-text.
**********************************************************************

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARMABILL'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    ALL  FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(lt_custstatus).
    LOOP AT lt_custstatus INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @ls_custstatus-zipdpatientid
      INTO @DATA(ls_discharge).
      SELECT SINGLE * FROM zpharmacy_bill
       WHERE zpatient_id = @ls_custstatus-zpatientid
       AND zphar_bill_no = @ls_custstatus-zpharbillno
       AND adm_id = @ls_custstatus-admid
       AND stlocation = @ls_custstatus-stlocation INTO @DATA(bill_db).
      APPEND VALUE #(
        %tky = ls_custstatus-%tky

*        %assoc-_rcpt = COND #( WHEN ls_custstatus-zdueamt LE 0
*                                OR ls_custstatus-zcuststatus = lv_ipdstat
*                                       THEN if_abap_behv=>fc-o-disabled
*                                       ELSE if_abap_behv=>fc-o-enabled )
       %action-edit  = COND #( WHEN (     ls_auth-updateflag = abap_true
                                        AND ls_custstatus-medmovdoc IS INITIAL
                                        AND  ls_custstatus-so IS INITIAL )

                                        OR  bill_db IS INITIAL
                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )
         %update = COND #( WHEN (     ls_auth-updateflag = abap_true
                                        AND ls_custstatus-medmovdoc IS INITIAL
                                        AND  ls_custstatus-so IS INITIAL )

                                        OR  bill_db IS INITIAL

                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )

        %field-zeffdate = COND #( WHEN ls_custstatus-zcuststatus = lv_ipdstat
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
*           %field-zefftime = COND #( WHEN ls_custstatus-zcuststatus = lv_ipdstat
*                                       THEN if_abap_behv=>fc-f-mandatory
*                                       ELSE if_abap_behv=>fc-f-read_only )
        %field-zmanualbillno = COND #( WHEN ls_custstatus-zbasedon = lv_manual
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %action-submitinvoice = COND #( WHEN
                                       ( (   ( ls_custstatus-zcuststatus = lv_ipdstat AND
                                          ls_custstatus-medmovdoc IS NOT INITIAL )
                                        OR
                                        ( ls_custstatus-zcuststatus NE lv_ipdstat AND
                                         ls_custstatus-so IS NOT INITIAL ) )
                                       OR
                                        (   ls_custstatus-%is_draft = if_abap_behv=>mk-on  )
                                       OR ls_custstatus-znetamt LE 0 )

                                        THEN if_abap_behv=>fc-o-disabled
                                        ELSE if_abap_behv=>fc-o-enabled )
        %field-zopdpatientid =  COND #( WHEN ls_custstatus-zcuststatus = lv_opdstat
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
         %field-patname =  COND #( WHEN ls_custstatus-zcuststatus = lv_extstat
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
          %field-address =  COND #( WHEN ls_custstatus-zcuststatus = lv_extstat
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
          %field-mobile =  COND #( WHEN ls_custstatus-zcuststatus = lv_extstat
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
          %field-pincode =  COND #( WHEN ls_custstatus-zcuststatus = lv_extstat
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
          %assoc-_drugitem = COND #( WHEN ls_custstatus-zcuststatus = lv_opdstat
                                     OR ls_custstatus-zcuststatus = lv_regstat
                                     OR ls_custstatus-zcuststatus = lv_extstat
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
          %assoc-_drugitemipd = COND #( WHEN ls_custstatus-zcuststatus = lv_ipdstat
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )



                  ) TO result.
    ENDLOOP.



  ENDMETHOD.

  METHOD dynamicui.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_phar_bill.
    DATA reported_patient LIKE LINE OF reported-zhims_i_phar_bill.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_phar_bill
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_phar_bill.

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

          APPEND reported_patient  TO reported-zhims_i_phar_bill.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD recalcnetamt.

    TYPES: BEGIN OF ty_total,
             rcpt      TYPE zhims_i_phar_bill-zrcptamt,
             netprice  TYPE zhims_i_phar_bill-znetamt,
             discprice TYPE zhims_i_phar_bill-zdiscamt,
             cuky      TYPE zhims_i_phar_bill-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .

    DATA: lv_netprice   TYPE zhims_i_phar_bill-znetamt,
          lv_discprice  TYPE zhims_i_phar_bill-zdiscamt,
          lv_grossprice TYPE zhims_i_phar_bill-zgrossamt,
          lv_rcpt       TYPE zhims_i_phar_bill-zrcptamt,
          lv_cuky       TYPE zhims_i_phar_bill-cukyfield.


    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    FIELDS ( cukyfield )
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitem
    FIELDS ( stlocation zrate zqty zdiscper  znetamt zdiscamt cukyfield cancel_rsn )
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_drugs).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitemipd
    FIELDS ( stlocation zrate zqty zdiscper  znetamt zdiscamt cukyfield cancel_rsn )
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_drugsipd).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

*    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
*    ENTITY zhims_i_phar_bill BY \_rcpt
*    ALL FIELDS
*    WITH CORRESPONDING #( it_bills )
*    RESULT DATA(it_rcpt).

    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
      IF <wa_bills>-zeffdate IS INITIAL.
        <wa_bills>-zeffdate = sys_date.
        <wa_bills>-zefftime = systime_local.
      ENDIF.
*
      LOOP AT it_drugs ASSIGNING FIELD-SYMBOL(<wa_drugs>)
                                 USING KEY entity
                                 WHERE zpatientid = <wa_bills>-zpatientid
                                 AND zpharbillno = <wa_bills>-zpharbillno
                                 AND admid = <wa_bills>-admid
                                 AND (   stlocation = 'KLOP' OR stlocation = 'SLOP' )
                                 AND cancel_rsn IS INITIAL.

        APPEND VALUE #(   netprice = <wa_drugs>-znetamt discprice = <wa_drugs>-zdiscamt cuky = <wa_drugs>-cukyfield )
        TO lt_total.
      ENDLOOP.
      LOOP AT it_drugsipd ASSIGNING FIELD-SYMBOL(<wa_drugsipd>)
                           USING KEY entity
                           WHERE zpatientid = <wa_bills>-zpatientid
                           AND zpharbillno = <wa_bills>-zpharbillno
                           AND admid = <wa_bills>-admid
                           AND (   stlocation = 'KLIP' OR stlocation = 'SLIP' )
                           AND cancel_rsn IS INITIAL.

        APPEND VALUE #(   netprice = <wa_drugsipd>-znetamt discprice = <wa_drugsipd>-zdiscamt cuky = <wa_drugsipd>-cukyfield )
        TO lt_total.
      ENDLOOP.
*      LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_rcpt>)
*                        USING KEY entity
*                        WHERE zpatientid = <wa_bills>-zpatientid
*                        AND zpharbillno = <wa_bills>-zpharbillno
*                        AND admid = <wa_bills>-admid
*                        .
*
*        APPEND VALUE #(   rcpt = <wa_rcpt>-zamt  cuky = <wa_rcpt>-cuky )
*        TO lt_total.
*      ENDLOOP.
      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netprice  += <ls_total>-netprice.
        lv_discprice += <ls_total>-discprice.
        lv_rcpt += <ls_total>-rcpt.
        <wa_bills>-cukyfield = <ls_total>-cuky.

      ENDLOOP.

      <wa_bills>-znetamt  = lv_netprice.
      <wa_bills>-zdiscamt = lv_discprice.
      <wa_bills>-zdueamt  = lv_netprice - lv_rcpt.
      <wa_bills>-zgrossamt = lv_netprice + lv_discprice.
      <wa_bills>-zrcptamt = lv_rcpt.
      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
      UPDATE FIELDS ( znetamt zdiscamt zgrossamt zrcptamt cukyfield zdueamt zeffdate )
      WITH CORRESPONDING #( it_bills ).


    ENDLOOP.



  ENDMETHOD.

  METHOD posting.

  ENDMETHOD.


  METHOD submitinvoice.
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.
    DATA(obj_deli) = NEW zcl_delivery_api(  ).
    DATA(obj_so) = NEW zcl_so_api_pharmacy(  ).
    DATA(obj_pgi) = NEW zcl_pgi_api(  ).
    DATA(obj_inv_post) = NEW zcl_inv_posting(  ).
    DATA(obj_stock) = NEW zcl_stock_transfer(  ).
    DATA: ls_deli_data TYPE ypharmacy_bill_scom=>tys_a_outb_delivery_header_typ.
    DATA: ls_deli_to_pgi TYPE ypharmacy_bill_scom=>tys_a_outb_delivery_header_typ.
    DATA: lt_deli_item TYPE TABLE OF ypharmacy_bill_scom=>tys_a_outb_delivery_item_type,
          ls_deli_item TYPE ypharmacy_bill_scom=>tys_a_outb_delivery_item_type.
    DATA: reported_so LIKE LINE OF reported-zhims_i_phar_bill.
    DATA: reported_med LIKE LINE OF reported-zhims_i_phar_bill.
    DATA: reported_pgi LIKE LINE OF reported-zhims_i_phar_bill.
    DATA: reported_deli LIKE LINE OF reported-zhims_i_phar_bill.
    DATA: failed_so LIKE LINE OF failed-zhims_i_phar_bill.
    DATA: failed_med LIKE LINE OF failed-zhims_i_phar_bill.
    DATA: failed_pgi LIKE LINE OF failed-zhims_i_phar_bill.
    DATA: failed_deli LIKE LINE OF failed-zhims_i_phar_bill.

    DATA: ls_so_data TYPE zopd_bill_scom=>tys_a_sales_order_type.
    DATA: ls_item_data TYPE zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA: lt_item_data TYPE TABLE OF zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA: lt_partner TYPE TABLE OF zopd_bill_scom=>tys_a_sales_order_header_par_2. "16.04.2026
    DATA: ls_partner TYPE  zopd_bill_scom=>tys_a_sales_order_header_par_2. "16.04.2026
    DATA: lt_schedule_data TYPE TABLE OF zopd_bill_scom=>tys_a_sales_order_schedule_l_2.
    DATA: ls_schedule_data TYPE zopd_bill_scom=>tys_a_sales_order_schedule_l_2.

    DATA: ls_stock_data     TYPE ymaterial_document_scom=>tys_a_material_document_head_2.
    DATA: lt_stock_item_data TYPE STANDARD TABLE OF ymaterial_document_scom=>tys_a_material_document_item_t WITH NON-UNIQUE DEFAULT KEY.
    DATA: ls_stock_item_data TYPE ymaterial_document_scom=>tys_a_material_document_item_t.

    DATA: ls_bp_sales TYPE zbp_masterdata.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).


    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_posting_bill_hdr)

    ENTITY zhims_i_phar_bill BY \_drugitem
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_posting_bill_item)

    ENTITY zhims_i_phar_bill BY \_drugitemipd
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_posting_bill_item_ipd).

    DATA(lv_uhid) = lt_posting_bill_hdr[ 1 ]-zpatientid.
    DATA(lv_cust_status) = lt_posting_bill_hdr[ 1 ]-zcuststatus.
    SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @lv_uhid
    INTO @DATA(lv_location).

*    SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND distchannel = 'OP'
*    INTO @DATA(ls_bp_sales).
    DATA : ls_bp_company TYPE  zbp_masterdata.
    IF lv_cust_status EQ lv_ipdstat.

      SELECT SINGLE * FROM zbp_masterdata WHERE  location  = @lv_location AND role = 'CRM000' AND division = 'PH' AND distchannel EQ 'IP'
       INTO @ls_bp_company.
    ELSEIF lv_cust_status EQ lv_opdstat.
      SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND division = 'PH' AND distchannel EQ 'OP'
      INTO @ls_bp_company.
    ELSEIF lv_cust_status EQ lv_extstat.

      SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND division = 'PH' AND distchannel EQ 'OP'
       INTO @ls_bp_company.
    ELSEIF lv_cust_status EQ lv_regstat.

      SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND division = 'PH' AND distchannel EQ 'OP'
       INTO @ls_bp_company.
    ENDIF.



************************* For Posting ****************************
    IF lv_cust_status EQ lv_ipdstat.

      ls_stock_data-document_date = CONV datn( sys_date ).
      ls_stock_data-posting_date = CONV datn( sys_date ).
      ls_stock_data-goods_movement_code = '03'.
      ls_stock_data-reference_document = lt_posting_bill_hdr[ 1 ]-zipdpatientid.

      LOOP AT lt_posting_bill_item_ipd ASSIGNING FIELD-SYMBOL(<fs_stock_item>) WHERE cancel_rsn IS INITIAL .
        IF <fs_stock_item>-expdt  GE sys_date.

          IF lv_location = 'SILIGURI'.
            SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_stock_item>-drugbatch AND plant = 'SL01' INTO @DATA(ls_profit).
            SELECT SINGLE costcenter FROM i_costcenter WHERE profitcenter = @ls_profit-profitcenter INTO @DATA(lv_cost).
            IF lv_cost IS INITIAL.
              lv_cost = '3012101100'.
            ENDIF.
            ls_stock_item_data-plant = 'SL01'.
            ls_stock_item_data-cost_center = lv_cost.

          ELSE.
            SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_stock_item>-drugbatch AND plant = 'KL01' INTO @ls_profit.
            SELECT SINGLE costcenter FROM i_costcenter WHERE profitcenter = @ls_profit-profitcenter INTO @lv_cost.
            IF lv_cost IS INITIAL.
              lv_cost = '2012101100'.
            ENDIF.
            ls_stock_item_data-plant = 'KL01'.
            ls_stock_item_data-cost_center = lv_cost.
          ENDIF.
*        ls_stock_item_data-plant = 'KL01'.
          ls_stock_item_data-storage_location = <fs_stock_item>-stlocation.
          ls_stock_item_data-material = <fs_stock_item>-drugbatch.
          ls_stock_item_data-goods_movement_type = '201'.
          ls_stock_item_data-quantity_in_entry_unit = <fs_stock_item>-zqty.
          ls_stock_item_data-batch = <fs_stock_item>-batch.
          ls_stock_item_data-entry_unit = <fs_stock_item>-quanfield.
*        ls_stock_item_data-issuing_or_receiving_plant = 'KL01'.
*        ls_stock_item_data-issuing_or_receiving_stora = 'KLIP'.
*        ls_stock_item_data-issg_or_rcvg_material = '37'.
*        ls_stock_item_data-issg_or_rcvg_batch = 'BD100'.
*        ls_stock_item_data-cost_center = '2012101100'.

          APPEND ls_stock_item_data TO lt_stock_item_data.
          CLEAR: ls_stock_item_data, ls_profit, lv_cost.
        ELSE.
          CLEAR : reported_med.
          reported_med-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text = |Medicine is Already expired| ).
          APPEND reported_med TO reported-zhims_i_phar_bill.
          reported_med-%msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text = |Check { <fs_stock_item>-drugdes }| ).
          APPEND reported_med TO reported-zhims_i_phar_bill.
          RETURN.
        ENDIF.
      ENDLOOP.

      TRY.
          DATA lv_error TYPE string.
          DATA(lv_response_stock) = obj_stock->stocktransfer(
          EXPORTING
          ls_stock_data = ls_stock_data
                            lt_stock_item_data = lt_stock_item_data
           IMPORTING
           lv_error = lv_error

           ).
          IF lv_response_stock-material_document IS NOT INITIAL.
            CLEAR : reported_so.
            reported_med-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text = |Medicine issued { lv_response_stock-material_document } has been Posted.| ).
            APPEND reported_med TO reported-zhims_i_phar_bill.
            DATA(indent_cond) = 'DONE'.
            MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
            ENTITY zhims_i_phar_bill
            UPDATE FIELDS ( medmovdoc indentcond zefftime )
             WITH
             VALUE #(  FOR ls_hdr  IN lt_posting_bill_hdr (
             %key = ls_hdr-%key
             %is_draft  = ls_hdr-%is_draft
             medmovdoc  = lv_response_stock-material_document
             indentcond = indent_cond
             zefftime   = systime_local
             %control-indentcond = if_abap_behv=>mk-on
             %control-medmovdoc  = if_abap_behv=>mk-on
             %control-zefftime   = if_abap_behv=>mk-on ) ).
          ENDIF.
          IF lv_error IS NOT INITIAL.
            CLEAR : reported_med.
            reported_med-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = lv_error ).
            APPEND reported_med TO reported-zhims_i_phar_bill.
            reported_med-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text = |Medicine has not issued.| ).
            APPEND reported_med TO reported-zhims_i_phar_bill.
*            failed_med-%key = <fs_hdr>-%key.
*              APPEND failed_med-%key TO failed-zhims_i_phar_bill.
*              CLEAR: failed_med-%key.
          ENDIF.
        CATCH cx_static_check INTO DATA(lx_static_stock).
          "handle exception
      ENDTRY.

    ELSE.
      LOOP AT lt_posting_bill_hdr ASSIGNING FIELD-SYMBOL(<fs_hdr>) .
        ls_so_data-sales_order_type = 'OR'.
        IF lv_cust_status EQ lv_opdstat.
          SELECT SINGLE newuhid FROM zpatient_reg WHERE customerid = @<fs_hdr>-zpatientid INTO @DATA(lv_newuhid).
          IF lv_newuhid IS NOT INITIAL.
            ls_so_data-sold_to_party = lv_newuhid.
          ELSE.
            ls_so_data-sold_to_party = <fs_hdr>-zpatientid.
          ENDIF.
          """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""16.04.2026
          IF <fs_hdr>-zopdpatientid IS NOT INITIAL.
            SELECT SINGLE payeruhid FROM zopd_bill WHERE opd_bill = @<fs_hdr>-zopdpatientid INTO @DATA(lv_payeruhid).
            ls_partner-partner_function = 'RE'.
            ls_partner-customer         = lv_payeruhid.
            APPEND ls_partner TO lt_partner.

            CLEAR ls_partner.

            " Payer (RG)
            ls_partner-partner_function = 'RG'.
            ls_partner-customer         = lv_payeruhid.
            APPEND ls_partner TO lt_partner.
            """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
          ELSE.
            CLEAR : reported_med.
            reported_med-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = |Select The OPD ID First.| ).
            APPEND reported_med TO reported-zhims_i_phar_bill.

            RETURN.
          ENDIF.
          SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND distchannel = 'OP'
          INTO CORRESPONDING FIELDS OF @ls_bp_sales.
        ELSEIF lv_cust_status EQ lv_extstat.
          ls_so_data-sold_to_party = <fs_hdr>-zpatientid.
          SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND distchannel = 'OP'
          INTO CORRESPONDING FIELDS OF @ls_bp_sales.
        ELSEIF lv_cust_status EQ lv_regstat.
          SELECT SINGLE newuhid FROM zpatient_reg WHERE customerid = @<fs_hdr>-zpatientid INTO @lv_newuhid.
          IF lv_newuhid IS NOT INITIAL.
            ls_so_data-sold_to_party = lv_newuhid.
          ELSE.
            ls_so_data-sold_to_party = <fs_hdr>-zpatientid.
          ENDIF.

          SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND distchannel = 'OP'
          INTO CORRESPONDING FIELDS OF @ls_bp_sales.
        ENDIF.
        ls_so_data-sales_organization = ls_bp_sales-salesorg.
        ls_so_data-distribution_channel = ls_bp_sales-distchannel.
        ls_so_data-organization_division = ls_bp_sales-division.
        ls_so_data-sales_order_date = CONV datn( sys_date ).
        ls_so_data-purchase_order_by_customer = <fs_hdr>-zpharbillno.
        ls_so_data-customer_purchase_order_da = CONV datn( sys_date ).
        ls_so_data-pricing_date = CONV datn( sys_date ).
        ls_so_data-requested_delivery_date = CONV datn( sys_date ).
        ls_so_data-transaction_currency = 'INR'.
        CLEAR lv_newuhid.
      ENDLOOP.


      DATA: lv_item LIKE ls_item_data-sales_order_item.
      DATA: lv_item_int TYPE i.
      lv_item_int = 1.
      LOOP AT lt_posting_bill_item ASSIGNING FIELD-SYMBOL(<fs_ser>) WHERE cancel_rsn IS INITIAL.
        IF <fs_ser>-expdt  GE sys_date.
          DATA(lv_ser) =  lv_item_int  * 10.
          DATA(lv_ser_c) = |{ lv_ser }|.
          lv_item_int += 1.
          ls_item_data-sales_order_item        = lv_ser_c.
          ls_item_data-material                = <fs_ser>-drugbatch.
          ls_item_data-pricing_date            = CONV datn( sys_date ).
          ls_item_data-requested_quantity      = <fs_ser>-zqty.
          ls_item_data-requested_quantity_unit = <fs_ser>-quanfield.
          ls_item_data-billing_document_date   = CONV datn( sys_date ).
          ls_item_data-production_plant        = ls_bp_sales-salesorg.
          ls_item_data-batch                   = <fs_ser>-batch.
          ls_schedule_data-sales_order_item = lv_ser_c.
          ls_schedule_data-delivered_qty_in_order_qty = <fs_ser>-zqty.
          ls_schedule_data-confd_order_qty_by_matl_av = <fs_ser>-zqty.

          IF lv_location EQ 'KOLKATA'.
            SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_ser>-drugbatch AND plant = 'KL01' INTO @ls_profit.

            ls_item_data-storage_location = ls_bp_company-lgort.
            ls_item_data-profit_center           = ls_profit-profitcenter.
          ELSEIF lv_location EQ 'SILIGURI'.
            SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_ser>-drugbatch AND plant = 'SL01' INTO @ls_profit.
            ls_item_data-storage_location = ls_bp_company-lgort.
            ls_item_data-profit_center           = ls_profit-profitcenter.
          ENDIF.
          APPEND ls_item_data TO lt_item_data.

          CLEAR: ls_item_data, lv_item, ls_profit.


          APPEND ls_schedule_data TO lt_schedule_data.
          CLEAR: ls_schedule_data.
        ELSE.
          CLEAR : reported_med.
          reported_med-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text = |Medicine is Already expired| ).
          APPEND reported_med TO reported-zhims_i_phar_bill.
          reported_med-%msg = new_message_with_text(
                             severity = if_abap_behv_message=>severity-error
                             text = |Check { <fs_ser>-drugdes }| ).
          APPEND reported_med TO reported-zhims_i_phar_bill.
          RETURN.
        ENDIF.
      ENDLOOP.

      TRY.
          DATA: lv_error2 TYPE string.
          DATA(ls_response) = obj_so->socreate( EXPORTING
                                                  ls_so_data = ls_so_data
                                                  lt_item_data = lt_item_data
                                                  lt_partner = lt_partner
                                                  IMPORTING
                                                  lv_error = lv_error2
           ).
          IF ls_response-sales_order IS NOT INITIAL.
            CLEAR : reported_so.
            reported_so-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text = |Sales order { ls_response-sales_order } has been created.| ).
            APPEND reported_so TO reported-zhims_i_phar_bill.
            CLEAR reported_so.

            MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
            ENTITY zhims_i_phar_bill
            UPDATE FIELDS ( so )
             WITH
             VALUE #( (
             %key = <fs_hdr>-%key
              %is_draft = <fs_hdr>-%is_draft
             so = ls_response-sales_order

             %control-so = if_abap_behv=>mk-on

 ) ).

            DATA(lv_pharmacy_bill_no) = lt_posting_bill_hdr[ 1 ]-zpharbillno.
          ENDIF.
          IF lv_error2 IS NOT INITIAL.
            CLEAR : reported_so.
            reported_so-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = lv_error2 ).
            APPEND reported_so TO reported-zhims_i_phar_bill.
            reported_so-%msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text = |Sales order has not created.| ).
            APPEND reported_so TO reported-zhims_i_phar_bill.
            failed_so-%key = <fs_hdr>-%key.
            APPEND failed_so TO failed-zhims_i_phar_bill.
            CLEAR: failed_so.

          ENDIF.
        CATCH cx_static_check INTO DATA(lx_static).

          "handle exception
      ENDTRY.



      DATA:
        ls_price_data   TYPE zopd_bill_scom=>tys_a_sales_order_item_pr_el_2,
        lo_http_client  TYPE REF TO if_web_http_client,
        lo_client_proxy TYPE REF TO /iwbep/if_cp_client_proxy,
        lo_request      TYPE REF TO /iwbep/if_cp_request_create,
        lo_response     TYPE REF TO /iwbep/if_cp_response_create.


      TRY.
          " Create http client
          TRY.
              DATA(lo_destination) = cl_http_destination_provider=>create_by_comm_arrangement(
                                                           comm_scenario  = comm_scenario
                                                           service_id = service_id
                                                          ).
            CATCH cx_http_dest_provider_error.
              "handle exception
          ENDTRY.
          lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
          lo_client_proxy = /iwbep/cl_cp_factory_remote=>create_v2_remote_proxy(
            EXPORTING
               is_proxy_model_key       = VALUE #( repository_id       = 'DEFAULT'
                                                   proxy_model_id      = 'ZOPD_BILL_SCOM'
                                                   proxy_model_version = '0001' )
              io_http_client             = lo_http_client
              iv_relative_service_root   = '' ).

          ASSERT lo_http_client IS BOUND.
*data(item) = ls_response-to_item.
          IF ls_response IS NOT INITIAL.
            DATA lv_item_no TYPE i.
            lv_item_no = 1.
            LOOP AT lt_posting_bill_item ASSIGNING FIELD-SYMBOL(<fs_sevice>) WHERE cancel_rsn IS INITIAL.
* Prepare business data
              SELECT SINGLE * FROM zhsn WHERE matnr = @<fs_sevice>-drugbatch INTO @DATA(ls_hsn).
              DATA tax_value TYPE zamount.
              tax_value = (  <fs_sevice>-znetamt / ( 100 +  ls_hsn-sgst + ls_hsn-cgst ) ) * 100 .

              DATA(lv_ser2) = lv_item_no * 10.
              DATA(lv_ser_c2) = |{ lv_ser2   }|.
              lv_item_no += 1.
              ls_price_data = VALUE #(
                        sales_order                 = ls_response-sales_order
                        sales_order_item            = lv_ser_c2
                        pricing_procedure_step      = '10'
                        condition_type              = 'ZPR0'
                        condition_rate_value        = tax_value
                        condition_currency          = 'INR'
*                      condition_quantity          = '1'
                        condition_quantity_unit     = 'EA'
                        transaction_currency        = 'INR'
                        ).

              " Navigate to the resource and create a request for the create operation
              lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM_PR_ELEM' )->create_request_for_create( ).

              " Set the business data for the created entity
              lo_request->set_business_data( ls_price_data ).
              lo_response = lo_request->execute( ).
              CLEAR: ls_price_data.
              ls_price_data = VALUE #(
                    sales_order                 = ls_response-sales_order
                    sales_order_item            = lv_ser_c2
                    pricing_procedure_step      = '30'
                    condition_type              = 'ZK07'
                    condition_rate_value        = <fs_sevice>-zdiscper
                    condition_currency          = 'INR'
*                  condition_quantity          =
                    condition_quantity_unit     = 'EA'
                    transaction_currency        = 'INR'
                    ).

              " Navigate to the resource and create a request for the create operation
              lo_request = lo_client_proxy->create_resource_for_entity_set( 'A_SALES_ORDER_ITEM_PR_ELEM' )->create_request_for_create( ).
              lo_request->set_business_data( ls_price_data ).
              lo_response = lo_request->execute( ).
              CLEAR: ls_price_data.
            ENDLOOP.

          ENDIF.
        CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).



        CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
          " Handle Exception

        CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
          " Handle Exception
          RAISE SHORTDUMP lx_web_http_client_error.

      ENDTRY.


      IF ls_response IS NOT INITIAL.

******************OUTBOUND DELIVERY API CALL****************************

        IF lv_location EQ 'KOLKATA'.
          ls_deli_data-shipping_point             = 'KL01'.
        ELSEIF lv_location EQ 'SILIGURI'.
          ls_deli_data-shipping_point             = 'SL01'.
        ENDIF.

        ls_deli_item-reference_sddocument = ls_response-sales_order.
        APPEND ls_deli_item TO lt_deli_item.
        CLEAR: ls_deli_item.

        TRY.
            DATA :  lv_error_del TYPE string.
            DATA(ls_deli_response) = obj_deli->deliverycreate(
            EXPORTING
                              ls_deli_data = ls_deli_data
                              lt_deli_item_data = lt_deli_item
            IMPORTING
            lv_error = lv_error_del
             ).
            IF ls_deli_response-delivery_document IS NOT INITIAL.
              ls_deli_to_pgi-delivery_document = ls_deli_response-delivery_document.
              reported_deli-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-success
                                 text = |Delivery Document { ls_deli_response-delivery_document } has been created.| ).
              APPEND reported_deli TO reported-zhims_i_phar_bill.
            ENDIF.
            IF lv_error_del IS NOT INITIAL.
              CLEAR : reported_deli.
              reported_deli-%msg = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text = lv_error_del ).
              APPEND reported_deli TO reported-zhims_i_phar_bill.
              reported_deli-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = |Delivery Document  has not created.| ).
              APPEND reported_deli TO reported-zhims_i_phar_bill.
              failed_deli-%key = <fs_hdr>-%key.
              APPEND failed_deli TO failed-zhims_i_phar_bill.
              CLEAR: failed_deli.
            ENDIF.
            CLEAR reported_deli.
          CATCH cx_static_check INTO DATA(lx_static2).
            "handle exception
        ENDTRY.
*********************END OF OUTBOUND DELIVERY API CALL********************
********************* CAll PGI***************************
        TRY.
            DATA :lv_error_pgi TYPE string.
            DATA(lv_pgi_response) = obj_pgi->pgicreate(
            EXPORTING ls_pgi_data = ls_deli_to_pgi
            IMPORTING lv_error = lv_error_pgi ).
            IF lv_pgi_response-delivery_document IS NOT INITIAL.
              reported_pgi-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-success
                                 text = |Post Good Issue  has been created.| ).
              APPEND reported_pgi TO reported-zhims_i_phar_bill.


            ELSEIF lv_error_pgi IS NOT INITIAL.

*              reported_pgi-%msg = new_message_with_text(
*                                   severity = if_abap_behv_message=>severity-error
*                                   text = lv_error_pgi ).
*              APPEND reported_so TO reported-zhims_i_phar_bill.
              reported_pgi-%msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = |Stock Not deducted. { lv_error_pgi }| ).
              APPEND reported_pgi TO reported-zhims_i_phar_bill.
*              failed_pgi-%key = <fs_hdr>-%key.
*              APPEND failed_pgi TO failed-zhims_i_phar_bill.


            ENDIF.
          CATCH cx_static_check INTO DATA(lv_pgi).

        ENDTRY.
*******************END PGI CALLING*********************
****************** INVOICE API CALLING************************

        TRY.

            obj_inv_post->inv_create( ls_inv_data = ls_deli_to_pgi ).

          CATCH cx_static_check INTO DATA(lv_inv_post).

        ENDTRY.

*******************END OF INVOICE API CALLING*****************
      ENDIF.

    ENDIF.



************************ End Posting ******************************


  ENDMETHOD.

  METHOD set_date_time.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_bill, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_bill,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_bill,
          lv_effdate    TYPE zhims_i_phar_bill-zeffdate,
          lv_efftime    TYPE zhims_i_phar_bill-zefftime.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE "ZHIMS_I_PHAR_BILL
 ENTITY zhims_i_phar_bill  ALL FIELDS
 WITH CORRESPONDING #( keys )
 RESULT DATA(pharbillhdr)
 FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      IF ls_pharbillhdr-zeffdate IS NOT INITIAL.
        lv_effdate = ls_pharbillhdr-zeffdate.
      ELSE.
        lv_effdate = sys_date.
      ENDIF.
      IF ls_pharbillhdr-zefftime IS NOT INITIAL.
        lv_efftime = ls_pharbillhdr-zefftime.
      ELSE.
        lv_efftime = systime_local.
      ENDIF.
      IF ls_pharbillhdr-zcuststatus NE 'EXT PATIEN'.
        SELECT SINGLE * FROM zhims_i_patient_reg WHERE customerid = @ls_pharbillhdr-zpatientid INTO @DATA(lv_pat).
      ENDIF.
      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
       UPDATE
       FIELDS ( patname address pincode mobile zdate zeffdate zefftime payername bedid packagedets zbasedon  ) WITH
         VALUE #(  (
                       %key      = ls_pharbillhdr-%key
                       %is_draft = ls_pharbillhdr-%is_draft
                       patname   = lv_pat-concatenated_name
                       address   = lv_pat-concatenated_add
                       pincode   = lv_pat-zpin_code
                       mobile    = lv_pat-zmob
                       zeffdate  = lv_effdate
                       zefftime  = lv_efftime
                       zdate     = sys_date
                       zbasedon  = 'HMIS'
                    %control = VALUE #(
                       patname     = if_abap_behv=>mk-on
                       address     = if_abap_behv=>mk-on
                       pincode     = if_abap_behv=>mk-on
                       mobile      = if_abap_behv=>mk-on
                       zdate       = if_abap_behv=>mk-on
                       zeffdate    = if_abap_behv=>mk-on
                       zefftime    = if_abap_behv=>mk-on
                       zbasedon    = if_abap_behv=>mk-on

                      ) ) )
         MAPPED mapped_resp
         FAILED failed_resp
         REPORTED  reported_resp.
    ENDLOOP.

  ENDMETHOD.

  METHOD bill_settlement.
*
**  **********************************************************************
***** For Bill Settlement
**    SELECT FROM ZVH_BILL_SETTLE FIELDS VALUE_POSITION, TEXT INTO TABLE @DATA(LT_BILLSETTLE).
**    SORT LT_BILLSETTLE BY VALUE_POSITION.
**    DATA(LV_CASH) = LT_BILLSETTLE[ 1 ]-TEXT.
**    DATA(LV_CREDIT) = LT_BILLSETTLE[ 2 ]-TEXT.
************************************************************************
*    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_bill, "response parameters
*          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_bill,
*          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_bill.
*
*    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE "ZHIMS_I_PHAR_BILL
*ENTITY zhims_i_phar_bill ALL FIELDS
*WITH CORRESPONDING #( keys )
*RESULT DATA(pharbillhdr)
*FAILED DATA(pharbillhdr_read_failed).
*    LOOP AT pharbillhdr INTO DATA(wa).
*      IF wa-zcuststatus = 'IPD PATIEN'.
*        SELECT SINGLE bill_phar FROM zipd_adm WHERE adm_id = @wa-zipdpatientid INTO @DATA(bill_st).
*      ELSE .
*        bill_st = 'CASH'.
*      ENDIF.
*    ENDLOOP.
*
*    MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
*       ENTITY zhims_i_phar_bill
*        UPDATE
*        FIELDS ( zbillsetlmnt  ) WITH
*          VALUE #(  FOR pharbill  IN pharbillhdr (
*                        %key     = pharbill-%key
*                        %is_draft = pharbill-%is_draft
*                        admid = pharbill-admid
*                        zbillsetlmnt = bill_st
*
*                     %control = VALUE #(
**
*                        zbillsetlmnt    = if_abap_behv=>mk-on
*
*                       ) ) )
*          MAPPED mapped_resp
*          FAILED failed_resp
*          REPORTED  reported_resp.

  ENDMETHOD.

*  METHOD earlynumbering_cba_rcpt.
*    SELECT zpatientid AS pat_id, itemno AS slno, zpharbillno AS bill_no FROM zphar_rcpt_bildt
*    FOR ALL ENTRIES IN @entities
**    WHERE ZPATIENT_ID = @ENTITIES-ZPATIENTID
*    WHERE zpharbillno = @entities-zpharbillno
**    WHERE ZPATIENTID = @ENTITIES-ZPATIENTID
*     INTO TABLE @DATA(lt_tab_draft).
*
*    IF lt_tab_draft IS INITIAL.
*      SELECT zpatient_id AS pat_id, zphar_bill_no AS bill_no, item_no AS slno FROM zphar_rcpt_bill
*    FOR ALL ENTRIES IN @entities
**    WHERE ZPATIENT_ID = @ENTITIES-ZPATIENTID
*    WHERE zphar_bill_no = @entities-zpharbillno
**    WHERE ZPATIENTID = @ENTITIES-ZPATIENTID
*     INTO TABLE @DATA(lt_tab_db).
*    ENDIF.
*
*
*
*    DATA(lt_final_keys) = entities.
*
*
*    LOOP AT lt_final_keys INTO DATA(ls_final_key) .
*
*      IF lt_tab_db IS NOT INITIAL.
*        SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
**       WHERE PAT_ID = @LS_FINAL_KEY-ZPATIENTID
*           WHERE bill_no = @ls_final_key-zpharbillno
*           INTO @DATA(lv_itemno_db) .
*
*      ELSEIF lt_tab_draft IS NOT INITIAL.
*        SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
*        WHERE  bill_no = @ls_final_key-zpharbillno
*        INTO @DATA(lv_itemno_draft) .
*      ENDIF.
*
*      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*
*        IF lt_tab_db IS NOT INITIAL.
*          lv_itemno_db += 1.
*          ls_item-itemno = lv_itemno_db.
*
*        ELSEIF lt_tab_draft IS NOT INITIAL.
*          lv_itemno_draft += 1.
*          ls_item-itemno = lv_itemno_draft.
*        ENDIF.
*
*
*        ls_item-zpatientid = ls_final_key-zpatientid.
*        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_phar_rcpt.
*
*      ENDLOOP.
*    ENDLOOP.
*  ENDMETHOD.

  METHOD ipd_phar_billhead.
    DATA(obj_bill) = NEW zcl_billhead_api_handler( ).
    DATA: ls_bill_hdr  TYPE zpbill_scom_api_v4=>tys_zhims_c_zipd_fbill_hdrtype,
          lt_bill_head TYPE TABLE OF zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp,
          ls_bill_head TYPE zpbill_scom_api_v4=>tys_zhims_c_zbill_head_itemtyp.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar)
   .
    LOOP AT lt_phar INTO DATA(ls_phar_item).

      SELECT SUM( znet_amt ) FROM zpharmacy_bill WHERE zipd_patient_id = @ls_phar_item-zipdpatientid
      AND zpatient_id = @ls_phar_item-zpatientid INTO @DATA(lv_netamount).
      SELECT SINGLE * FROM zipd_fbill_hdr WHERE adm_id = @ls_phar_item-zipdpatientid INTO @DATA(ls_billhdr_ipd).
      SELECT SINGLE * FROM zfinalbillhead WHERE mtart = 'ZPHA' INTO @DATA(ls_phar_billhead).
      SELECT SINGLE * FROM zbill_head_item
       WHERE bill_head = @ls_phar_billhead-billhead
       AND bill_subhead = @ls_phar_billhead-subbillhead
       AND patient_id = @ls_billhdr_ipd-patient_id
       AND ipd_bill = @ls_billhdr_ipd-ipd_bill
      INTO @DATA(ls_bill_head_item).
      ls_bill_head-patient_id = ls_billhdr_ipd-patient_id.
      ls_bill_head-ipd_bill = ls_billhdr_ipd-ipd_bill.
      ls_bill_head-itm_no = ls_bill_head_item-itm_no.
      ls_bill_head-bill_head = ls_bill_head_item-bill_head.
      ls_bill_head-bill_subhead = ls_bill_head_item-bill_subhead    .
*      ls_bill_head-amount = ls_phar_item-ZnetAmt.
      ls_bill_head-amount = lv_netamount.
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


  METHOD latest_id.
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.

    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar)
   .
    LOOP AT lt_phar INTO DATA(ls_phar).
      ls_phar-cukyfield = 'INR'.
      IF ls_phar-zcuststatus = lv_ipdstat .
        SELECT MAX( admissionid ) FROM zipd_adm_vh WHERE uhid = @ls_phar-zpatientid
        INTO @DATA(lv_ipdid).

        SELECT SINGLE payeruhid  FROM zipd_adm WHERE adm_id = @lv_ipdid
        INTO @DATA(lv_ipd_pname).

        payername = lv_ipd_pname.
        SELECT SINGLE admpack, noday_stay, pack_amount, dbillfrom, dbillto FROM zipd_adm_pack_hd
        WHERE adm_id = @lv_ipdid
        AND dbillfrom LE @ls_phar-zdate
        AND dbillto   GE @ls_phar-zdate
        INTO @DATA(ls_package).
        IF ls_package IS NOT INITIAL.
          DATA(fromdate) = | { ls_package-dbillfrom DATE = USER } |.
          DATA(todate) = | { ls_package-dbillto DATE = USER } |.

          packagedetails = | { ls_package-admpack } Amount of { ls_package-pack_amount } No of day(s) { ls_package-noday_stay }, From { fromdate } to { todate } |.
        ENDIF.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @lv_ipdid
*        AND fromdt LE @ls_phar-zdate
*        AND todt   GE @ls_phar-zdate
        INTO  @DATA(max_slno).
        SELECT SINGLE presentbedid , changablebedid FROM zipd_bed_item WHERE adm_id = @lv_ipdid
                                                                       AND sl_no = @max_slno
                                                                       AND sl_no NE 1
                                                                       INTO @DATA(ls_beds).

        IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL.
          presentbed = ls_beds-changablebedid.
        ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
          presentbed = ls_beds-presentbedid.
        ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
          SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @lv_ipdid
        INTO @presentbed.
        ENDIF.

*      ELSEIF ls_phar-zcuststatus = lv_opdstat.
*        SELECT MAX( opdid ) FROM zopd_bill_vh WHERE uhid = @ls_phar-zpatientid
*          INTO @DATA(lv_opdid).
*        SELECT SINGLE payername  FROM zopd_bill WHERE opd_bill = @lv_opdid
*      INTO @DATA(lv_opd_pname).
*        payername = lv_opd_pname.

      ELSEIF ls_phar-zcuststatus = lv_extstat.
        SELECT MAX( externalcustomer ) FROM zhims_i_patient_reg WHERE customerid = @ls_phar-zpatientid
          INTO @DATA(lv_extid).

      ELSEIF ls_phar-zcuststatus = lv_regstat.
        SELECT MAX( zpatient_id ) FROM zhims_i_patient_reg WHERE customerid = @ls_phar-zpatientid
          INTO @DATA(lv_regid).


      ENDIF.
      IF ls_phar-zcuststatus = 'IPD PATIEN'.
        SELECT SINGLE bill_phar FROM zipd_adm WHERE adm_id = @lv_ipdid INTO @DATA(bill_st).
      ELSE .
        bill_st = 'CASH'.
      ENDIF.
      MODIFY ENTITIES OF zhims_i_phar_bill
      IN LOCAL MODE
      ENTITY zhims_i_phar_bill
       UPDATE
        FIELDS ( zipdpatientid zopdpatientid zregpatientid zextcust bedid payername packagedets cukyfield zbillsetlmnt ) WITH
          VALUE #(  (
                        %key          = ls_phar-%key
                        %is_draft     = ls_phar-%is_draft
                        zipdpatientid = lv_ipdid
*                        zopdpatientid = lv_opdid
                        zregpatientid = lv_regid
                        zextcust      = lv_extid
                        bedid         = presentbed
                        packagedets   = packagedetails
                        payername     = payername
                        cukyfield = ls_phar-cukyfield
                        zbillsetlmnt = bill_st
                      %control = VALUE #(
                         zipdpatientid = if_abap_behv=>mk-on
*                         zopdpatientid = if_abap_behv=>mk-on
                         zbillsetlmnt  = if_abap_behv=>mk-on
                         zregpatientid = if_abap_behv=>mk-on
                         zextcust      = if_abap_behv=>mk-on
                         bedid         = if_abap_behv=>mk-on
                         packagedets   = if_abap_behv=>mk-on
                         payername     = if_abap_behv=>mk-on
                         cukyfield     = if_abap_behv=>mk-on

                       ) ) ).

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



  METHOD opd_payername.
    DATA  payername      TYPE zhims_i_phar_bill-payername.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
        ENTITY zhims_i_phar_bill ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(lt_phar)
       .
    LOOP AT lt_phar INTO DATA(ls_phar).
      SELECT SINGLE payername  FROM zopd_bill WHERE opd_bill = @ls_phar-zopdpatientid
    INTO @DATA(lv_opd_pname).
      payername = lv_opd_pname.
      MODIFY ENTITIES OF zhims_i_phar_bill
      IN LOCAL MODE
      ENTITY zhims_i_phar_bill
       UPDATE
        FIELDS ( payername ) WITH
          VALUE #(  (
                        %key          = ls_phar-%key
                        %is_draft     = ls_phar-%is_draft

                        payername     = payername
                      %control = VALUE #(

                         payername     = if_abap_behv=>mk-on

                       ) ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PHARMABILL'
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
    IF  requested_authorizations-%action-submitinvoice = if_abap_behv=>mk-on.
      IF ls_auth-readflag = abap_true.
        result-%action-submitinvoice =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%action-submitinvoice =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
    IF requested_authorizations-%delete = if_abap_behv=>mk-on.
      IF ls_auth-deleteflag = abap_true.
        result-%delete =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%delete =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.


  METHOD stockdeduct.
    DATA reported_patient LIKE LINE OF reported-zhims_i_phar_bill.
    DATA failed_patient LIKE LINE OF failed-zhims_i_phar_bill.
    DATA lv_amount TYPE zhims_i_phar_bill-znetamt.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.


    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT entities INTO DATA(entity).
      IF ( entity-zcuststatus = lv_ipdstat AND entity-medmovdoc IS INITIAL )
      OR ( entity-zcuststatus = lv_opdstat AND entity-so IS INITIAL )
      OR ( entity-zcuststatus = lv_extstat AND entity-so IS INITIAL )
      OR ( entity-zcuststatus = lv_regstat AND entity-so IS INITIAL ).

*        failed_patient-%key = entity-%key.
        reported_patient-%action-submitinvoice = if_abap_behv=>mk-on.


        error_label = error_name.

        reported_patient-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-information
                                                     text       = |Click Post Button For Stock deduct| ).
        APPEND reported_patient  TO reported-zhims_i_phar_bill.
        CLEAR reported_patient.
*        APPEND failed_patient TO failed-zhims_i_phar_bill.
*        CLEAR: failed_patient.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD print.
************************start printing***************************
    TYPES: BEGIN OF ty_item1,
             sl_no1    TYPE zsl_no,
             drug_name TYPE maktx,
             hsn       TYPE c LENGTH 16,
             batch     TYPE charg_d,
             exp_date  TYPE zvdate,
             rate      TYPE zamount,
             qty       TYPE menge_d,
             disc      TYPE zamount,
             amt       TYPE zamount,
           END OF ty_item1.

    TYPES: BEGIN OF ty_item2,
             sl_no2    TYPE zsl_no,
             hsn_code  TYPE c LENGTH 16,
             tax_value TYPE zamount,
             cgst_rate TYPE zkbetr,
             cgst_rs   TYPE zamount,
             sgst_rate TYPE zkbetr,
             sgst_rs   TYPE zamount,
             total     TYPE zamount,
           END OF ty_item2.

    TYPES: tt_item1 TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY.

    TYPES: BEGIN OF ty_med_footer,
             gross_amt TYPE zamount,
             dis_amt   TYPE zamount,
             total_tax TYPE zamount,
             round_off TYPE zamount,
             net_amt   TYPE zamount,
             paid      TYPE zamount,
             due_amt   TYPE zamount,
           END OF ty_med_footer.


    DATA: wa_drugitem   TYPE ty_item1,
          it_drugitem   TYPE STANDARD TABLE OF ty_item1,
          it_drugitem2  TYPE STANDARD TABLE OF ty_item1,
          row1          TYPE STANDARD TABLE OF ty_item1,
          row2          TYPE STANDARD TABLE OF ty_item2,
          wa_row2       TYPE ty_item2,
          it_med_foot   TYPE STANDARD TABLE OF ty_med_footer,
          wa_med_footer TYPE ty_med_footer.

    TYPES: BEGIN OF ty_xml,
             billno         TYPE zadm_id,
             pat_name       TYPE zpatient_name,
             bill_date      TYPE zvdate,
             pat_code       TYPE zpatient_id,
             pat_status     TYPE c LENGTH 20,
*             payer      TYPE zpayer,

             medicine       TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY,
             tax_code       TYPE STANDARD TABLE OF ty_item2 WITH NON-UNIQUE DEFAULT KEY,
             medicinefooter TYPE STANDARD TABLE OF ty_med_footer WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

    TYPES: BEGIN OF ty_xml_ipd,
             payername  TYPE c LENGTH 120,
             billtime   TYPE ztime,
             indenttime TYPE ztime,
             medreq     TYPE zmedrequired,
             billno     TYPE zadm_id,
             pat_name   TYPE zpatient_name,
             bill_date  TYPE zvdate,
             pat_code   TYPE zpatient_id,
             pat_st     TYPE c LENGTH 20,
             bed_no     TYPE zbed_id,
             gross_amt  TYPE zamount,
             dis_amt    TYPE zamount,
             total_tax  TYPE zamount,
             round_off  TYPE zamount,
             net_amt    TYPE zamount,
             paid       TYPE zamount,
             due_amt    TYPE zamount,
             ipd_item   TYPE STANDARD TABLE OF ty_item1 WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml_ipd.

    DATA: it_xml_ipd TYPE STANDARD TABLE OF ty_xml_ipd,
          wa_xml_ipd TYPE ty_xml_ipd.
**********************************************************************
    TYPES: BEGIN OF ty_phar_rcpt,
             ref_no         TYPE zdoc_no,
             pat_name       TYPE zpatient_name,
             pat_code       TYPE zpatient_id,
             bill_no        TYPE zadm_id,
             total_bill_amt TYPE zamount,
             amt_due        TYPE zamount,
             ref_date       TYPE zvdate,
             ref_time       TYPE ztime,
             rec_amt        TYPE zamount,
             cust_name      TYPE zpatient_name,
             bill_date      TYPE zvdate,
             pat_name1      TYPE zpatient_name,
             amount_text    TYPE c LENGTH 100,
             pay_type       TYPE zpaymnt_mode,
             rec_amt1       TYPE zamount,
             doc_no         TYPE zdoc_no,
             bank           TYPE zmerchant_bank,
             date           TYPE zvdate,
           END OF ty_phar_rcpt.

    DATA: wa_phar_rcpt TYPE ty_phar_rcpt.
**********************************************************************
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

**********************************************************************
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_phar_pdf).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitem
    ALL FIELDS
    WITH CORRESPONDING #( it_phar_pdf )
    RESULT DATA(it_drugitem_pdf).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitemipd
    ALL FIELDS
    WITH CORRESPONDING #( it_phar_pdf )
    RESULT DATA(it_drugitemipd_pdf).

    LOOP AT it_phar_pdf ASSIGNING FIELD-SYMBOL(<fs_phar_pdf>).
      SELECT SINGLE * FROM zphar_rcpt WHERE bill_no = @<fs_phar_pdf>-zpharbillno
                                          AND zpatient_id = @<fs_phar_pdf>-zpatientid INTO @DATA(rcpt_data).
      SELECT SINGLE ztitle, zfname, zmname, zlname FROM zpatient_reg
        WHERE customerid EQ @<fs_phar_pdf>-zpatientid INTO (@DATA(lv_title), @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname)  ).
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE  customerid EQ @<fs_phar_pdf>-zpatientid INTO @DATA(lv_location).
      SELECT SINGLE indtime FROM zphar_indent WHERE indno = @<fs_phar_pdf>-indentno INTO @DATA(indent_time).

      IF <fs_phar_pdf>-zcuststatus = 'IPD PATIEN'.

        CONCATENATE lv_title lv_fname lv_mname lv_lname INTO wa_xml_ipd-pat_name SEPARATED BY space.

        wa_xml_ipd-pat_st       = 'IPD PATIENT'.
        wa_xml_ipd-billno       = <fs_phar_pdf>-zpharbillno.
        wa_xml_ipd-bill_date    = <fs_phar_pdf>-zeffdate.
        wa_xml_ipd-pat_code     = <fs_phar_pdf>-zpatientid.
        wa_xml_ipd-bed_no       = <fs_phar_pdf>-bedid.
        wa_xml_ipd-payername    = <fs_phar_pdf>-payername.
        wa_xml_ipd-billtime     = <fs_phar_pdf>-zefftime.
        wa_xml_ipd-medreq       = <fs_phar_pdf>-medrequired.
        wa_xml_ipd-indenttime   = indent_time.
        wa_xml_ipd-gross_amt    = <fs_phar_pdf>-zgrossamt.
        wa_xml_ipd-dis_amt      = <fs_phar_pdf>-zdiscamt.
        wa_xml_ipd-net_amt      = wa_xml_ipd-gross_amt - wa_xml_ipd-dis_amt.
        wa_xml_ipd-due_amt      = <fs_phar_pdf>-zdueamt.


        wa_phar_rcpt-bill_no = <fs_phar_pdf>-zpharbillno.
        wa_phar_rcpt-cust_name = wa_phar_rcpt-pat_name.
        wa_phar_rcpt-pat_code = <fs_phar_pdf>-zpatientid.
        wa_phar_rcpt-pat_name1 = wa_phar_rcpt-pat_name.
        wa_phar_rcpt-total_bill_amt = <fs_phar_pdf>-znetamt.
        wa_phar_rcpt-amt_due = <fs_phar_pdf>-zdueamt.
        wa_phar_rcpt-ref_date = <fs_phar_pdf>-zdate.
*    wa_phar_rcpt-ref_time = <fs_phar_rcpt>-zdueamt.
        wa_phar_rcpt-bill_date = <fs_phar_pdf>-zdate.
        wa_phar_rcpt-date = <fs_phar_pdf>-zdate.

      ELSE.

*        CONCATENATE lv_fname lv_mname lv_lname INTO wa_xml-pat_name SEPARATED BY space.

        IF <fs_phar_pdf>-zcuststatus = 'OPD PATIEN'.
          CONCATENATE lv_title lv_fname lv_mname lv_lname INTO wa_xml-pat_name SEPARATED BY space.
          wa_xml-pat_status = 'OPD PATIENT'.
        ELSEIF <fs_phar_pdf>-zcuststatus = 'EXT PATIEN'.

          wa_xml-pat_status = 'EXT PATIENT'.
          wa_xml-pat_name = <fs_phar_pdf>-patname.
        ELSEIF <fs_phar_pdf>-zcuststatus = 'REG PATIEN'.
          CONCATENATE lv_title lv_fname lv_mname lv_lname INTO wa_xml-pat_name SEPARATED BY space.
          wa_xml-pat_status = 'Reg. PATIENT'.
        ENDIF.

        wa_xml-billno    = <fs_phar_pdf>-zpharbillno.
        wa_xml-bill_date = <fs_phar_pdf>-zeffdate.
        wa_xml-pat_code  = <fs_phar_pdf>-zpatientid.
*      wa_xml-payer     = <fs_phar_pdf>-.

        wa_med_footer-gross_amt = <fs_phar_pdf>-zgrossamt.
        wa_med_footer-dis_amt   = <fs_phar_pdf>-zdiscamt.
        wa_med_footer-net_amt   = wa_med_footer-gross_amt - wa_med_footer-dis_amt.
*        net_amt = trunc( wa_med_footer-net_amt +  )  .
        wa_med_footer-round_off = round( val = wa_med_footer-net_amt dec = 0 ).
        wa_med_footer-due_amt   =  round( val = rcpt_data-total_due_amt dec = 0 ).
        wa_med_footer-paid      = rcpt_data-recpt_amt.

        APPEND wa_med_footer TO it_med_foot.
        CLEAR: wa_med_footer.
      ENDIF.


    ENDLOOP.

    SORT it_drugitem_pdf BY itmno.
    DATA: lv_count TYPE i.
    DATA: lv_dis_amt TYPE zamount.
    DATA: lv_dis_amt_temp TYPE zamount.
    DATA: lv_tax_value TYPE zamount.
*   FOR OPD EXTERNAL AND REGISTER PATIENT
    LOOP AT it_drugitem_pdf ASSIGNING FIELD-SYMBOL(<fs_pdf>) WHERE cancel_rsn IS INITIAL  AND (   stlocation = 'KLOP' OR stlocation = 'SLOP' ).
      SELECT SINGLE * FROM zhsn WHERE matnr = @<fs_pdf>-drugbatch INTO @DATA(ls_hsn).

      lv_count = lv_count + 1.
      wa_drugitem-sl_no1 = lv_count.
      wa_drugitem-drug_name = <fs_pdf>-drugdes.
      wa_drugitem-hsn = ls_hsn-hsn.
*      wa_drugitem-hsn = '96190030'.
      wa_drugitem-batch = <fs_pdf>-batch.
      wa_drugitem-exp_date = <fs_pdf>-expdt.
      wa_drugitem-rate = <fs_pdf>-zrate.
      wa_drugitem-qty = <fs_pdf>-zqty.
      wa_drugitem-disc = <fs_pdf>-zdiscper.
      wa_drugitem-amt = <fs_pdf>-znetamt.

      APPEND wa_drugitem TO it_drugitem.
      APPEND wa_drugitem TO row1.
      CLEAR: wa_drugitem.

      wa_row2-sl_no2 = lv_count.
      wa_row2-cgst_rate = ls_hsn-cgst.
*      wa_row2-cgst_rate = '2.5'.

      wa_row2-sgst_rate = ls_hsn-sgst.
*      wa_row2-sgst_rate = '2.5'.
      wa_row2-tax_value = (  <fs_pdf>-znetamt / ( 100 +  wa_row2-sgst_rate + wa_row2-cgst_rate ) ) * 100 .
      CLEAR: lv_dis_amt_temp.
      lv_dis_amt_temp   = <fs_pdf>-zdiscamt.
      lv_dis_amt = lv_dis_amt + lv_dis_amt_temp.
*      lv_tax_value = wa_row2-tax_value - lv_dis_amt.

      wa_row2-cgst_rs = wa_row2-tax_value * (  (   wa_row2-cgst_rate ) / 100 ).
      wa_row2-sgst_rs =  wa_row2-tax_value * (  (   wa_row2-sgst_rate ) / 100 ).
      lv_tax_value = wa_row2-cgst_rs + wa_row2-sgst_rs + lv_tax_value.
      wa_row2-hsn_code = ls_hsn-hsn.
*      wa_row2-hsn_code = '96190030'.

      wa_row2-total = <fs_pdf>-znetamt.

      APPEND wa_row2 TO row2.
      CLEAR: wa_row2.

    ENDLOOP.
    LOOP AT it_drugitemipd_pdf ASSIGNING FIELD-SYMBOL(<fs_ipd_pdf>) WHERE cancel_rsn IS INITIAL AND  (   stlocation = 'KLIP' OR stlocation = 'SLIP' ).


      lv_count = lv_count + 1.
      wa_drugitem-sl_no1 = lv_count.
      wa_drugitem-drug_name = <fs_ipd_pdf>-drugdes.
      wa_drugitem-hsn = ls_hsn-hsn.
*      wa_drugitem-hsn = '96190030'.
      wa_drugitem-batch = <fs_ipd_pdf>-batch.
      wa_drugitem-exp_date = <fs_ipd_pdf>-expdt.
      wa_drugitem-rate = <fs_ipd_pdf>-zrate.
      wa_drugitem-qty = <fs_ipd_pdf>-zqty.
      wa_drugitem-disc = <fs_ipd_pdf>-zdiscper.
      wa_drugitem-amt = <fs_ipd_pdf>-znetamt.

      APPEND wa_drugitem TO it_drugitem2.

      CLEAR: wa_drugitem.
    ENDLOOP.


    IF   <fs_phar_pdf>-so IS NOT INITIAL AND <fs_phar_pdf>-zcuststatus NE 'IPD PATIEN'.
      IF wa_xml IS NOT INITIAL.
        MOVE-CORRESPONDING it_drugitem TO wa_xml-medicine.
        MOVE-CORRESPONDING row2 TO wa_xml-tax_code.
        MOVE-CORRESPONDING it_med_foot TO wa_xml-medicinefooter.
      ENDIF.
    ELSEIF <fs_phar_pdf>-medmovdoc IS NOT INITIAL AND <fs_phar_pdf>-zcuststatus = 'IPD PATIEN'.
      IF wa_xml_ipd IS NOT INITIAL.
        MOVE-CORRESPONDING it_drugitem2 TO wa_xml_ipd-ipd_item.
      ENDIF.
    ENDIF.
**********************************************************************


**********************************************************************
*    APPEND wa_xml TO it_xml.
**    CLEAR: wa_xml.

*    DATA(lo_xml_conv) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
*
**    CALL TRANSFORMATION zpharmacy_opd_bill SOURCE root = wa_xml root1 = row1 RESULT XML lo_xml_conv.
*    CALL TRANSFORMATION zpharmacy_opd_bill SOURCE root = wa_xml  RESULT XML lo_xml_conv.
    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.


    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
                                  ( name = 'x-csrf-token' value = 'fetch' )
*(  name = 'DataServiceVer7sion' value = '2.0' )
                                  ).


    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.

    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

    IF <fs_phar_pdf>-zcuststatus = 'IPD PATIEN'.

      CALL TRANSFORMATION zpharmacy_ipd_bill SOURCE root = wa_xml_ipd  RESULT XML lo_xml_conv.

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_ipd) =
cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_ipd) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_ipd ) .

          "adding headers
          DATA(lo_web_http_request_ipd) = lo_web_http_client_ipd->get_http_request( ).
          lo_web_http_request_ipd->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
          lo_web_http_client_ipd->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_ipd->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_ipd) = lo_web_http_client_ipd->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_ipd) = http_response_ipd->get_status( ).
          DATA(x_csrf_token_ipd) =  http_response_ipd->get_header_field( 'x-csrf-token' ).


          DATA(cookies_ipd) = http_response_ipd->get_cookies(  ).
          DATA(http_response_body_ipd) =  http_response_ipd->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_ipd )
                                ).
          LOOP AT cookies_ipd ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
            lo_web_http_client_ipd->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
                                                       i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
          ENDLOOP.
          lo_web_http_client_ipd->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_ipd) = lo_web_http_client_ipd->execute( if_web_http_client=>get ).
          DATA(bearer_ipd) = lo_web_http_response_ipd->get_header_field( 'access_token' ).
          DATA(lv_response_ipd) = lo_web_http_response_ipd->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_ipd->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response_ipd AT ',' INTO TABLE DATA(itab_ipd).

      LOOP AT itab_ipd INTO DATA(ls_tab_ipd).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_ipd BY 17 PLACES LEFT.     "Deleting {"access_token":"
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_ipd) = strlen( ls_tab_ipd ).
          w_len_ipd = w_len_ipd - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_ipd) = ls_tab_ipd+0(w_len_ipd).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_ipd INTO DATA(bearer_token_ipd) SEPARATED BY space.

        ENDIF.

      ENDLOOP.
      "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_ipd) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_BILL_SALES' ).

          "create HTTP client by destination
          DATA(lo_web_http_client2_ipd) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_ipd ) .

          "adding headers
          DATA(lo_web_http_request2_ipd) = lo_web_http_client2_ipd->get_http_request( ).
          lo_web_http_request2_ipd->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_ipd )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_ipd) = lo_web_http_client2_ipd->execute( if_web_http_client=>get ).
          DATA(lv_response2_ipd) = lo_web_http_response2_ipd->get_text( ).


          DATA lr_data TYPE REF TO data.
          lr_data = /ui2/cl_json=>generate(
            json = lv_response2_ipd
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
          "error handling
      ENDTRY.


      TRY.
          IF lv_location = 'KOLKATA'.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination3_ipd) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_BILL_SALES/templates/ZPHARMACY_BILL_SALES' ).
          ELSEIF lv_location = 'SILIGURI'.
            lo_http_destination3_ipd =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_BILL_SALES/templates/ZPHARMACY_BILL_SALES_SILIGURI' ).

          ENDIF.
          "create HTTP client by destination
          DATA(lo_web_http_client3_ipd) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_ipd ) .

          "adding headers
          DATA(lo_web_http_request3_ipd) = lo_web_http_client3_ipd->get_http_request( ).
          lo_web_http_request3_ipd->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_ipd )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_ipd->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_ipd) = lo_web_http_client3_ipd->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_ipd).

          ENDTRY.
          DATA(lv_response3_ipd) = lo_web_http_response3_ipd->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data2 TYPE REF TO data.
      lr_data2 = /ui2/cl_json=>generate(
        json = lv_response3_ipd
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data2 IS BOUND.
        ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2>).
        __json2abap(
            EXPORTING
              ir_input_data = <data2>
            CHANGING
              cr_abap_data = rs_template
        ).
      ENDIF.
*************************************************************OPD REGISTER AND EXTERNAL****************************************8
    ELSE.
      CALL TRANSFORMATION zpharmacy_opd_bill SOURCE root = wa_xml  RESULT XML lo_xml_conv.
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
          LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies>).
            lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies>-name i_path = <fs_cookies>-path i_value = <fs_cookies>-value
                                                   i_domain = <fs_cookies>-domain i_expires = <fs_cookies>-expires i_secure = <fs_cookies>-secure ).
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
      "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main



**********************************************************************
*                           Call Adobe Form
**********************************************************************

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_BILL' ).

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
          DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
          DATA(lv_response2) = lo_web_http_response2->get_text( ).


*          DATA lr_data TYPE REF TO data.
          lr_data = /ui2/cl_json=>generate(
            json = lv_response2
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data IS BOUND.
            ASSIGN lr_data->* TO FIELD-SYMBOL(<data_opd>).
            __json2abap(
              EXPORTING
                ir_input_data = <data_opd>
              CHANGING
                cr_abap_data = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.


      TRY.
          "create http destination by url; API endpoint for API sandbox
          IF lv_location = 'KOLKATA'.
            DATA(lo_http_destination3) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_BILL/templates/ZPHARMACY_BILL' ).
          ELSEIF lv_location = 'SILIGURI'.
            lo_http_destination3 =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_BILL/templates/ZPHARMACY_BILL_SILIGURI' ).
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
              lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_opd).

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

*      DATA lr_data2 TYPE REF TO data.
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

    ENDIF.



**********************************************************************

    DATA(ls_output) = lo_xml_conv->get_output(  ).
**********************************************************************
    TRY.
*        cl_fp_ads_util=>render_4_pq(
*          EXPORTING
*            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output
*            iv_xdp_layout   = rs_template-xdp_template
*            is_options      = VALUE #(
*              trace_level = 0 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdl          = DATA(lv_pdf)
*        ).
        cl_fp_ads_util=>render_pdf(

          EXPORTING
            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
            iv_xml_data     = ls_output
            iv_xdp_layout   = rs_template-xdp_template
            is_options      = VALUE #(
              trace_level = 0 "Use 0 in production environment
            )
          IMPORTING
            ev_trace_string = DATA(lv_trace)
            ev_pdf          = DATA(lv_pdf)
*            ev_pages        = DATA(lv_pages)

         ).



      CATCH cx_fp_ads_util INTO DATA(lv_ads_util).
        "handle exception
    ENDTRY.


    <fs_phar_pdf>-attachment = lv_pdf.
    <fs_phar_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_phar_pdf>-zpharbillno '.PDF' INTO <fs_phar_pdf>-filename.
    DATA(ls_result) = <fs_phar_pdf>.

    APPEND VALUE #( %tky = <fs_phar_pdf>-%tky %param = ls_result ) TO result.

    MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    UPDATE FIELDS ( attachment mimetype filename  )
    WITH CORRESPONDING #( it_phar_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).
**************************************End printing******************************8
*    ENDIF.
  ENDMETHOD.

  METHOD recancelnetamt.
    TYPES: BEGIN OF ty_total,
             netprice        TYPE zhims_i_phar_bill-znetamt,
             discprice       TYPE zhims_i_phar_bill-zdiscamt,
             cancelnetprice  TYPE zhims_i_phar_bill-znetamt,
             canceldiscprice TYPE zhims_i_phar_bill-zdiscamt,
             cancelcuky      TYPE zhims_i_phar_bill-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .
    DATA: itemcancelprice TYPE zhims_i_phar_bill-znetamt,
          itemnetprice    TYPE zhims_i_phar_bill-znetamt,
          itemdisccancel  TYPE zhims_i_phar_bill-zdiscamt,
          itemdisc        TYPE zhims_i_phar_bill-zdiscamt.
    DATA: lv_netprice        TYPE zhims_i_phar_bill-znetamt,
          lv_discprice       TYPE zhims_i_phar_bill-zdiscamt,
          lv_netcancelprice  TYPE zhims_i_phar_bill-znetamt,
          lv_disccancelprice TYPE zhims_i_phar_bill-zdiscamt,
          lv_grossprice      TYPE zhims_i_phar_bill-zgrossamt,
          lv_rcpt            TYPE zhims_i_phar_bill-zrcptamt,
          lv_cuky            TYPE zhims_i_phar_bill-cukyfield.

    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    READ ENTITIES OF zhims_i_zphar_rcpt
    ENTITY zhims_i_zphar_rcpt
    ALL FIELDS
    WITH VALUE #( ( billno = <ls_keys>-zpharbillno zpatientid = <ls_keys>-zpatientid  ) )
    RESULT DATA(lt_rcpt).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitem
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_drugs).
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitemipd
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_drugsipd).

    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
*
      LOOP AT it_drugs ASSIGNING FIELD-SYMBOL(<wa_drugs>)
                                 USING KEY entity
                                 WHERE zpatientid = <wa_bills>-zpatientid
                                 AND zpharbillno = <wa_bills>-zpharbillno
                                 AND admid = <wa_bills>-admid
                                  AND ( stlocation = 'KLOP' OR stlocation = 'SLOP' )
                                 .
        IF <wa_drugs>-cancel = 'CANCEL'.
          itemcancelprice = <wa_drugs>-znetamt.
          itemdisccancel  = <wa_drugs>-zdiscamt.

        ELSE.
          itemnetprice = <wa_drugs>-znetamt.
          itemdisc     = <wa_drugs>-zdiscamt.

        ENDIF.
        APPEND VALUE #(   cancelnetprice = itemcancelprice canceldiscprice = itemdisccancel cancelcuky = <wa_drugs>-cukyfield
                          netprice       = itemnetprice    discprice = itemdisc ) TO lt_total.
        CLEAR : itemcancelprice, itemdisccancel , itemnetprice , itemdisc.

      ENDLOOP.
      LOOP AT it_drugsipd ASSIGNING FIELD-SYMBOL(<wa_drugsipd>)
                           USING KEY entity
                           WHERE zpatientid = <wa_bills>-zpatientid
                           AND zpharbillno = <wa_bills>-zpharbillno
                           AND admid = <wa_bills>-admid
                           AND  (   stlocation = 'KLIP' OR stlocation = 'SLIP' )
                           .

        IF <wa_drugsipd>-cancel = 'CANCEL'.
          itemcancelprice = <wa_drugsipd>-znetamt.
          itemdisccancel  = <wa_drugsipd>-zdiscamt.
        ELSE.
          itemnetprice = <wa_drugsipd>-znetamt.
          itemdisc     = <wa_drugsipd>-zdiscamt.
        ENDIF.
        APPEND VALUE #(   cancelnetprice = itemcancelprice canceldiscprice = itemdisccancel cancelcuky = <wa_drugsipd>-cukyfield
                          netprice       = itemnetprice    discprice = itemdisc ) TO lt_total.
        CLEAR : itemcancelprice, itemdisccancel , itemnetprice , itemdisc.
      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netcancelprice  += <ls_total>-cancelnetprice.
        lv_disccancelprice += <ls_total>-canceldiscprice.
        lv_netprice        += <ls_total>-netprice.
        lv_discprice       += <ls_total>-discprice.
        <wa_bills>-cukyfield = <ls_total>-cancelcuky.

      ENDLOOP.
      <wa_bills>-zcancel_amt = lv_netcancelprice.
      <wa_bills>-znetamt  = lv_netprice.
      <wa_bills>-zdiscamt = lv_discprice.

      <wa_bills>-zrcptamt = lv_rcpt.
      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
      UPDATE FIELDS ( znetamt zdiscamt cukyfield zcancel_amt )
      WITH CORRESPONDING #( it_bills ).
      CLEAR : <wa_bills>.
    ENDLOOP.
    LOOP AT lt_rcpt ASSIGNING FIELD-SYMBOL(<ls_rcpt>).
      DATA rcpt_amount TYPE zamount.
      lv_netprice = lv_netprice - <ls_rcpt>-recptamt.
      rcpt_amount = round( val = lv_netprice dec = 0 ).
      MODIFY ENTITIES OF zhims_i_zphar_rcpt
        ENTITY zhims_i_zphar_rcpt
        UPDATE FIELDS ( totaldueamt )
        WITH VALUE #( ( %tky = <ls_rcpt>-%tky totaldueamt = rcpt_amount ) ).
      CLEAR : lv_netprice       , lv_discprice , lv_netcancelprice , lv_disccancelprice,
              lv_grossprice     , lv_rcpt      , lv_cuky.
    ENDLOOP.
  ENDMETHOD.

  METHOD empty_netamount.
    DATA reported_patient LIKE LINE OF reported-zhims_i_phar_bill.
    DATA failed_patient LIKE LINE OF failed-zhims_i_phar_bill.
    DATA lv_amount TYPE zhims_i_phar_bill-znetamt.
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.


    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT entities INTO DATA(entity).
      lv_amount = entity-znetamt + entity-zcancel_amt.
      IF  lv_amount IS INITIAL AND entity-zpharbillno NE 'PH10018968'.
        reported_patient-%action-submitinvoice = if_abap_behv=>mk-on.


        error_label = error_name.

        reported_patient-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-information
                                                     text       =  | Bill amount is empty.| ).
        APPEND reported_patient  TO reported-zhims_i_phar_bill.
        APPEND failed_patient TO failed-zhims_i_phar_bill.
        CLEAR: failed_patient , reported_patient.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD setbed.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_phar_bill, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_phar_bill,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_phar_bill,
          lv_effdate    TYPE zhims_i_phar_bill-zeffdate,
          lv_efftime    TYPE zhims_i_phar_bill-zefftime.
    DATA: packagedetails TYPE zhims_i_phar_bill-packagedets,
          presentbed     TYPE zhims_i_phar_bill-bedid,
          payername      TYPE zhims_i_phar_bill-payername.


    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE "ZHIMS_I_PHAR_BILL
    ENTITY zhims_i_phar_bill  ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(pharbillhdr)
    FAILED DATA(pharbillhdr_read_failed).

    LOOP AT pharbillhdr INTO DATA(ls_pharbillhdr).

      IF ls_pharbillhdr-zeffdate IS NOT INITIAL.
        lv_effdate = ls_pharbillhdr-zeffdate.
      ELSE.
        lv_effdate = systime_date.
      ENDIF.

      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-zipdpatientid
                                              AND sl_no NE 3301
                                              AND fromdt LE @lv_effdate
                                              AND todt   GE @lv_effdate
      INTO  @DATA(max_slno).

      IF max_slno IS INITIAL.
        DATA lv_slno TYPE zipd_bed_item-sl_no.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_pharbillhdr-zipdpatientid
        AND sl_no NE 3301
        INTO  @DATA(max_slno1).
        lv_slno = max_slno1.
      ELSE.
        lv_slno = max_slno.
      ENDIF.
      SELECT SINGLE presentbedid , changablebedid, todt FROM zipd_bed_item WHERE adm_id = @ls_pharbillhdr-zipdpatientid
                                                                    AND sl_no = @lv_slno
                                                                    AND sl_no NE 3301
                                                                    INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt = lv_effdate.
        presentbed = ls_beds-changablebedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt NE lv_effdate.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_pharbillhdr-admid
      INTO @presentbed.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
       UPDATE
       FIELDS (  bedid ) WITH
         VALUE #(  (
                       %key      = ls_pharbillhdr-%key
                       %is_draft = ls_pharbillhdr-%is_draft
                       bedid     = presentbed

                    %control = VALUE #(

                       bedid       = if_abap_behv=>mk-on
                      ) ) )
         MAPPED mapped_resp
         FAILED failed_resp
         REPORTED  reported_resp.
      CLEAR presentbed.
    ENDLOOP.


  ENDMETHOD.

  METHOD returnnetamt.
    TYPES: BEGIN OF ty_total,
             netprice        TYPE zhims_i_phar_bill-znetamt,
             discprice       TYPE zhims_i_phar_bill-zdiscamt,
             cancelnetprice  TYPE zhims_i_phar_bill-znetamt,
             canceldiscprice TYPE zhims_i_phar_bill-zdiscamt,
             cancelcuky      TYPE zhims_i_phar_bill-cukyfield,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .
    DATA: itemcancelprice TYPE zhims_i_phar_bill-znetamt,
          itemnetprice    TYPE zhims_i_phar_bill-znetamt,
          itemdisccancel  TYPE zhims_i_phar_bill-zdiscamt,
          itemdisc        TYPE zhims_i_phar_bill-zdiscamt.
    DATA: lv_netprice        TYPE zhims_i_phar_bill-znetamt,
          lv_discprice       TYPE zhims_i_phar_bill-zdiscamt,
          lv_netcancelprice  TYPE zhims_i_phar_bill-znetamt,
          lv_disccancelprice TYPE zhims_i_phar_bill-zdiscamt,
          lv_grossprice      TYPE zhims_i_phar_bill-zgrossamt,
          lv_rcpt            TYPE zhims_i_phar_bill-zrcptamt,
          lv_cuky            TYPE zhims_i_phar_bill-cukyfield.

    READ TABLE keys ASSIGNING FIELD-SYMBOL(<ls_keys>) INDEX 1.
    READ ENTITIES OF zhims_i_zphar_rcpt
    ENTITY zhims_i_zphar_rcpt
    ALL FIELDS
    WITH VALUE #( ( billno = <ls_keys>-zpharbillno zpatientid = <ls_keys>-zpatientid  ) )
    RESULT DATA(lt_rcpt).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitem
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_drugs).


    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
*
      LOOP AT it_drugs ASSIGNING FIELD-SYMBOL(<wa_drugs>)
                                 USING KEY entity
                                 WHERE zpatientid = <wa_bills>-zpatientid
                                 AND zpharbillno = <wa_bills>-zpharbillno
                                 AND admid = <wa_bills>-admid
                                  AND ( stlocation = 'KLOP' OR stlocation = 'SLOP' )
                                 .
*        IF <wa_drugs>-cancel_rsn = ''.
        IF <wa_drugs>-returned IS NOT INITIAL.
          itemcancelprice = <wa_drugs>-znetamt.
          itemdisccancel  = <wa_drugs>-zdiscamt.

        ELSEIF <wa_drugs>-returned IS INITIAL AND <wa_drugs>-cancelby IS INITIAL.
          itemnetprice = <wa_drugs>-znetamt.
          itemdisc     = <wa_drugs>-zdiscamt.

        ENDIF.
        APPEND VALUE #(   cancelnetprice = itemcancelprice canceldiscprice = itemdisccancel cancelcuky = <wa_drugs>-cukyfield
                          netprice       = itemnetprice    discprice = itemdisc ) TO lt_total.
        CLEAR : itemcancelprice, itemdisccancel , itemnetprice , itemdisc.

      ENDLOOP.


      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netcancelprice  += <ls_total>-cancelnetprice.
        lv_disccancelprice += <ls_total>-canceldiscprice.
        lv_netprice        += <ls_total>-netprice.
        lv_discprice       += <ls_total>-discprice.
        <wa_bills>-cukyfield = <ls_total>-cancelcuky.

      ENDLOOP.
      <wa_bills>-zreturn_amt = lv_netcancelprice.
      <wa_bills>-znetamt  = lv_netprice.
      <wa_bills>-zdiscamt = lv_discprice.
      <wa_bills>-zrcptamt = lv_rcpt.
      MODIFY ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
      ENTITY zhims_i_phar_bill
      UPDATE FIELDS ( znetamt zdiscamt cukyfield zreturn_amt )
      WITH CORRESPONDING #( it_bills ).
      CLEAR : <wa_bills>.
    ENDLOOP.
    LOOP AT lt_rcpt ASSIGNING FIELD-SYMBOL(<ls_rcpt>).
      DATA rcpt_amount TYPE zamount.
      lv_netprice = lv_netprice - <ls_rcpt>-recptamt.
      rcpt_amount = round( val = lv_netprice dec = 0 ).
      MODIFY ENTITIES OF zhims_i_zphar_rcpt
        ENTITY zhims_i_zphar_rcpt
        UPDATE FIELDS ( totaldueamt )
        WITH VALUE #( ( %tky = <ls_rcpt>-%tky totaldueamt = rcpt_amount ) ).
      CLEAR : lv_netprice       , lv_discprice , lv_netcancelprice , lv_disccancelprice,
              lv_grossprice     , lv_rcpt      , lv_cuky.
    ENDLOOP.
  ENDMETHOD.

  METHOD precheck_create.
    SELECT FROM zvh_cust_status FIELDS value_position, value_low  INTO TABLE @DATA(lt_cust_status).
    SORT: lt_cust_status BY value_position.
    DATA(lv_ipdstat) = lt_cust_status[ 1 ]-value_low.
    DATA(lv_opdstat) = lt_cust_status[ 2 ]-value_low.
    DATA(lv_extstat) = lt_cust_status[ 3 ]-value_low.
    DATA(lv_regstat) = lt_cust_status[ 4 ]-value_low.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_parent_entity>).
      IF <ls_parent_entity>-zcuststatus = lv_ipdstat .
        SELECT MAX( admissionid ) FROM zipd_adm_vh WHERE uhid = @<ls_parent_entity>-zpatientid
            INTO @DATA(lv_ipdid).
        SELECT SINGLE * FROM zipd_discharge WHERE zadmissionid = @lv_ipdid INTO @DATA(ls_discharge).
        IF lv_ipdid IS INITIAL.
          APPEND VALUE #(
               %key = <ls_parent_entity>-%key  " The Parent Key
                  " The Content ID of the specific new child line
             ) TO failed-zhims_i_phar_bill.

          APPEND VALUE #(
            %key = <ls_parent_entity>-%key
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = |Not A IPD Patient|
                   )
          ) TO reported-zhims_i_phar_bill.
        ELSEIF ls_discharge IS NOT INITIAL.
          APPEND VALUE #(
               %key = <ls_parent_entity>-%key  " The Parent Key
                  " The Content ID of the specific new child line
             ) TO failed-zhims_i_phar_bill.

          APPEND VALUE #(
            %key = <ls_parent_entity>-%key
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = |Bill cannot be after Discharge{ ls_discharge-zeffectdt DATE = USER }.|
                   )
          ) TO reported-zhims_i_phar_bill.
        ENDIF.
      ELSEIF <ls_parent_entity>-zcuststatus = lv_extstat.
        SELECT SINGLE customerid FROM zpatient_reg WHERE zfname = 'EXTERNAL'
        INTO @DATA(lv_extid).
        IF lv_extid NE <ls_parent_entity>-zpatientid.
          APPEND VALUE #(
                %key = <ls_parent_entity>-%key  " The Parent Key
                   " The Content ID of the specific new child line
              ) TO failed-zhims_i_phar_bill.

          APPEND VALUE #(
            %key = <ls_parent_entity>-%key
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = |This is not the External Customer id|
                   )
          ) TO reported-zhims_i_phar_bill.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD api_integration.

    DATA: l_implant TYPE i_product-productgroup.
*    SOC API
    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_phar).

    READ ENTITIES OF zhims_i_phar_bill IN LOCAL MODE
    ENTITY zhims_i_phar_bill BY \_drugitemipd
    ALL FIELDS
    WITH CORRESPONDING #( lt_phar )
    RESULT DATA(it_drugsipd).

    READ TABLE lt_phar INTO DATA(ls_phar) INDEX 1.
    IF sy-subrc IS INITIAL.

      SELECT SINGLE * FROM zipd_adm " Whole admission work area
      WHERE adm_id = @ls_phar-admid
      AND patient_id = @ls_phar-zpatientid
      INTO @DATA(ls_admission).

      IF sy-subrc IS INITIAL.
        DATA(lv_payload_1) = `[`.
        DATA(lv_payload_2) = `[`.
        DATA(lv_payload_1d) = abap_false.
        DATA(lv_payload_2d) = abap_false.
        DATA(lv_pl_1) = 1.
        DATA(lv_pl_2) = 1.

        LOOP AT it_drugsipd INTO DATA(ls_ipd). "Loop of medicine consumed in IPD

          SELECT SINGLE zloc_detl
         FROM zpatient_reg
         WHERE customerid = @ls_ipd-zpatientid
         INTO @DATA(ls_location).

          SELECT SINGLE *
             FROM zbm_pharapp
             WHERE material = @ls_ipd-drugbatch
             AND location = @ls_location
             INTO @DATA(ls_phar_app).

          IF sy-subrc IS NOT INITIAL.
            CLEAR ls_phar_app.
          ENDIF.

          SELECT SINGLE *
          FROM zapi_pharconf
          WHERE drugbatch = @ls_ipd-drugbatch
          INTO @DATA(ls_phar_conf).

          IF sy-subrc IS NOT INITIAL.
            CLEAR ls_phar_conf.
          ENDIF.

          DATA(lv_m) = abap_false.
          DATA(lv_c) = abap_false.

          CASE ls_admission-payeruhid.
            WHEN 'ESIC JOKA' OR 'ESIC - MANICKTALA (SST)' OR 'ESIC - SEALDAH (SST)' OR 'ESIC Corporation'
            OR 'ESIC - BALTIKURI (SST)' OR 'ESIC - BANDEL (SST)' OR 'ESIC - BELUR (SST)' OR 'ESIC - BUDGEBUDGE (SST)'
            OR 'ESIC - GOURHATI (SST)' OR 'ESIC - KALYANI (SST)' OR 'ESIC - SERAMPUR (SST)' OR 'ESIC - ULUBERIA (SST)' OR 'ESIC KAMARHATI (SST)'.
              "1. ESIC: Pharmacy medicines with MRP greater than equal to ₹3,000 per unit.
              "Consumables with MRP greater than equal to ₹5,000 per unit.
              IF ls_phar_app-approved = 'NO' OR ls_phar_app IS INITIAL.
                IF ls_ipd-zrate GE 3000.
                  lv_m = abap_true.
                ENDIF.
              ELSEIF  ls_phar_app-approved = 'YES' OR ls_phar_app-approved = 'CON'.
                IF ls_ipd-zrate GE 5000.
                  lv_c = abap_true.
                ENDIF.
              ENDIF.
            WHEN 'CGHS'.
              "2. CGHS: Pharmacy and Consumable medicines with MRP greater than equal to ₹5,000 per unit.
              IF ls_ipd-zrate GE 5000.
                IF ls_phar_app-approved = 'YES' OR ls_phar_app-approved = 'CON'.
                  lv_c = abap_true.
                ELSE.
                  lv_m = abap_true.
                ENDIF.
              ENDIF.
            WHEN 'WBHS'.
              "3. WBHS: Medicine "Albumin 20% 50 ml" with MRP greater than equal to ₹4,000 per unit.
              "All chemotherapy medicines under Pharmacy and Consumables with MRP greater than equal to ₹50,000 per unit

              IF ls_phar_app IS INITIAL AND ls_phar_conf IS INITIAL." AND ls_phar_conf-type <> 'CHEMO'.
                IF ls_ipd-zrate GE 4000.
                  lv_m = abap_true.
                ENDIF.
              ELSE.
                CASE ls_phar_conf-type.
                  WHEN 'CHEMO'.
                    IF ls_ipd-zrate GE 50000.
                      IF ls_phar_app IS INITIAL.
                        lv_m = abap_true.
*                      ENDIF.
*                    ENDIF.
*                  WHEN 'CHEMO'.
*                    IF ls_ipd-zrate GE 50000.
                      ELSEIF ls_phar_app-approved = 'CON' OR ls_phar_app-approved = 'YES'.
                        lv_c = abap_true.
                      ENDIF.
                    ENDIF.

                ENDCASE.
              ENDIF.
            WHEN 'ECHS'.
              "4. ECHS: All IGIV medicines under Pharmacy and Consumables to be sent through API
              CASE ls_phar_conf-type.
                WHEN 'IGIV'.
                  IF ls_phar_app-approved = 'YES' OR ls_phar_app-approved = 'CON'.
                    lv_c = abap_true.
                  ELSE.
                    lv_m = abap_true.
                  ENDIF.
              ENDCASE.
            WHEN 'CAPF'.
              "5. CAPF: All IGIV medicines under Pharmacy and Consumables to be sent through API.
              "All implants with value greater than equal to ₹1,00,000 should also be sent to the external software.
              SELECT SINGLE productgroup FROM zextc_bommaterialvh WHERE product = @ls_ipd-drugbatch  INTO @l_implant.
              IF l_implant = 'ZIMPLANT'.
                IF ls_ipd-zrate GE 100000.
*                  IF ls_phar_app-approved = 'CON'.
*                    lv_c = abap_true.
**                      ELSE.
**                        lv_m = abap_true.
*                  ENDIF.
                ENDIF.
              ELSE.
                CASE ls_phar_conf-type.
                  WHEN 'IGIV'.
                    IF ls_phar_app-approved = 'YES' OR ls_phar_app-approved = 'CON'.
                      lv_c = abap_true.
                    ELSE.
                      lv_m = abap_true.
                    ENDIF.
                  WHEN 'CHEMO'.
*                  IF ls_ipd-zrate GE 3000.
                    IF ls_phar_app-approved = 'YES' OR ls_phar_app-approved = 'CON'.
                      lv_c = abap_true.
                    ELSE.
                      lv_m = abap_true.
                    ENDIF.
*                  ENDIF.
                ENDCASE.
              ENDIF.
          ENDCASE.

          IF lv_m = abap_true.
            lv_payload_1d = abap_true.

            lv_payload_1 = lv_payload_1 && COND #( WHEN lv_pl_1 GT 1 THEN ',' ELSE '' ) && `{` &&
            `"ITEM":"ADD_PHARMACY_INFO",` &&
            `"UHID":"` && ls_admission-patient_id && `",` &&
            `"EPISODE_ID":"` && ls_phar-admid && `",` &&
            `"PATIENT_NAME":"` && ls_admission-full_name && `",` &&
            `"PAYER_GROUP":"` && ls_admission-payer && `",` &&
            `"MEDICINE_TYPE":"",` &&
            `"MEDICINE_NAME":"` && ls_ipd-drugdes && `",` &&
            `"MEDICINE_MRP":"` && ls_ipd-zrate && `",` &&
            `"CONSUMPTION_DATE":""` &&
            `}`.

            lv_pl_1 = lv_pl_1 + 1.
          ENDIF.

          IF lv_c = abap_true.
            lv_payload_2d = abap_true.

            lv_payload_2 = lv_payload_2 && COND #( WHEN lv_pl_2 GT 1 THEN ',' ELSE '' ) && `{` &&
            `"ITEM":"ADD_CONSUMABLES_INFO",` &&
            `"UHID":"` && ls_admission-patient_id && `",` &&
            `"EPISODE_ID":"` && ls_phar-admid && `",` &&
            `"PATIENT_NAME":"` && ls_admission-full_name && `",` &&
            `"PAYER_GROUP":"` && ls_admission-payer && `",` &&
            `"MEDICINE_TYPE":"",` &&
            `"MEDICINE_NAME":"` && ls_ipd-drugdes && `",` &&
            `"MEDICINE_MRP":"` && ls_ipd-zrate && `",` &&
            `"CONSUMPTION_DATE":""` &&
            `}`.

            lv_pl_2 = lv_pl_2 + 1.
          ENDIF.
        ENDLOOP.

        lv_payload_1 = lv_payload_1 && `]`.
        lv_payload_2 = lv_payload_2 && `]`.


        TRY.
            "============================================================
            " STEP 1: Generate Token
            "============================================================
            DATA(lv_sys) = sy-sysid.
            DATA: l_token    TYPE string,
                  l_url_phar TYPE string,
                  l_url_con  TYPE string.

            IF lv_sys = 'K2J'.
              l_token = 'https://sap-integration.desunhospital.com/api/sap-integration/generate-token'.
*                  l_url = 'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=PATIENT_BED_TRANSFER'.
            ELSE.
              l_token = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/generate-token'.
*                  l_url = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/patient-event?eventType=PATIENT_BED_TRANSFER'.
            ENDIF.

*            DATA(lo_token_destination) = cl_http_destination_provider=>create_by_url(
*                'https://sap-integration.desunhospital.com/api/sap-integration/generate-token' ).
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

*            out->write( |Token API Status: { lv_token_status-code }| ).
*            out->write( |Token Response: { lv_token_body }| ).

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

*                out->write( 'ERROR: Could not extract token from response!' ).
            ELSE.
*                out->write( |Extracted Token: { lv_token }| ).
              IF lv_payload_1d = abap_true.
                "============================================================
                " STEP 3: Task a new Request using Token
                "============================================================

                IF lv_sys = 'K2J'.
                  l_url_phar = 'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=ADD_PHARMACY_INFO'.
                ELSE.
                  l_url_phar = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/patient-event?eventType=ADD_PHARMACY_INFO'.
                ENDIF.

*                DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url(
*                    'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=ADD_PHARMACY_INFO' ).
                DATA(lo_task_destination) = cl_http_destination_provider=>create_by_url( l_url_phar ).


                DATA(lo_task_client) = cl_web_http_client_manager=>create_by_http_destination(
                    lo_task_destination ).

                DATA(lo_task_request) = lo_task_client->get_http_request( ).

                lo_task_request->set_header_fields( VALUE #(
                    ( name = 'Content-Type'   value = 'application/json' )
                    ( name = 'Authorization'  value = |Bearer { lv_token }| )
                ) ).

                DATA lv_dats TYPE d.
                lv_dats = ls_ipd-zchngdat.
                DATA(lv_date) = |{ lv_dats+6(2) }-{ lv_dats+4(2) }-{ lv_dats+2(2) }|.

                DATA(lv_payload) = lv_payload_1.

                lo_task_request->set_text( lv_payload ).

                DATA(lo_task_response) = lo_task_client->execute( if_web_http_client=>post ).

                DATA(lv_task_status) = lo_task_response->get_status( ).
                DATA(lv_task_body)   = lo_task_response->get_text( ).

                lo_task_client->close( ).

                ls_table = VALUE zapi_data_log(
         timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
         createdby = sy-uname
         url       = 'ADMIT_PATIENT_PHARMACY'
         value     = lv_payload
         status    = lv_task_status-code
         message   = 'SUCCESS'
       ).

              ENDIF.
              IF lv_payload_2d = abap_true.
                "============================================================
                " STEP 3B: Task a new Request using Token
                "============================================================
                IF lv_sys = 'K2J'.
                  l_url_con = 'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=ADD_CONSUMABLES_INFO'.
                ELSE.
                  l_url_con = 'https://dev-corp-claim-checklist-sap-integration.devxportal.com/api/sap-integration/patient-event?eventType=ADD_CONSUMABLES_INFO'.
                ENDIF.

*                DATA(lo_task_destination_b) = cl_http_destination_provider=>create_by_url(
*                    'https://sap-integration.desunhospital.com/api/sap-integration/patient-event?eventType=ADD_PHARMACY_INFO' ).
                DATA(lo_task_destination_b) = cl_http_destination_provider=>create_by_url( l_url_con ).

                DATA(lo_task_client_b) = cl_web_http_client_manager=>create_by_http_destination(
                    lo_task_destination_b ).

                DATA(lo_task_request_b) = lo_task_client_b->get_http_request( ).

                lo_task_request_b->set_header_fields( VALUE #(
                    ( name = 'Content-Type'   value = 'application/json' )
                    ( name = 'Authorization'  value = |Bearer { lv_token }| )
                ) ).

                DATA lv_dats_b TYPE d.
                lv_dats_b = ls_ipd-zchngdat.
                DATA(lv_date_b) = |{ lv_dats_b+6(2) }-{ lv_dats_b+4(2) }-{ lv_dats_b+2(2) }|.

                DATA(lv_payload_b) = lv_payload_2.

                lo_task_request_b->set_text( lv_payload_b ).

                DATA(lo_task_response_b) = lo_task_client_b->execute( if_web_http_client=>post ).

                DATA(lv_task_status_b) = lo_task_response_b->get_status( ).
                DATA(lv_task_body_b)   = lo_task_response_b->get_text( ).

                lo_task_client_b->close( ).

                ls_table = VALUE zapi_data_log(
         timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
         createdby = sy-uname
         url       = 'ADMIT_PATIENT_PHARMACY'
         value     = lv_payload_b
         status    = lv_task_status_b-code
         message   = 'SUCCESS'
       ).

              ENDIF.
            ENDIF.

          CATCH cx_root INTO DATA(lx_root).
            ls_table = VALUE zapi_data_log(
         timestamp = cl_abap_context_info=>get_system_date( ) && cl_abap_context_info=>get_system_time( )
         createdby = sy-uname
         url       = 'ADMIT_PATIENT_PHARMACY'
         value     = lv_payload
         status    = lv_task_status-code
         message   = |ERROR: { lx_root->get_longtext( ) }|
       ).
*            out->write( |ERROR: { lx_root->get_longtext( ) }| ).
        ENDTRY.

*          INSERT zapi_data_log FROM @ls_table.
      ENDIF.
    ENDIF.
*    ECO API
  ENDMETHOD.

ENDCLASS.
