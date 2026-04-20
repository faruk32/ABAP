CLASS lsc_zhims_i_ipd_rcpt_hd DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_ipd_rcpt_hd IMPLEMENTATION.

  METHOD save_modified.

    DATA: ls_bill_head_item TYPE zbill_head_item.
    DATA: lt_bill_head_item TYPE TABLE OF zbill_head_item.
    DATA(lo_billhead) = NEW zcl_adm_pack_billhead_gen(  ).
    DATA: lt_rcpt_hdr  TYPE STANDARD TABLE OF zipd_rcpt_hd,
*          lt_doc_hdr_upd  TYPE STANDARD TABLE OF zipd_doctor,
          lt_rcpt_item TYPE STANDARD TABLE OF zipd_rcpt_item.
*          lt_doc_item_upd TYPE STANDARD TABLE OF zipd_doc_item.
    IF  create-zhims_i_ipd_rcpt_hd IS NOT INITIAL.
      lt_rcpt_hdr = CORRESPONDING #( create-zhims_i_ipd_rcpt_hd ).
    ENDIF.
    IF create-zhims_i_ipd_rcpt_item IS NOT INITIAL.
      lt_rcpt_item = CORRESPONDING #( create-zhims_i_ipd_rcpt_item ).
    ENDIF.
    IF  update-zhims_i_ipd_rcpt_hd IS NOT INITIAL.
      lt_rcpt_hdr = CORRESPONDING #( update-zhims_i_ipd_rcpt_hd ).
    ENDIF.
    IF  update-zhims_i_ipd_rcpt_item IS NOT INITIAL.
      lt_rcpt_item = CORRESPONDING #( update-zhims_i_ipd_rcpt_item ).
    ENDIF.

    IF lt_rcpt_item IS NOT INITIAL.
*      DATA(ls_rcpt_single) = lt_rcpt_item[ 1 ].
*      DATA(lv_adm_id) = ls_rcpt_single-admissionno.
*
*      SELECT SINGLE ipd_bill FROM zipd_fbill_hdr
*      WHERE patient_id = @ls_doc_single-patient_id
*      AND adm_id = @ls_doc_single-adm_id
*      INTO @DATA(lv_bill_no).
*
*      SELECT SINGLE * FROM zipd_adm
*      WHERE patient_id = @ls_doc_single-patient_id
*      AND adm_id = @lv_adm_id
*      INTO @DATA(ls_admission).
*
*      SELECT SINGLE * FROM zipd_discharge
*      WHERE zpatientid = @ls_doc_single-patient_id
*      AND zadmissionid = @lv_adm_id
*      INTO @DATA(lv_discharge).
*
*      DATA(today) = cl_abap_context_info=>get_system_date( ).
*
*      DATA: lv_admdt TYPE zipd_adm_pack_hd-dbillfrom,
*            lv_enddt TYPE zipd_adm_pack_hd-dbillfrom.
*
*      lv_admdt = ls_admission-eff_date.
*      IF lv_discharge-zeffectdt IS NOT INITIAL.
*        lv_enddt = lv_discharge-zeffectdt.
*      ELSE.
*        lv_enddt = today.
*      ENDIF.
*
*      SELECT * FROM zipd_adm_pack_hd            "Admission Package
*      WHERE patient_id = @ls_doc_single-patient_id
*      AND adm_id = @lv_adm_id
*      INTO TABLE @DATA(lt_adm_pack).
*
*      DATA: low_date  TYPE zipd_adm_pack_hd-dbillfrom,
*            high_date TYPE zipd_adm_pack_hd-dbillfrom.
*
*      IF lt_adm_pack IS NOT INITIAL.
*        LOOP AT lt_adm_pack INTO DATA(ls_adm_pack).
*          IF low_date IS INITIAL.
*            low_date = lv_enddt.
*          ELSEIF high_date IS INITIAL.
*            high_date = lv_admdt.
*          ENDIF.
*
*          IF  ls_adm_pack-dbillfrom LT low_date.
*            low_date = ls_adm_pack-dbillfrom.
*          ENDIF.
*          IF  ls_adm_pack-dbillto GT high_date.
*            high_date = ls_adm_pack-dbillto.
*          ENDIF.
*
*        ENDLOOP.
*      ELSE.
*        low_date = lv_enddt.
*        high_date = lv_admdt.
*
*      ENDIF.
*      IF  ls_admission-adm_date IS NOT INITIAL.
*        SELECT * FROM zipd_doc_item
*        WHERE patient_id = @ls_doc_single-patient_id
*        AND adm_id = @ls_doc_single-adm_id
*        INTO TABLE @DATA(lt_old_doc_item).
*        DATA(lt_excl_dates) = lo_billhead->collectdate(
*                                                         adm_date = lv_admdt
*                                                         discharge_date = lv_enddt
*                                                         low_date = low_date
*                                                         high_date = high_date ).
*
*        DATA ls_excl_date LIKE LINE OF lt_excl_dates.
*        DATA: lt_ipd_table_dump TYPE TABLE OF zipd_table_dump,
*              ls_ipd_table_dump TYPE zipd_table_dump.
*        LOOP AT lt_excl_dates INTO ls_excl_date.
*          LOOP AT lt_rcpt_item INTO DATA(ls_rcpt_item) WHERE vdate = ls_excl_date.
*            DATA(lv_amt) = CONV zamount( ls_rcp_item-charge ).
*            DELETE lt_old_doc_item
*            WHERE itemno   = ls_doc_item-itemno
*            AND patient_id = ls_doc_item-patient_id
*            AND adm_id     = ls_doc_item-adm_id.
*            lo_billhead->create_bill_head(
*            EXPORTING
*            iv_adm_id = lv_adm_id " ls_spr_item-adm_id
*            iv_amount = lv_amt
*            iv_billhead  = 'DOCTOR FEES'
*            iv_subbillhead  = 'DOCTOR FEES'
*            IMPORTING
*            es_bill_head_item = ls_bill_head_item
*             ).
*            IF  ls_admission-adm_id IS NOT INITIAL.
*              ls_ipd_table_dump-admid     = ls_admission-adm_id.
*              ls_ipd_table_dump-patientid = ls_doc_item-patient_id.
*              ls_ipd_table_dump-extrakey  = ls_doc_item-itemno.
*              ls_ipd_table_dump-currentdate = ls_doc_item-vdate.
*              ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
**              ls_ipd_table_dump-matnr = ls_doc_item-vdate.
**              ls_ipd_table_dump-matdesc   = ls_doc_item-vdate.
**              ls_ipd_table_dump-matgrp    = ls_doc_item-vdate.
*              ls_ipd_table_dump-billhead  = 'DOCTOR FEES'.
*              ls_ipd_table_dump-subbillhead = 'DOCTOR FEES'.
*              ls_ipd_table_dump-payer     = ls_admission-payer_cat.
*              ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
*              ls_ipd_table_dump-payername = ls_admission-payer.
*              ls_ipd_table_dump-rate      = ls_doc_item-charge.
**              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
*              APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
*              CLEAR : ls_ipd_table_dump.
*            ENDIF.
*            COLLECT ls_bill_head_item INTO lt_bill_head_item.
*            CLEAR: ls_bill_head_item.
*          ENDLOOP.
*        ENDLOOP.
*      ENDIF.
*
**      Old Doctor Data
*      LOOP AT lt_excl_dates INTO ls_excl_date.
*        LOOP AT lt_old_doc_item INTO DATA(ls_old_doc_item) WHERE vdate = ls_excl_date.
*          DATA(lv_amt_temp) = CONV zamount( ls_old_doc_item-charge ).
*          lo_billhead->create_bill_head(
*          EXPORTING
*          iv_adm_id       = lv_adm_id " ls_spr_item-adm_id
*          iv_amount       = lv_amt_temp
*          iv_billhead     = 'DOCTOR FEES'
*          iv_subbillhead  = 'DOCTOR FEES'
*          IMPORTING
*          es_bill_head_item = ls_bill_head_item
*           ).
*
*          IF  ls_admission-adm_id IS NOT INITIAL.
*            ls_ipd_table_dump-admid     = ls_admission-adm_id.
*            ls_ipd_table_dump-patientid = ls_old_doc_item-patient_id.
*            ls_ipd_table_dump-extrakey  = ls_old_doc_item-itemno.
*            ls_ipd_table_dump-currentdate = ls_old_doc_item-vdate.
*            ls_ipd_table_dump-admissiondate = ls_admission-eff_date.
**              ls_ipd_table_dump-matnr = ls_doc_item-vdate.
**              ls_ipd_table_dump-matdesc   = ls_doc_item-vdate.
**              ls_ipd_table_dump-matgrp    = ls_doc_item-vdate.
*            ls_ipd_table_dump-billhead  = 'DOCTOR FEES'.
*            ls_ipd_table_dump-subbillhead = 'DOCTOR FEES'.
*            ls_ipd_table_dump-payer     = ls_admission-payer_cat.
*            ls_ipd_table_dump-payeruhid = ls_admission-payeruhid.
*            ls_ipd_table_dump-payername = ls_admission-payer.
*            ls_ipd_table_dump-rate      = ls_old_doc_item-charge.
**              ls_ipd_table_dump-consumflag = ls_doc_item-vdate.
*            APPEND ls_ipd_table_dump TO lt_ipd_table_dump.
*            CLEAR : ls_ipd_table_dump.
*          ENDIF.
*          COLLECT ls_bill_head_item INTO lt_bill_head_item.
*          CLEAR: ls_bill_head_item.
*        ENDLOOP.
*      ENDLOOP.
*      DATA(lv_item) = CONV zitm_no( '' ).
*      LOOP AT lt_bill_head_item ASSIGNING FIELD-SYMBOL(<fs_billhead_item>).
*        SELECT SINGLE * FROM zbill_head_item
*        WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
*        AND bill_head = @<fs_billhead_item>-bill_head
*        AND bill_subhead = @<fs_billhead_item>-bill_subhead
*        INTO @DATA(ls_bill_head_item_exist).
*        IF sy-subrc IS INITIAL.
**        this is for update scenario
*          <fs_billhead_item>-itm_no = ls_bill_head_item_exist-itm_no.
*          <fs_billhead_item>-net_amount = <fs_billhead_item>-amount.
*
*        ELSE.
**        this is for create scenario
*          IF lv_item IS INITIAL.
*            SELECT MAX( itm_no ) FROM zbill_head_item
*            WHERE ipd_bill = @<fs_billhead_item>-ipd_bill
*            AND patient_id = @<fs_billhead_item>-patient_id INTO @lv_item.
*          ENDIF.
*          DATA(lv_item_i) = CONV i( lv_item ).
*          lv_item_i += 1.
*          lv_item = CONV #( lv_item_i ).
*          <fs_billhead_item>-itm_no = lv_item.
*          <fs_billhead_item>-net_amount = <fs_billhead_item>-amount.
*        ENDIF.
*      ENDLOOP.
*      MODIFY zbill_head_item FROM TABLE @lt_bill_head_item.
*      MODIFY zipd_table_dump FROM TABLE @lt_ipd_table_dump.
*      " Calculating Gross Amount
*      SELECT SUM( net_amount ) FROM zbill_head_item
*      WHERE ipd_bill = @lv_bill_no
*      AND patient_id = @ls_admission-patient_id
*      INTO @DATA(lv_gross_amount).
*      DATA : lt_ipd_bill TYPE TABLE OF zipd_fbill_hdr.
*      SELECT SINGLE * FROM zipd_fbill_hdr
*        WHERE ipd_bill EQ @lv_bill_no
*        INTO @DATA(ls_ipd_bill).
*      ls_ipd_bill-gross_amount =  lv_gross_amount .
*      ls_ipd_bill-befr_gross_amount =  lv_gross_amount .
*      APPEND ls_ipd_bill TO lt_ipd_bill.
*      CLEAR: ls_ipd_bill.
*      MODIFY zipd_fbill_hdr FROM TABLE @lt_ipd_bill.
    ENDIF.

    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Start Of LOG Mechanism | Pritam Chattopadhyay
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " Declarations
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    DATA: lt_zipd_rcpt_hd   TYPE STANDARD TABLE OF zipd_rcpt_hd,
          lt_hd_log         TYPE STANDARD TABLE OF zipd_rcpt_hd_log,
          ls_hd_log         TYPE zipd_rcpt_hd_log,

          lt_zipd_rcpt_item TYPE STANDARD TABLE OF zipd_rcpt_item,
          lt_it_log         TYPE STANDARD TABLE OF zipd_rcpt_it_log,
          ls_it_log         TYPE zipd_rcpt_it_log.

    DATA: ztime TYPE tzntstmps.
    DATA: lv_object            TYPE c LENGTH 10 VALUE 'ZNR_IPDRC',
          lv_interval          TYPE c LENGTH 2 VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4 VALUE 2025,
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.
    lo_get_number = cl_numberrange_buffer=>get_instance( ).

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " CREATE LOGGING - Header & Item
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF create-zhims_i_ipd_rcpt_hd IS NOT INITIAL.

      lt_zipd_rcpt_hd = CORRESPONDING #( create-zhims_i_ipd_rcpt_hd MAPPING
        paymenttype   = paymenttype
        receiptid     = receiptid
        patientid     = patientid
        finalpid      = finalpid
        advpatid      = advpatid
        admissionno   = admissionno
        patname       = patname
        bedno         = bedno
        paydate       = paydate
        paytime       = paytime
        receiptamount = receiptamount
        billamount    = billamount
        rectype       = rectype
        billtype      = billtype
        cuky          = cuky
        remarks       = remarks
        attachment    = attachment
        mimetype      = mimetype
        filename      = filename
        zcreatedby    = zcreatedby
        zcreatedat    = zcreatedat
        zchngdby      = zchngdby
        llastchanged  = llastchanged
        zlastchanged  = zlastchanged ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_error_cre).
      ENDTRY.

      LOOP AT lt_zipd_rcpt_hd INTO DATA(ls_hd_create).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_hd_log.
        MOVE-CORRESPONDING ls_hd_create TO ls_hd_log.
        ls_hd_log-logid              = lv_number.
        ls_hd_log-zchangedby         = sy-uname.
        ls_hd_log-zchangeat          = ztime.
        ls_hd_log-changing_operation = 'CREATE'.
        APPEND ls_hd_log TO lt_hd_log.
      ENDLOOP.

      IF lt_hd_log IS NOT INITIAL.
*        INSERT ZIPD_RCPT_HD_LOG FROM TABLE @LT_HD_LOG.
      ENDIF.

      " Child Items - CREATE
      IF create-zhims_i_ipd_rcpt_item IS NOT INITIAL.
        lt_zipd_rcpt_item = CORRESPONDING #( create-zhims_i_ipd_rcpt_item MAPPING
          paymenttype   = paymenttype
          receiptid     = receiptid
          slno          = slno
          patientid     = patientid
          finalpid      = finalpid
          advpatid      = advpatid
          admissionno   = admissionno
          bedno         = bedno
          paymentmode   = paymentmode
          ipdamount     = ipdamount
          marchantbank  = marchantbank
          traceno       = traceno
          approvalcode  = approvalcode
          ecsno         = ecsno
          chequeno      = chequeno
          documentsno   = documentsno
          ipddate       = ipddate
          bank          = bank
          cuky          = cuky
          llastchanged  = llastchanged
          zlastchanged  = zlastchanged ).

        LOOP AT lt_zipd_rcpt_item INTO DATA(ls_it_create).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_it_log.
          MOVE-CORRESPONDING ls_it_create TO ls_it_log.
          ls_it_log-logid              = lv_number.
          ls_it_log-zchangedby         = sy-uname.
          ls_it_log-zchangeat          = ztime.
          ls_it_log-changing_operation = 'CREATE'.
          APPEND ls_it_log TO lt_it_log.
        ENDLOOP.

        IF lt_it_log IS NOT INITIAL.
*          INSERT ZIPD_RCPT_IT_LOG FROM TABLE @LT_IT_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " UPDATE LOGGING - Header & Item
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF update-zhims_i_ipd_rcpt_hd IS NOT INITIAL.

      lt_zipd_rcpt_hd = CORRESPONDING #( update-zhims_i_ipd_rcpt_hd MAPPING
        paymenttype   = paymenttype
        receiptid     = receiptid
        patientid     = patientid
        finalpid      = finalpid
        advpatid      = advpatid
        admissionno   = admissionno
        patname       = patname
        bedno         = bedno
        paydate       = paydate
        paytime       = paytime
        receiptamount = receiptamount
        billamount    = billamount
        rectype       = rectype
        billtype      = billtype
        cuky          = cuky
        remarks       = remarks
        attachment    = attachment
        mimetype      = mimetype
        filename      = filename
        zcreatedby    = zcreatedby
        zcreatedat    = zcreatedat
        zchngdby      = zchngdby
        llastchanged  = llastchanged
        zlastchanged  = zlastchanged ).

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

      LOOP AT lt_zipd_rcpt_hd INTO DATA(ls_hd_upd).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_hd_log.
        MOVE-CORRESPONDING ls_hd_upd TO ls_hd_log.
        ls_hd_log-logid              = lv_number.
        ls_hd_log-zchangedby         = sy-uname.
        ls_hd_log-zchangeat          = ztime.
        ls_hd_log-changing_operation = 'UPDATE'.
        APPEND ls_hd_log TO lt_hd_log.
      ENDLOOP.

      IF lt_hd_log IS NOT INITIAL.
*        INSERT ZIPD_RCPT_HD_LOG FROM TABLE @LT_HD_LOG.
      ENDIF.

      " Child Items - UPDATE
      IF update-zhims_i_ipd_rcpt_item IS NOT INITIAL.
        lt_zipd_rcpt_item = CORRESPONDING #( update-zhims_i_ipd_rcpt_item MAPPING
          paymenttype   = paymenttype
          receiptid     = receiptid
          slno          = slno
          patientid     = patientid
          finalpid      = finalpid
          advpatid      = advpatid
          admissionno   = admissionno
          bedno         = bedno
          paymentmode   = paymentmode
          ipdamount     = ipdamount
          marchantbank  = marchantbank
          traceno       = traceno
          approvalcode  = approvalcode
          ecsno         = ecsno
          chequeno      = chequeno
          documentsno   = documentsno
          ipddate       = ipddate
          bank          = bank
          cuky          = cuky
          llastchanged  = llastchanged
          zlastchanged  = zlastchanged ).

        LOOP AT lt_zipd_rcpt_item INTO DATA(ls_it_upd).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_it_log.
          MOVE-CORRESPONDING ls_it_upd TO ls_it_log.
          ls_it_log-logid              = lv_number.
          ls_it_log-zchangedby         = sy-uname.
          ls_it_log-zchangeat          = ztime.
          ls_it_log-changing_operation = 'UPDATE'.
          APPEND ls_it_log TO lt_it_log.
        ENDLOOP.

        IF lt_it_log IS NOT INITIAL.
*          INSERT ZIPD_RCPT_IT_LOG FROM TABLE @LT_IT_LOG.
        ENDIF.
      ENDIF.
    ENDIF.

    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " DELETE LOGGING - Header & Item
    """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    IF delete-zhims_i_ipd_rcpt_hd IS NOT INITIAL.

      lt_zipd_rcpt_hd = CORRESPONDING #( delete-zhims_i_ipd_rcpt_hd MAPPING
        paymenttype   = paymenttype
        receiptid     = receiptid
*        patientid     = patientid
*        finalpid      = finalpid
*        advpatid      = advpatid
*        admissionno   = admissionno
*        patname       = patname
*        bedno         = bedno
*        paydate       = paydate
*        paytime       = paytime
*        receiptamount = receiptamount
*        billamount    = billamount
*        rectype       = rectype
*        billtype      = billtype
*        cuky          = cuky
*        remarks       = remarks
*        attachment    = attachment
*        mimetype      = mimetype
*        filename      = filename
*        zcreatedby    = zcreatedby
*        zcreatedat    = zcreatedat
*        zchngdby      = zchngdby
*        llastchanged  = llastchanged
*        zlastchanged  = zlastchanged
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

      LOOP AT lt_zipd_rcpt_hd INTO DATA(ls_hd_del).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_hd_log.
        MOVE-CORRESPONDING ls_hd_del TO ls_hd_log.
        ls_hd_log-logid              = lv_number.
        ls_hd_log-zchangedby         = sy-uname.
        ls_hd_log-zchangeat          = ztime.
        ls_hd_log-changing_operation = 'DELETE'.
        APPEND ls_hd_log TO lt_hd_log.
      ENDLOOP.

      IF lt_hd_log IS NOT INITIAL.
*        INSERT ZIPD_RCPT_HD_LOG FROM TABLE @LT_HD_LOG.
      ENDIF.

      " Child Items - DELETE
      IF delete-zhims_i_ipd_rcpt_item IS NOT INITIAL.
        lt_zipd_rcpt_item = CORRESPONDING #( delete-zhims_i_ipd_rcpt_item MAPPING
          paymenttype   = paymenttype
          receiptid     = receiptid
          slno          = slno
*          patientid     = patientid
*          finalpid      = finalpid
*          advpatid      = advpatid
*          admissionno   = admissionno
*          bedno         = bedno
*          paymentmode   = paymentmode
*          ipdamount     = ipdamount
*          marchantbank  = marchantbank
*          traceno       = traceno
*          approvalcode  = approvalcode
*          ecsno         = ecsno
*          chequeno      = chequeno
*          documentsno   = documentsno
*          ipddate       = ipddate
*          bank          = bank
*          cuky          = cuky
*          llastchanged  = llastchanged
*          zlastchanged  = zlastchanged
).

        LOOP AT lt_zipd_rcpt_item INTO DATA(ls_it_del).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_it_log.
          MOVE-CORRESPONDING ls_it_del TO ls_it_log.
          ls_it_log-logid              = lv_number.
          ls_it_log-zchangedby         = sy-uname.
          ls_it_log-zchangeat          = ztime.
          ls_it_log-changing_operation = 'DELETE'.
          APPEND ls_it_log TO lt_it_log.
        ENDLOOP.

        IF lt_it_log IS NOT INITIAL.
*          INSERT ZIPD_RCPT_IT_LOG FROM TABLE @LT_IT_LOG.
        ENDIF.
      ENDIF.
    ENDIF.


    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    " End Of LOG Mechanism | Pritam Chattopadhyay
    """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_rcpt_item DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_rcpt_item RESULT result.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_item~calculatenetamt.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_rcpt_item~mandatory_field_check.
    METHODS fetchpatid FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_item~fetchpatid.
    METHODS check_adm_id FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_rcpt_item~check_adm_id.

ENDCLASS.

CLASS lhc_zhims_i_ipd_rcpt_item IMPLEMENTATION.

  METHOD get_instance_features.

    SELECT FROM zvh_paymnt_mode FIELDS value_position, text  INTO TABLE @DATA(lt_paymentmode).
    SORT: lt_paymentmode BY value_position.
    DATA(lv_credit)  =  lt_paymentmode[ 1 ]-text .
    DATA(lv_debit)   =  lt_paymentmode[ 2 ]-text .
    DATA(lv_cash)    =  lt_paymentmode[ 3 ]-text .
    DATA(lv_cheque)  =  lt_paymentmode[ 4 ]-text .
    DATA(lv_demand)  =  lt_paymentmode[ 5 ]-text .
    DATA(lv_ecs)     =  lt_paymentmode[ 6 ]-text .
    DATA(lv_paytm)   =  lt_paymentmode[ 7 ]-text .
    DATA(lv_sbi)     =  lt_paymentmode[ 8 ]-text .
    DATA(lv_voucher) =  lt_paymentmode[ 9 ]-text .

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_rcpt_item
*        FIELDS ( paymentmode )
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_custstatus).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPRCPT_ITM'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    LOOP AT lt_custstatus INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zipd_rcpt_item
         WHERE receiptid = @ls_custstatus-receiptid
         AND paymenttype = @ls_custstatus-paymenttype
         AND slno = @ls_custstatus-slno
         INTO @DATA(ls_item).

      SELECT SINGLE * FROM zipd_disward
      WHERE admissionid = @ls_custstatus-admissionno
      INTO @DATA(ls_disward).

      APPEND VALUE #(
        %tky = ls_custstatus-%tky


        %field-marchantbank = COND #( WHEN ls_custstatus-paymentmode = lv_debit
                                       OR ls_custstatus-paymentmode = lv_credit
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
        %field-traceno = COND #( WHEN ls_custstatus-paymentmode = lv_debit
                                  OR ls_custstatus-paymentmode = lv_credit
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-approvalcode = COND #( WHEN ls_custstatus-paymentmode = lv_debit
                                    OR ls_custstatus-paymentmode = lv_credit
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-ecsno = COND #( WHEN ls_custstatus-paymentmode = lv_ecs
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-chequeno = COND #( WHEN ls_custstatus-paymentmode = lv_cheque
                                   OR ls_custstatus-paymentmode = lv_demand
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-documentsno = COND #( WHEN ls_custstatus-paymentmode = lv_paytm
                                   OR ls_custstatus-paymentmode = lv_sbi
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-ipddate = COND #( WHEN ls_custstatus-paymentmode = lv_cheque
                                   OR ls_custstatus-paymentmode = lv_demand
                                   OR ls_custstatus-paymentmode = lv_ecs
                                   OR ls_custstatus-paymentmode = lv_paytm
                                   OR ls_custstatus-paymentmode = lv_sbi
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-bank = COND #( WHEN ls_custstatus-paymentmode = lv_cheque
                                   OR ls_custstatus-paymentmode = lv_demand
                                   OR ls_custstatus-paymentmode = lv_ecs
                                   OR ls_custstatus-paymentmode = lv_paytm
                                   OR ls_custstatus-paymentmode = lv_sbi
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )

         %update = COND #(  WHEN   ( ls_auth-updateflag = abap_true AND
                                   ls_disward-diswardid IS INITIAL )
                                   OR ls_item IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

         %delete = COND #(  WHEN   ls_auth-deleteflag = abap_true AND
                                   ls_disward-diswardid IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

*         %update = COND #(  WHEN ls_item IS INITIAL
*                                   THEN if_abap_behv=>fc-o-enabled
*                                   ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD fetchpatid.

    DATA: lv_patid      TYPE zhims_i_ipd_rcpt_item-patientid,
          lv_advpatid   TYPE zhims_i_ipd_rcpt_item-advpatid,
          lv_finalpatid TYPE zhims_i_ipd_rcpt_item-finalpid,
          lv_admid      TYPE zhims_i_ipd_rcpt_item-admissionno.

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_rcpt_hdr)
    ENTITY zhims_i_ipd_rcpt_item ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_rcpt_item).

    LOOP AT lt_rcpt_hdr INTO DATA(ls_rcpt_hdr).
      LOOP AT lt_rcpt_item INTO DATA(ls_rcpt_item).

*      SELECT SINGLE * FROM zipd_rcpt_hd
*      WHERE receiptid = @ls_recp_item-Receiptid
*      INTO @DATA(ls_rcpt_hdr).

        IF ls_rcpt_item-receiptid IS NOT INITIAL.
          lv_patid = ls_rcpt_hdr-patientid.
          lv_advpatid = ls_rcpt_hdr-advpatid.
          lv_finalpatid = ls_rcpt_hdr-finalpid.
          lv_admid = ls_rcpt_hdr-admissionno.
        ENDIF.

        MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_rcpt_item
        UPDATE FIELDS ( patientid advpatid finalpid admissionno )
        WITH VALUE #( (
                           %key        = ls_rcpt_item-%key
                           %is_draft   = ls_rcpt_item-%is_draft
                           patientid   = lv_patid
                           advpatid    = lv_advpatid
                           finalpid    = lv_finalpatid
                           admissionno = lv_admid
                           %control = VALUE #(

                           patientid   = if_abap_behv=>mk-on
                           advpatid    = if_abap_behv=>mk-on
                           finalpid    = if_abap_behv=>mk-on
                           admissionno = if_abap_behv=>mk-on
                     ) ) ) .

      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD calculatenetamt.

    MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_rcpt_hd

        EXECUTE recalcnetamt
        FROM CORRESPONDING #( keys ).

  ENDMETHOD.

  METHOD mandatory_field_check.

    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_rcpt_item.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_rcpt_item.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_rcpt_item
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_rcpt_item.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_rcpt_item.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD check_adm_id.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_rcpt_item.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_rcpt_item.

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_item
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_rcpt_item).
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.

    LOOP AT it_rcpt_item INTO DATA(wa_rcpt_item)  .
      IF wa_rcpt_item-paymenttype = 'Final' OR wa_rcpt_item-Paymenttype = 'Advance'.
        IF  wa_rcpt_item-Admissionno IS INITIAL.
          failed_error-%key = wa_rcpt_item-%key.
          report_error-%element-%field-Admissionno = if_abap_behv=>mk-on.
          error_name =  wa_rcpt_item-Admissionno.

          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |Admissionno| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                             severity = if_abap_behv_message=>severity-error
                                             text       = |Admission id is missing| ).
          APPEND report_error  TO reported-zhims_i_ipd_rcpt_item.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_rcpt_item.
          CLEAR: failed_error.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_rcpt_hd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 8000000,
               c_max  TYPE i VALUE 8999999,
               c_code TYPE char03 VALUE 'IPR'.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_rcpt_hd RESULT result.
    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~sys_fields.
    METHODS recalcnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_rcpt_hd~recalcnetamt.
    METHODS classifyrectype FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~classifyrectype.
    METHODS print FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~print.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_rcpt_hd RESULT result.
    METHODS mandatory_field FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~mandatory_field.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_rcpt_hd RESULT result.
    METHODS classifybilltype FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~classifybilltype.
    METHODS statecheckfinalbill FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~statecheckfinalbill.
    METHODS print_rcpt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipd_rcpt_hd~print_rcpt.
    METHODS fetchname FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~fetchname.
    METHODS classsifybillamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~classsifybillamt.
    METHODS checkfbillamt FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipd_rcpt_hd~checkfbillamt.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_rcpt_hd.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_rcpt_hd\_child.

    METHODS:
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_zhims_i_ipd_rcpt_hd IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
*      SELECT SINGLE FROM zipd_rcpt_hd FIELDS MAX( receiptid )  INTO @DATA(id_max).
*
*    LOOP AT entities INTO DATA(entity).
*      id_max += 1.
*      entity-Receiptid = id_max.
*
*      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_ipd_rcpt_hd.
*  ENDLOOP.


    SELECT SINGLE FROM zipd_rcpt_hd FIELDS MAX( receiptid ) INTO @DATA(max_rcpt).
    SELECT SINGLE FROM zipd_rcpt_hd_dt FIELDS MAX( receiptid ) INTO @DATA(max_rcpt_dt).
    DATA(id_max) = CONV i( max_rcpt+3(7) ).
    DATA(id_max1) = CONV i( max_rcpt_dt+3(7) ).
*    IF id_max IS INITIAL.
*      id_max = c_min.
*    ELSE.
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
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.

*      entity-receiptid = id_max.
      entity-receiptid = |{ c_code }|  && |{ id_max }| .
      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
*      APPEND CORRESPONDING #( entity )
      TO mapped-zhims_i_ipd_rcpt_hd.
    ENDLOOP.

  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT receiptid AS rec_id, patientid AS pat_id, slno AS slno FROM zipd_rcpt_itm_dt
  FOR ALL ENTRIES IN @entities
  WHERE receiptid = @entities-receiptid
   INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE rec_id = @ls_final_key-receiptid
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).
*        SELECT SINGLE SLNO FROM ZIPD_RCPT_ITM_DT
*        WHERE RECEIPTID EQ @LS_FINAL_KEY-RECEIPTID
*        INTO @DATA(LV_ITEMTEMP).
*        IF LV_ITEMTEMP IS NOT INITIAL.
*          IF LV_ITEMNO = LV_ITEMTEMP .
        lv_itemno += 1.
*          ELSE.
*            LV_ITEMNO += 2.
*          ENDIF.
*        ELSE.
*          LV_ITEMNO += 1.
*        ENDIF.
**
**        lv_itemno += 1.
        ls_item-slno = lv_itemno.
        ls_item-receiptid = ls_final_key-receiptid.
        APPEND VALUE #( %cid = ls_item-%cid
                        %is_draft = ls_item-%is_draft
                        %key = ls_item-%key ) TO mapped-zhims_i_ipd_rcpt_item.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD sys_fields.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_ipd_rcpt_hd,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_ipd_rcpt_hd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_ipd_rcpt_hd.
    DATA: lv_date TYPE c LENGTH 11.

*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).


    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(ipd_rcpt)
     FAILED DATA(ipd_rcpt_read_failed).

*    lv_date = | { sys_date DATE = USER } |.
    MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
   ENTITY zhims_i_ipd_rcpt_hd

   UPDATE
   FIELDS ( paydate paytime ) WITH
     VALUE #( FOR rcpt IN ipd_rcpt (

                   %key = rcpt-%key
                   %is_draft = rcpt-%is_draft
*                   patientid = rcpt-patientid
                   receiptid = rcpt-receiptid
                   paydate = sys_date
                   paytime = systime_local

                %control = VALUE #(

                   paydate    = if_abap_behv=>mk-on
                   paytime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.

  ENDMETHOD.

  METHOD recalcnetamt.

    TYPES: BEGIN OF ty_total,
             netprice TYPE zhims_i_ipd_rcpt_hd-receiptamount,
             cuky     TYPE zhims_i_ipd_rcpt_hd-cuky,
           END OF ty_total.

    DATA: lt_total TYPE TABLE OF ty_total.
    DATA: lv_net TYPE   zhims_i_ipd_rcpt_hd-receiptamount.

    READ ENTITY IN LOCAL MODE zhims_i_ipd_rcpt_hd ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_header).

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd BY \_child  ALL FIELDS WITH
    CORRESPONDING #( it_header )
    RESULT DATA(it_item).


    LOOP AT it_header ASSIGNING FIELD-SYMBOL(<wa_header>).
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>) USING KEY entity
*       WHERE patientid = <wa_header>-patientid
*       AND admissionno = <wa_header>-admissionno
        WHERE paymenttype = <wa_header>-paymenttype
       AND receiptid = <wa_header>-receiptid.
*       AND Ipddate = <wa_header>-Paydate.
        APPEND VALUE #(
                        netprice = <wa_item>-ipdamount
                        cuky = 'INR'  )
            TO lt_total.

      ENDLOOP.
      LOOP AT lt_total INTO DATA(ls_total).
        lv_net += ls_total-netprice.
        <wa_header>-cuky = 'INR'.
      ENDLOOP.
      <wa_header>-receiptamount = lv_net.
      <wa_header>-cuky = 'INR'.

    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd
    UPDATE FIELDS ( receiptamount  cuky )
    WITH CORRESPONDING #( it_header ).

  ENDMETHOD.

  METHOD classifyrectype.

    DATA: lv_advrec TYPE zhims_i_ipd_rcpt_hd-rectype,
          lv_rec    TYPE zhims_i_ipd_rcpt_hd-rectype.

    SELECT FROM yvh_ipd_rcpt_paytype FIELDS value_position, text  INTO TABLE @DATA(lt_payment_type).
    SORT: lt_payment_type BY value_position.
    DATA(lv_adv)    =  lt_payment_type[ 1 ]-text .
    DATA(lv_final)  =  lt_payment_type[ 2 ]-text .
    DATA(lv_befadv) =  lt_payment_type[ 3 ]-text .

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_result).

    LOOP AT it_result ASSIGNING FIELD-SYMBOL(<wa_result>).
      IF <wa_result>-paymenttype = lv_befadv.
        <wa_result>-rectype = 'Advance Receipt'.
      ELSE.
        <wa_result>-rectype = 'Receipt'.
      ENDIF.
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd
    UPDATE FIELDS ( rectype )
    WITH CORRESPONDING #( it_result ).

  ENDMETHOD.

  METHOD classifybilltype.

*    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
*    ENTITY zhims_i_ipd_rcpt_hd ALL FIELDS WITH
*    CORRESPONDING #( keys )
*    RESULT DATA(it_final).
*
*    LOOP AT it_final ASSIGNING FIELD-SYMBOL(<wa_final>).
*      IF <wa_final>-Admissionno is NOT INITIAL.
*
*      SELECT SINGLE * FROM zipd_adm
*      WHERE adm_id = @<wa_final>-Admissionno
*      INTO @DATA(ls_adm).
*
*      SELECT SINGLE * FROM zbm_pharapp
*      WHERE payer = @ls_adm-payeruhid
*      INTO @DATA(ls_phar).
*
*      IF ls_phar-payer IS NOT INITIAL.
*        IF ls_phar-approved = 'YES'.
*          <wa_final>-Billtype = 'Part2 Receipt'.
*        ELSEIF ls_phar-approved = 'NO'.
*          <wa_final>-Billtype = 'Part1 Receipt'.
*        ENDIF.
*      ENDIF.
*
*     ENDIF.
*    ENDLOOP.
*    MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
*    ENTITY zhims_i_ipd_rcpt_hd
*    UPDATE FIELDS ( Billtype )
*    WITH CORRESPONDING #( it_final ).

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
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDRECEIPT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    SELECT FROM yvh_ipd_rcpt_paytype FIELDS value_position, text  INTO TABLE @DATA(lt_payment_type).
    SORT: lt_payment_type BY value_position.
    DATA(lv_adv)    =  lt_payment_type[ 1 ]-text .
    DATA(lv_final)  =  lt_payment_type[ 2 ]-text .
    DATA(lv_befadv) =  lt_payment_type[ 3 ]-text .

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_rcpt_hd ALL FIELDS
*        FIELDS ( paymenttype )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_paystatus).
    LOOP AT lt_paystatus INTO DATA(ls_paystatus).
      SELECT SINGLE * FROM zipd_rcpt_hd WHERE paymenttype = @ls_paystatus-paymenttype
            AND receiptid = @ls_paystatus-receiptid
            INTO @DATA(receiptdb).

      SELECT SINGLE * FROM zipd_disward
         WHERE admissionid = @ls_paystatus-admissionno
         INTO @DATA(ls_disword).
      APPEND VALUE #(

        %tky = ls_paystatus-%tky

        %assoc-_child  = COND #( WHEN ls_auth-createflag = abap_true
                              THEN if_abap_behv=>fc-o-enabled
                              ELSE if_abap_behv=>fc-o-disabled )


        %field-advpatid = COND #( WHEN ls_paystatus-paymenttype = lv_adv
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )

        %field-finalpid = COND #( WHEN ls_paystatus-paymenttype = lv_final
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )

        %field-patientid = COND #( WHEN ls_paystatus-paymenttype = lv_befadv
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )

       %field-billtype = COND #( WHEN ls_paystatus-paymenttype = lv_final
                                        THEN if_abap_behv=>fc-f-mandatory
                                        ELSE if_abap_behv=>fc-f-read_only )

        %action-edit  = COND #( WHEN (   ls_disword-diswardid IS INITIAL
                                   AND ls_auth-updateflag = abap_true )
                                   OR receiptdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN (   ls_disword-diswardid IS INITIAL
                                   AND ls_auth-updateflag = abap_true )
                                   OR receiptdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN (   ls_disword-diswardid IS INITIAL
                                   AND ls_auth-deleteflag = abap_true )
                                   OR receiptdb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

        %action-print_rcpt  = COND #( WHEN ls_paystatus-%is_draft = if_abap_behv=>mk-off
*        AND ls_auth-readflag = abap_true
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
                  ) TO result.
    ENDLOOP.

  ENDMETHOD.

  METHOD mandatory_field.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipd_rcpt_hd.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipd_rcpt_hd.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipd_rcpt_hd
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipd_rcpt_hd.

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

          APPEND reported_patient  TO reported-zhims_i_ipd_rcpt_hd.

        ENDIF.
      ENDLOOP.

    ENDLOOP.


  ENDMETHOD.

  METHOD print.

*    TYPES: BEGIN OF ty_ipd_rcpt_itm,
*             rcv_frm  TYPE zpatient_name,
*             amt_word TYPE c LENGTH 60,
*             pay_mode TYPE zipd_rcpt_item-paymentmode,
*             amt      TYPE zipd_rcpt_item-ipdamount,
*             doc_no   TYPE zipd_rcpt_item-documentsno,
*             bank     TYPE zipd_rcpt_item-bank,
*             date     TYPE zipd_rcpt_item-ipddate,
*           END OF ty_ipd_rcpt_itm.
*
*    TYPES: BEGIN OF ty_xml,
*             heading           TYPE c LENGTH 60,
*             receipt_no        TYPE zipd_rcpt_hd-receiptid,
*             inp_no            TYPE zipd_rcpt_hd-admissionno,
*             receipt_date_time TYPE zipd_rcpt_hd-paydate,
*             patient_code      TYPE zipd_rcpt_hd-patientid,
*             row1              TYPE STANDARD TABLE OF ty_ipd_rcpt_itm WITH NON-UNIQUE DEFAULT KEY,
*           END OF ty_xml.
*
*    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
*          wa_xml TYPE ty_xml.
*
*    DATA: wa_ipd_rcpt_itm TYPE ty_ipd_rcpt_itm,
*          it_ipd_rcpt_itm TYPE STANDARD TABLE OF ty_ipd_rcpt_itm.
**          ROW1        TYPE STANDARD TABLE OF TY_SPR_ITEM.
*
*    TYPES :
*      BEGIN OF ty_schema_body,
*        xsd_schema  TYPE xstring,
*        schema_name TYPE c LENGTH 30,
*        note        TYPE c LENGTH 280,
*      END OF ty_schema_body,
*      BEGIN OF ty_schema_body_in,
*        xsd_schema  TYPE string,
*        schema_name TYPE c LENGTH 30,
*        note        TYPE c LENGTH 280,
*      END OF ty_schema_body_in,
*      BEGIN OF ty_template_body,
*        xdp_template        TYPE xstring,
*        template_name       TYPE c LENGTH 30,
*        description         TYPE c LENGTH 280,
*        note                TYPE c LENGTH 280,
*        locale              TYPE c LENGTH 6,
*        language            TYPE c LENGTH 280,
*        master_language     TYPE c LENGTH 280,
*        business_area       TYPE c LENGTH 280,
*        business_department TYPE c LENGTH 280,
*      END OF ty_template_body,
*      BEGIN OF ty_template_body_in,
*        xdp_template        TYPE string,
*        template_name       TYPE c LENGTH 30,
*        description         TYPE c LENGTH 280,
*        note                TYPE c LENGTH 280,
*        locale              TYPE c LENGTH 6,
*        language            TYPE c LENGTH 280,
*        master_language     TYPE c LENGTH 280,
*        business_area       TYPE c LENGTH 280,
*        business_department TYPE c LENGTH 280,
*      END OF ty_template_body_in,
*      tt_templates TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,
*      BEGIN OF ty_form_body,
*        form_name   TYPE c LENGTH 30,
*        description TYPE c LENGTH 280,
*        note        TYPE c LENGTH 30,
*      END OF ty_form_body,
*      tt_forms TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,
*      BEGIN OF ty_version_history,
*        version_object_id      TYPE string,
*        version_number         TYPE string,
*        is_latest_version      TYPE abap_boolean,
*        last_modification_date TYPE string,
*      END OF ty_version_history,
*      tt_versions TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.
*
*    DATA: rs_form TYPE ty_form_body.
*    DATA: rs_form_rcpt TYPE ty_form_body.
*    DATA: rs_template TYPE ty_template_body.
*    DATA: rs_template_rcpt TYPE ty_template_body.
*
*    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
*      ENTITY zhims_i_ipd_rcpt_hd  ALL FIELDS WITH
*       CORRESPONDING #( keys )
*      RESULT DATA(lt_ipd_rcpt_pdf)           "IPD Receipt
*       FAILED DATA(lt_ipd_rcpt_pdf_failed).
*
*    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
* ENTITY zhims_i_ipd_rcpt_hd BY \_child
* ALL FIELDS WITH CORRESPONDING #( lt_ipd_rcpt_pdf )
* RESULT DATA(lt_ipd_rcpt_item_pdf)
* FAILED DATA(lt_ipd_rcpt_item_pdf_failed).
*
*    LOOP AT lt_ipd_rcpt_pdf ASSIGNING FIELD-SYMBOL(<fs_ipd_rcpt_pdf>).
*      SELECT SINGLE zgender, zage, full_name, adm_date
*      FROM zipd_adm
*      WHERE adm_id EQ @<fs_ipd_rcpt_pdf>-admissionno INTO ( @DATA(lv_gender), @DATA(lv_age), @DATA(lv_fname), @DATA(adm_date) ).
*
**      WA_XML-HEADING           = 'ADVANCE MONEY RECEIPT'.
*      wa_xml-receipt_no        = <fs_ipd_rcpt_pdf>-receiptid.
*      wa_xml-inp_no            = <fs_ipd_rcpt_pdf>-admissionno.
*      wa_xml-receipt_date_time = <fs_ipd_rcpt_pdf>-paydate.
*      IF <fs_ipd_rcpt_pdf>-paymenttype EQ 'Advance'.
*        wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-advpatid.
*        wa_xml-heading           = 'ADVANCE MONEY RECEIPT'.
*
*      ELSEIF <fs_ipd_rcpt_pdf>-paymenttype EQ 'Final'.
*        wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-finalpid.
*        wa_xml-heading           = 'FINAL MONEY RECEIPT'.
*
*      ELSEIF <fs_ipd_rcpt_pdf>-paymenttype EQ 'Advance Before Admission'. "'Advance Before Admission      '.
*        wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-patientid.
*        wa_xml-heading           = 'ADVANCE MONEY RECEIPT'.
*
*      ENDIF.
*    ENDLOOP.
*
** ADVANCE
** FINAL
** AD BEF ADM
*
*    LOOP AT lt_ipd_rcpt_item_pdf ASSIGNING FIELD-SYMBOL(<fs_ipd_rcpt_item_pdf>).
*
*      wa_ipd_rcpt_itm-rcv_frm  = lv_fname.
*      wa_ipd_rcpt_itm-amt_word = ' '.
*      wa_ipd_rcpt_itm-pay_mode = <fs_ipd_rcpt_item_pdf>-paymentmode.
*      wa_ipd_rcpt_itm-amt      = <fs_ipd_rcpt_item_pdf>-ipdamount.
*      wa_ipd_rcpt_itm-doc_no   = <fs_ipd_rcpt_item_pdf>-documentsno.
*      wa_ipd_rcpt_itm-bank     = <fs_ipd_rcpt_item_pdf>-bank.
*      wa_ipd_rcpt_itm-date     = <fs_ipd_rcpt_item_pdf>-ipddate.
**
*      APPEND wa_ipd_rcpt_itm TO it_ipd_rcpt_itm.
**      APPEND WA_SPR_ITEM TO ROW1.
*      CLEAR: wa_ipd_rcpt_itm.
*
*    ENDLOOP.
*
*    IF wa_xml IS NOT INITIAL.
*      MOVE-CORRESPONDING it_ipd_rcpt_itm TO wa_xml-row1.
**    ELSE.
**      MOVE-CORRESPONDING IT_SPR_ITEM TO wa_xml-ipd_item.
*    ENDIF.
*
*    DATA: ls_cookies TYPE if_web_http_request=>cookies .
*    DATA: base64encoder TYPE REF TO cl_web_http_utility.
*    DATA(demo_mode) = abap_false.
*
*    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
*    DATA tpuser TYPE string.
*    DATA tppassword TYPE string.
*
*    http_header_fields = VALUE #( ( name = 'token_type' value = 'bearer' )
*                                  ( name = 'x-csrf-token' value = 'fetch' )
*                                  ).
*
*    DATA: lo_xml_conv TYPE REF TO cl_sxml_string_writer.
*
*    lo_xml_conv = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
*
*    CALL TRANSFORMATION zyipd_receipt SOURCE root = wa_xml  RESULT XML lo_xml_conv.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination) =
*             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*
*        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .
*
*        "adding headers
*        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
*        lo_web_http_request->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'token_type' value = 'bearer' )
*         ) ).
*
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        lo_web_http_client->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*
*        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).  "--> works
*        DATA(http_status_code) = http_response->get_status( ).
*        DATA(x_csrf_token) =  http_response->get_header_field( 'x-csrf-token' ).
*
*
*        DATA(cookies) = http_response->get_cookies(  ).
*        DATA(http_response_body) =  http_response->get_text( ).
*
*        http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
*                              ( name = 'x-csrf-token' value =  x_csrf_token )
*                              ).
*        LOOP AT cookies ASSIGNING FIELD-SYMBOL(<fs_cookies_ipd>).
*          lo_web_http_client->get_http_request(  )->set_cookie( i_name = <fs_cookies_ipd>-name i_path = <fs_cookies_ipd>-path i_value = <fs_cookies_ipd>-value
*                                                         i_domain = <fs_cookies_ipd>-domain i_expires = <fs_cookies_ipd>-expires i_secure = <fs_cookies_ipd>-secure ).
*        ENDLOOP.
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*
*        "set request method and execute request
*        DATA(lo_web_http_response) = lo_web_http_client->execute( if_web_http_client=>get ).
*        DATA(bearer) = lo_web_http_response->get_header_field( 'access_token' ).
*        DATA(lv_response) = lo_web_http_response->get_text( ).
*        DATA(lv_header) = lo_web_http_response->get_header_field( i_name = 'access_token' ).
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*    SPLIT lv_response AT ',' INTO TABLE DATA(itab).
*
*    LOOP AT itab INTO DATA(ls_tab).
*
*      IF sy-tabix EQ 1.
*        SHIFT ls_tab BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(w_len) = strlen( ls_tab ).
*        w_len = w_len - 1.
**        subtract 1 from W_LEN.
*        DATA(lv_token) = ls_tab+0(w_len).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.
*
*      ENDIF.
*
*    ENDLOOP.
*
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination2) =
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_RECEIPT' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client2) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2 ) .
*
*        "adding headers
*        DATA(lo_web_http_request2) = lo_web_http_client2->get_http_request( ).
*        lo_web_http_request2->set_header_fields( VALUE #(
*        (  name = if_web_http_header=>authorization value = bearer_token )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = if_web_http_header=>accept value = 'application/json' )
*         ) ).
*
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response2) = lo_web_http_client2->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error.
*            "handle exception
*        ENDTRY.
*        DATA(lv_response2) = lo_web_http_response2->get_text( ).
*
*
*        DATA lr_data TYPE REF TO data.
*        lr_data = /ui2/cl_json=>generate(
*          json = lv_response2
*          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*        ).
*        IF lr_data IS BOUND.
*          ASSIGN lr_data->* TO FIELD-SYMBOL(<data>).
*          __json2abap(
*            EXPORTING
*              ir_input_data = <data>
*            CHANGING
*              cr_abap_data = rs_form
*          ).
*
*        ENDIF.
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*
*    ENDTRY.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination3) =
*             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_RECEIPT/templates/ZYIPD_RECEIPT' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client3) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3 ) .
*
*        "adding headers
*        DATA(lo_web_http_request3) = lo_web_http_client3->get_http_request( ).
*        lo_web_http_request3->set_header_fields( VALUE #(
*        (  name = 'Authorization' value = bearer_token )
*        (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  name = 'DataServiceVersion' value = '2.0' )
*        (  name = 'Accept' value = 'application/json' )
*        (  name = 'Content-Type' value = 'application/json' )
*         ) ).
*
*        TRY.
*            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_RECEIPT/ZYIPD_RECEIPT"}' ).
*          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).
*
*        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
*          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).
*
*        ENDTRY.
*        DATA(lv_response3) = lo_web_http_response3->get_text( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
*        "error handling
*    ENDTRY.
*
*
*    DATA lr_data2 TYPE REF TO data.
*    lr_data2 = /ui2/cl_json=>generate(
*  json = lv_response3
*  pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*).
*    IF lr_data2 IS BOUND.
*      ASSIGN lr_data2->* TO FIELD-SYMBOL(<data2_opd>).
*      __json2abap(
*          EXPORTING
*            ir_input_data = <data2_opd>
*          CHANGING
*            cr_abap_data = rs_template
*      ).
*    ENDIF.
*
***********************************************************************
*
***********************************************************************
*    DATA(ls_output) = lo_xml_conv->get_output(  ).
*    TRY.
*        cl_fp_ads_util=>render_4_pq(
*          EXPORTING
*            iv_locale       = 'en_US'
*            iv_pq_name      = 'PRINT_QUEUE'
*            iv_xml_data     = ls_output
*            iv_xdp_layout   = rs_template-xdp_template
*            is_options      = VALUE #(
*              trace_level = 2 "Use 0 in production environment
*            )
*          IMPORTING
*            ev_trace_string = DATA(lv_trace)
*            ev_pdl          = DATA(lv_pdf)
*        ).
*
*      CATCH cx_fp_ads_util.
*        "handle exception
*    ENDTRY.
*    <fs_ipd_rcpt_pdf>-attachment = lv_pdf.
*    <fs_ipd_rcpt_pdf>-mimetype = 'APPLICATION/PDF'.
*    CONCATENATE <fs_ipd_rcpt_pdf>-admissionno '.PDF' INTO <fs_ipd_rcpt_pdf>-filename.
*    MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
*    ENTITY zhims_i_ipd_rcpt_hd
*    UPDATE FIELDS ( attachment mimetype filename )
*    WITH CORRESPONDING #( lt_ipd_rcpt_pdf )
*    REPORTED DATA(report_pdf)
*    FAILED DATA(failed_pdf).
*  ENDMETHOD.
*
*  METHOD statecheckfinalbill.
*    DATA report_error LIKE LINE OF reported-zhims_i_ipd_rcpt_hd.
*    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_rcpt_hd.
*    DATA lv_exqty TYPE i.
*    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
*    ENTITY zhims_i_ipd_rcpt_hd
*    ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(it_rcpt).
*    LOOP AT it_rcpt INTO DATA(wa_rcpt)  .
*      IF wa_rcpt-Paymenttype = 'Advance' OR wa_rcpt-Paymenttype = 'ADVANCE'.
*        SELECT SINGLE diswardid FROM zipd_disward
*          WHERE patientid = @wa_rcpt-Advpatid
*          AND admissionid = @wa_rcpt-Admissionno
*          INTO @DATA(lv_diswardno).
*        IF lv_diswardno IS NOT INITIAL.
*          failed_error-%key = wa_rcpt-%key.
*          report_error-%element-%field-Paymenttype = if_abap_behv=>mk-on.
*          report_error-%msg = new_message_with_text(
*                                             severity = if_abap_behv_message=>severity-error
*                                             text       = |Payment is not allowed.| ).
*          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
*          CLEAR: report_error.
*          APPEND failed_error TO failed-zhims_i_ipd_rcpt_hd.
*          CLEAR: failed_error.
*        ENDIF.
*        SELECT SINGLE status FROM zipd_fbill_hdr
*        WHERE adm_id = @wa_rcpt-Admissionno
*        AND patient_id = @wa_rcpt-Advpatid
**        and ipd_bill = @wa_rcpt-
*        INTO @DATA(lv_state).
*        IF lv_state = 'FINAL'.
*          failed_error-%key = wa_rcpt-%key.
*          report_error-%element-%field-Paymenttype = if_abap_behv=>mk-on.
*          report_error-%msg = new_message_with_text(
*                                             severity = if_abap_behv_message=>severity-error
*                                             text       = |Advance payment is not possible| ).
*          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
*          CLEAR: report_error.
*          report_error-%msg = new_message_with_text(
*                                             severity = if_abap_behv_message=>severity-error
*                                             text       = |Final bill is created.| ).
*          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
*          CLEAR: report_error.
*          APPEND failed_error TO failed-zhims_i_ipd_rcpt_hd.
*          CLEAR: failed_error.
*        ENDIF.
*
*      ENDIF.
*    ENDLOOP.
  ENDMETHOD.


  METHOD print_rcpt.

    TYPES: BEGIN OF ty_ipd_rcpt_itm,
             recept_item TYPE string,
           END OF ty_ipd_rcpt_itm.

    TYPES: BEGIN OF ty_xml,
             heading           TYPE c LENGTH 60,
             receipt_no        TYPE zipd_rcpt_hd-receiptid,
             inp_no            TYPE zipd_rcpt_hd-admissionno,
             receipt_date_time TYPE zvdate,
             receipt_time      TYPE zipd_rcpt_hd-paytime,
             patient_code      TYPE zipd_rcpt_hd-patientid,
             row1              TYPE STANDARD TABLE OF ty_ipd_rcpt_itm WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

    DATA: wa_ipd_rcpt_itm TYPE ty_ipd_rcpt_itm,
          it_ipd_rcpt_itm TYPE STANDARD TABLE OF ty_ipd_rcpt_itm.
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
    DATA: lv_patname TYPE string.
    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_rcpt_hd  ALL FIELDS WITH
       CORRESPONDING #( keys )
      RESULT DATA(lt_ipd_rcpt_pdf)           "IPD Receipt
       FAILED DATA(lt_ipd_rcpt_pdf_failed).

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
 ENTITY zhims_i_ipd_rcpt_hd BY \_child
 ALL FIELDS WITH CORRESPONDING #( lt_ipd_rcpt_pdf )
 RESULT DATA(lt_ipd_rcpt_item_pdf)
 FAILED DATA(lt_ipd_rcpt_item_pdf_failed).

    LOOP AT lt_ipd_rcpt_pdf ASSIGNING FIELD-SYMBOL(<fs_ipd_rcpt_pdf>).
      SELECT SINGLE zgender, zage, full_name, adm_date
      FROM zipd_adm
      WHERE adm_id EQ @<fs_ipd_rcpt_pdf>-admissionno INTO ( @DATA(lv_gender), @DATA(lv_age), @DATA(lv_fname), @DATA(adm_date) ).

      wa_xml-receipt_no        = <fs_ipd_rcpt_pdf>-receiptid.
      wa_xml-inp_no            = <fs_ipd_rcpt_pdf>-admissionno.
      wa_xml-receipt_date_time = <fs_ipd_rcpt_pdf>-paydate.
      wa_xml-receipt_time      = <fs_ipd_rcpt_pdf>-paytime.
      IF <fs_ipd_rcpt_pdf>-paymenttype EQ 'Advance'.
        wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-advpatid.
        wa_xml-heading           = 'ADVANCE MONEY RECEIPT'.
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @<fs_ipd_rcpt_pdf>-advpatid
        INTO @DATA(lv_location).
      ELSEIF <fs_ipd_rcpt_pdf>-paymenttype EQ 'Final'.
        IF <fs_ipd_rcpt_pdf>-billtype EQ 'PART1'.               " Changed By Sudipta on 16.04.25
          wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-finalpid.
          wa_xml-heading           = 'FINAL MONEY RECEIPT(Part-1)'.

        ELSEIF <fs_ipd_rcpt_pdf>-billtype EQ 'PART2'.
          wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-finalpid.
          wa_xml-heading           = 'FINAL MONEY RECEIPT(Part-2)'.
        ENDIF.
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
                WHERE customerid = @<fs_ipd_rcpt_pdf>-finalpid
                INTO @lv_location.
      ELSEIF <fs_ipd_rcpt_pdf>-paymenttype EQ 'Advance Before Admission'. "'Advance Before Admission      '.
        wa_xml-patient_code      = <fs_ipd_rcpt_pdf>-patientid.
        wa_xml-heading           = 'ADVANCE MONEY RECEIPT'.
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
                WHERE customerid = @<fs_ipd_rcpt_pdf>-patientid
                INTO @lv_location.
      ENDIF.


      LOOP AT lt_ipd_rcpt_item_pdf ASSIGNING FIELD-SYMBOL(<fs_item>).
        SELECT SINGLE * FROM zpatient_reg
                             WHERE customerid EQ @wa_xml-patient_code
                             INTO  @DATA(ls_patreg).
        IF ls_patreg IS NOT INITIAL.
          CONCATENATE ls_patreg-ztitle ls_patreg-zfname ls_patreg-zmname ls_patreg-zlname INTO lv_patname SEPARATED BY space.
        ELSE.
          lv_patname = <fs_ipd_rcpt_pdf>-patname.
        ENDIF.
        DATA(lv_amount) = CONV char15( <fs_item>-ipdamount ).
        SHIFT lv_amount LEFT DELETING LEADING space.
        DATA(lv_date) = |{  <fs_item>-ipddate DATE = USER }|.
        CONCATENATE 'Received with thanks from' lv_patname ', by' <fs_item>-paymentmode '( Rs.' lv_amount ')' 'Document No.' <fs_item>-documentsno 'Bank ' <fs_item>-bank 'Date' lv_date INTO wa_ipd_rcpt_itm-recept_item SEPARATED BY space.

        APPEND wa_ipd_rcpt_itm TO it_ipd_rcpt_itm.

        CLEAR: wa_ipd_rcpt_itm.

      ENDLOOP.

      IF wa_xml IS NOT INITIAL.
        MOVE-CORRESPONDING it_ipd_rcpt_itm TO wa_xml-row1.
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

      CALL TRANSFORMATION zyipd_receipt SOURCE root = wa_xml  RESULT XML lo_xml_conv.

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
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_RECEIPT' ).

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
                 cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_RECEIPT/templates/ZYIPD_RECEIPT' ).
          ELSEIF lv_location = 'SILIGURI' .
            lo_http_destination3 =
                   cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYIPD_RECEIPT/templates/ZYIPD_RECEIPT_SILIGURI' ).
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
              lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYIPD_RECEIPT/ZYIPD_RECEIPT"}' ).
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
*          ev_pages
              ev_pdf = DATA(lv_pdf)
              ev_trace_string = DATA(lv_trace)

          ).

        CATCH cx_fp_ads_util INTO DATA(lx_fp_ads_util).
          DATA(pdf_error) = lx_fp_ads_util->get_longtext(  ).
          "handle exception
      ENDTRY.
      <fs_ipd_rcpt_pdf>-attachment = lv_pdf.
      <fs_ipd_rcpt_pdf>-mimetype = 'APPLICATION/PDF'.
      CONCATENATE <fs_ipd_rcpt_pdf>-admissionno '.PDF' INTO <fs_ipd_rcpt_pdf>-filename.
      MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
      ENTITY zhims_i_ipd_rcpt_hd
      UPDATE FIELDS ( attachment mimetype filename )
      WITH CORRESPONDING #( lt_ipd_rcpt_pdf )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDRECEIPT'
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
*    IF  requested_authorizations-%action-Edit = if_abap_behv=>mk-on.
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
  METHOD statecheckfinalbill.


  ENDMETHOD.

  METHOD checkfbillamt.
    DATA report_error LIKE LINE OF reported-zhims_i_ipd_rcpt_hd.
    DATA failed_error LIKE LINE OF failed-zhims_i_ipd_rcpt_hd.
    DATA lv_exqty TYPE i.

    DATA: recamt TYPE zhims_i_ipd_rcpt_hd-receiptamount.

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_rcpt).
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.

    LOOP AT it_rcpt INTO DATA(wa_rcpt)  .
      IF wa_rcpt-paymenttype = 'Final'.
        IF wa_rcpt-Finalpid IS INITIAL AND wa_rcpt-Admissionno IS INITIAL.
          failed_error-%key = wa_rcpt-%key.
          report_error-%element-%field-Receiptamount = if_abap_behv=>mk-on.
          error_name =  wa_rcpt-Finalpid.

          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |Finalpid| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                             severity = if_abap_behv_message=>severity-error
                                             text       = |Patient id is empty| ).
          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_rcpt_hd.
          CLEAR: failed_error.
        ENDIF.

*        SELECT SUM( receiptamount ) FROM zipd_rcpt_hd
*        WHERE finalpid = @wa_rcpt-Finalpid
*        AND admissionno = @wa_rcpt-Admissionno
*        AND billtype = @wa_rcpt-Billtype
*        INTO @DATA(lv_recAmt).
*        recamt = lv_recAmt + wa_rcpt-Receiptamount.

*        SELECT * FROM zipd_rcpt_hd
*        WHERE finalpid = @wa_rcpt-Finalpid
*        AND admissionno = @wa_rcpt-Admissionno
*        AND billtype = @wa_rcpt-Billtype
*        INTO TABLE @DATA(lt_rcpt).
*
*        LOOP AT lt_rcpt ASSIGNING FIELD-SYMBOL(<ls_rcpt>)
*         where receiptid = wa_rcpt-Receiptid.
*            <ls_rcpt>-receiptamount = wa_rcpt-Receiptamount.
*            SELECT SUM( receiptamount ) FROM zipd_rcpt_hd INTO TABLE lt_rcpt
*            WHERE finalpid = @<ls_rcpt>-Finalpid
*            AND admissionno = @<ls_rcpt>-Admissionno
*            AND billtype = @<ls_rcpt>-Billtype
*            INTO @DATA(lv_recAmt2).
*            recamt += lv_recAmt.
*            ENDLOOP.

*            SELECT SUM( receiptamount )  FROM zipd_rcpt_hd into TABLE @lt_rcpt
*            WHERE finalpid = @<ls_rcpt>-Finalpid
*            AND admissionno = @<ls_rcpt>-Admissionno
*            AND billtype = @<ls_rcpt>-Billtype
*            INTO @DATA(lv_recAmt2).

*        IF wa_rcpt-Billamount LT recamt.


*        IF wa_rcpt-Billamount LT wa_rcpt-Receiptamount.
*          failed_error-%key = wa_rcpt-%key.
*          report_error-%element-%field-Receiptamount = if_abap_behv=>mk-on.
*          error_name =  wa_rcpt-Receiptamount.
*
*          TRY.
*              error_label = xco_cp_abap_repository=>object->dtel->for( |Receiptamount| )->content( )->get_heading_field_label(  )-text.
*            CATCH cx_root.
*              error_label = error_name.
*          ENDTRY.
*          report_error-%msg = new_message_with_text(
*                                             severity = if_abap_behv_message=>severity-error
*                                             text       = |Receipt amount is grater than bill amount| ).
*          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
*          CLEAR: report_error.
*          APPEND failed_error TO failed-zhims_i_ipd_rcpt_hd.
*          CLEAR: failed_error.
*        ENDIF.

        IF wa_rcpt-billamount LE 0.
          failed_error-%key = wa_rcpt-%key.
          report_error-%element-%field-receiptamount = if_abap_behv=>mk-on.
          error_name =  wa_rcpt-billamount.

          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |Billamount| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                             severity = if_abap_behv_message=>severity-error
                                             text       = |Bill Amount is 0| ).
          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_rcpt_hd.
          CLEAR: failed_error.
        ENDIF.
      ELSEIF wa_rcpt-Paymenttype = 'Advance'.
        IF wa_rcpt-Advpatid IS INITIAL AND wa_rcpt-Admissionno IS INITIAL.
          failed_error-%key = wa_rcpt-%key.
          report_error-%element-%field-Receiptamount = if_abap_behv=>mk-on.
          error_name =  wa_rcpt-Advpatid.

          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |Advpatid| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                             severity = if_abap_behv_message=>severity-error
                                             text       = |Patient id is empty| ).
          APPEND report_error  TO reported-zhims_i_ipd_rcpt_hd.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_ipd_rcpt_hd.
          CLEAR: failed_error.
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD fetchname.

    DATA fullname TYPE c LENGTH 82.
    DATA admid TYPE c LENGTH 10.

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_rcpt).

    LOOP AT it_rcpt INTO DATA(ls_rcpt).

      IF ls_rcpt-paymenttype = 'Advance'.
        SELECT SINGLE * FROM zpatient_reg
        WHERE  customerid = @ls_rcpt-advpatid
        INTO @DATA(ls_name1).

        CONCATENATE ls_name1-zfname ls_name1-zmname ls_name1-zlname INTO fullname SEPARATED BY space.

        SELECT SINGLE admissionid FROM zvh_emr_paitent_adm
        WHERE customerid = @ls_rcpt-advpatid
        INTO @DATA(ls_adm).

        admid = ls_adm.

      ELSEIF ls_rcpt-paymenttype = 'Advance Before Admission'.
        SELECT SINGLE * FROM zpatient_reg
        WHERE  customerid = @ls_rcpt-patientid
        INTO @DATA(ls_name2).

        CONCATENATE ls_name2-zfname ls_name2-zmname ls_name2-zlname INTO fullname SEPARATED BY space.

      ELSEIF ls_rcpt-paymenttype = 'Final'.
        SELECT SINGLE * FROM zpatient_reg
        WHERE  customerid = @ls_rcpt-finalpid
        INTO @DATA(ls_name3).

        CONCATENATE ls_name3-zfname ls_name3-zmname ls_name3-zlname INTO fullname SEPARATED BY space.

        SELECT SINGLE admissionid FROM zvh_patient_id
        WHERE patientid = @ls_rcpt-finalpid
        INTO @DATA(ls_adm1).

        admid = ls_adm1.

      ENDIF.

      MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_rcpt_hd
        UPDATE FIELDS ( admissionno patname cuky )
        WITH VALUE #( (
                           %key        = ls_rcpt-%key
                           %is_draft   = ls_rcpt-%is_draft
                           admissionno = admid
                           patname     = fullname
                           cuky = 'INR'
                           %control = VALUE #(

                           admissionno   = if_abap_behv=>mk-on
                           patname   = if_abap_behv=>mk-on
                           cuky   = if_abap_behv=>mk-on
                     ) ) ) .

    ENDLOOP.
  ENDMETHOD.
  METHOD classsifybillamt.

    DATA: billamt TYPE zamount.

    READ ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
    ENTITY zhims_i_ipd_rcpt_hd
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_rcpt).

    LOOP AT it_rcpt INTO DATA(ls_rcpt).

      SELECT SINGLE * FROM zvh_emr_paitent_adm
      WHERE customerid = @ls_rcpt-advpatid
      INTO @DATA(ls_adm).
      IF ls_rcpt-paymenttype = 'Advance'.
        SELECT SINGLE misprodue FROM zipd_fbill_hdr
        WHERE patient_id = @ls_rcpt-advpatid
*        AND adm_id = @ls_rcpt-admissionno
        AND adm_id = @ls_adm-admissionid
        INTO @DATA(lv_amount).

        billamt = round( val = lv_amount dec = 0 ).

      ELSEIF ls_rcpt-paymenttype = 'Final'.
        IF ls_rcpt-billtype = 'PART1'.
*                          SELECT SINGLE fbillValue FROM zmis_fbill_list_ii
*                          WHERE patientId = @ls_rcpt-Finalpid
*                          AND admno = @ls_rcpt-Admissionno
*                          INTO @DATA(lv_amt1).

          SELECT SINGLE amount FROM zipd_fbill_hdr
          WHERE patient_id = @ls_rcpt-finalpid
          AND adm_id = @ls_rcpt-admissionno
          INTO @DATA(lv_amt1).

          billamt = round( val = lv_amt1 dec = 0 ).

        ELSEIF ls_rcpt-billtype = 'PART2'.
          SELECT SINGLE misconpayamt FROM zipd_fbill_hdr
          WHERE patient_id = @ls_rcpt-finalpid
          AND adm_id = @ls_rcpt-admissionno
          INTO @DATA(lv_amt2).

          billamt = round( val = lv_amt2 dec = 0 ).
        ENDIF.

      ELSE.
        billamt = 0.

      ENDIF.

      MODIFY ENTITIES OF zhims_i_ipd_rcpt_hd IN LOCAL MODE
        ENTITY zhims_i_ipd_rcpt_hd
        UPDATE FIELDS ( billamount cuky )
        WITH VALUE #( (
                           %key        = ls_rcpt-%key
                           %is_draft   = ls_rcpt-%is_draft
                           billamount = billamt
                           cuky = 'INR'
                           %control = VALUE #(

                           billamount   = if_abap_behv=>mk-on
                           cuky   = if_abap_behv=>mk-on
                     ) ) ) .

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
