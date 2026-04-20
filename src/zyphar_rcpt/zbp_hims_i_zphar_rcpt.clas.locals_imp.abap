CLASS lsc_zhims_i_zphar_rcpt DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.

CLASS lsc_zhims_i_zphar_rcpt IMPLEMENTATION.

  METHOD save_modified.

************************************************************************
* Class Implementation for Behavior Saver
************************************************************************

    "***************************************************************
    " Step 1: Declare all required internal tables and work areas
    "***************************************************************
    DATA: lt_zphar_rcpt     TYPE STANDARD TABLE OF zphar_rcpt,
          lt_rcpt_log       TYPE STANDARD TABLE OF zphar_rcpt_log,
          ls_rcpt_log       TYPE zphar_rcpt_log,

          lt_zphar_rcpt_itm TYPE STANDARD TABLE OF zphar_rcpt_itm,
          lt_rcpti_log      TYPE STANDARD TABLE OF zphar_rcpti_log,
          ls_rcpti_log      TYPE zphar_rcpti_log.

    DATA: ztime                TYPE tzntstmps,
          lv_object            TYPE c LENGTH 12 VALUE 'ZNR_PHRCPT',
          lv_interval          TYPE c LENGTH 2  VALUE '1',
          lv_quantity          TYPE n LENGTH 20 VALUE '1',
          lv_year              TYPE n LENGTH 4  VALUE 2025,
          lv_number            TYPE n LENGTH 20,
          lv_returned_quantity TYPE n LENGTH 20.

    DATA lo_get_number TYPE REF TO cl_numberrange_buffer.

    lo_get_number = cl_numberrange_buffer=>get_instance( ).

    "***************************************************************
    " CREATE Operation Logging
    "***************************************************************
    IF create-zhims_i_zphar_rcpt IS NOT INITIAL.

      lt_zphar_rcpt = CORRESPONDING #( create-zhims_i_zphar_rcpt
                                       MAPPING
*                                        CLIENT
                                        bill_no         = billno
                                        zpatient_id     = zpatientid
                                        rcptno          = rcptno
                                        zpatient_name   = pat_name
                                        zfname          = zfname
                                        zmname          = zmname
                                        zlname          = zlname
                                        zphar_no        = zpharno
                                        zdate           = zdate
                                        ztime           = ztime
                                        total_due_amt   = totaldueamt
                                        recpt_amt       = recptamt
                                        zrevsl_resn     = zrevslresn
                                        customer_status = customerstatus
                                        cuky            = cuky
                                        rcpt_attachment = rcpt_attachment
                                        rcpt_mtype      = rcpt_mtype
                                        rcpt_filename   = rcpt_filename
                                        zcreatedby      = zcreatedby
                                        zcreatedat      = zcreatedat
                                        zchngdby        = zchngdby
                                        zlcllastchanged = zlcllastchanged
                                        zlastchanged    = zlastchanged
      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_err_create_hdr).
      ENDTRY.

      LOOP AT lt_zphar_rcpt INTO DATA(ls_zphar_rcpt_create).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_rcpt_log.
        MOVE-CORRESPONDING ls_zphar_rcpt_create TO ls_rcpt_log.
        ls_rcpt_log-logid              = lv_number.
        ls_rcpt_log-zchangedby         = sy-uname.
        ls_rcpt_log-zchangeat          = ztime.
        ls_rcpt_log-changing_operation = 'CREATE'.
        APPEND ls_rcpt_log TO lt_rcpt_log.
      ENDLOOP.

      IF lt_rcpt_log IS NOT INITIAL.
        INSERT zphar_rcpt_log FROM TABLE @lt_rcpt_log.
      ENDIF.

      "-------------- Create Items Logging -----------------
      IF create-zhims_i_zphar_rcpt_itm IS NOT INITIAL.
        lt_zphar_rcpt_itm = CORRESPONDING #( create-zhims_i_zphar_rcpt_itm
                                             MAPPING
*                                             client         =
                                            bill_no         = billno
                                            zpatient_id     = zpatientid
                                            rcptno          = rcptno
                                            item_no         = itemno
                                            zpaymnt_mode    = zpaymntmode
                                            zamt            = zamt
                                            zmerchant_bank  = zmerchantbank
                                            trace_no        = traceno
                                            apprvl_code     = apprvlcode
                                            ecs_no          = ecsno
                                            cheque_dd_no    = chequeddno
                                            zdoc_no         = zdocno
                                            zdate           = zdate
                                            zbank           = zbank
                                            cuky            = cuky
*                                            rcpt_attachment =
*                                            rcpt_mtype      =
*                                            rcpt_filename   =
                                            zcreatedby      = zcreatedby
                                            zcreatedat      = zcreatedat
                                            zchngdby        = zchngdby
                                            zlcllastchanged = zlcllastchanged
                                            zlastchanged    = zlastchanged

        ).
        LOOP AT lt_zphar_rcpt_itm INTO DATA(ls_rcpt_itm_create).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rcpti_log.
          MOVE-CORRESPONDING ls_rcpt_itm_create TO ls_rcpti_log.
          ls_rcpti_log-logid              = lv_number.
          ls_rcpti_log-zchangedby         = sy-uname.
          ls_rcpti_log-zchangeat          = ztime.
          ls_rcpti_log-changing_operation = 'CREATE'.
          APPEND ls_rcpti_log TO lt_rcpti_log.
        ENDLOOP.
        IF lt_rcpti_log IS NOT INITIAL.
          INSERT zphar_rcpti_log FROM TABLE @lt_rcpti_log.
        ENDIF.
      ENDIF.

    ENDIF.

    "***************************************************************
    " UPDATE Operation Logging
    "***************************************************************
    IF update-zhims_i_zphar_rcpt IS NOT INITIAL.

      lt_zphar_rcpt = CORRESPONDING #( update-zhims_i_zphar_rcpt
                                        MAPPING
*                                        CLIENT
                                        bill_no         = billno
                                        zpatient_id     = zpatientid
                                        rcptno          = rcptno
                                        zpatient_name   = pat_name
                                        zfname          = zfname
                                        zmname          = zmname
                                        zlname          = zlname
                                        zphar_no        = zpharno
                                        zdate           = zdate
                                        ztime           = ztime
                                        total_due_amt   = totaldueamt
                                        recpt_amt       = recptamt
                                        zrevsl_resn     = zrevslresn
                                        customer_status = customerstatus
                                        cuky            = cuky
                                        rcpt_attachment = rcpt_attachment
                                        rcpt_mtype      = rcpt_mtype
                                        rcpt_filename   = rcpt_filename
                                        zcreatedby      = zcreatedby
                                        zcreatedat      = zcreatedat
                                        zchngdby        = zchngdby
                                        zlcllastchanged = zlcllastchanged
                                        zlastchanged    = zlastchanged
             ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_err_update_hdr).
      ENDTRY.

      LOOP AT lt_zphar_rcpt INTO DATA(ls_zphar_rcpt_upd).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_rcpt_log.
        MOVE-CORRESPONDING ls_zphar_rcpt_upd TO ls_rcpt_log.
        ls_rcpt_log-logid              = lv_number.
        ls_rcpt_log-zchangedby         = sy-uname.
        ls_rcpt_log-zchangeat          = ztime.
        ls_rcpt_log-changing_operation = 'UPDATE'.
        APPEND ls_rcpt_log TO lt_rcpt_log.
      ENDLOOP.

      IF lt_rcpt_log IS NOT INITIAL.
        INSERT zphar_rcpt_log FROM TABLE @lt_rcpt_log.
      ENDIF.

      "-------------- Update Items Logging -----------------
      IF update-zhims_i_zphar_rcpt_itm IS NOT INITIAL.
        lt_zphar_rcpt_itm = CORRESPONDING #( update-zhims_i_zphar_rcpt_itm
                                             MAPPING
*                                             client         =
                                            bill_no         = billno
                                            zpatient_id     = zpatientid
                                            rcptno          = rcptno
                                            item_no         = itemno
                                            zpaymnt_mode    = zpaymntmode
                                            zamt            = zamt
                                            zmerchant_bank  = zmerchantbank
                                            trace_no        = traceno
                                            apprvl_code     = apprvlcode
                                            ecs_no          = ecsno
                                            cheque_dd_no    = chequeddno
                                            zdoc_no         = zdocno
                                            zdate           = zdate
                                            zbank           = zbank
                                            cuky            = cuky
*                                            rcpt_attachment =
*                                            rcpt_mtype      =
*                                            rcpt_filename   =
                                            zcreatedby      = zcreatedby
                                            zcreatedat      = zcreatedat
                                            zchngdby        = zchngdby
                                            zlcllastchanged = zlcllastchanged
                                            zlastchanged    = zlastchanged
        ).
        LOOP AT lt_zphar_rcpt_itm INTO DATA(ls_rcpt_itm_upd).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rcpti_log.
          MOVE-CORRESPONDING ls_rcpt_itm_upd TO ls_rcpti_log.
          ls_rcpti_log-logid              = lv_number.
          ls_rcpti_log-zchangedby         = sy-uname.
          ls_rcpti_log-zchangeat          = ztime.
          ls_rcpti_log-changing_operation = 'UPDATE'.
          APPEND ls_rcpti_log TO lt_rcpti_log.
        ENDLOOP.
        IF lt_rcpti_log IS NOT INITIAL.
          INSERT zphar_rcpti_log FROM TABLE @lt_rcpti_log.
        ENDIF.
      ENDIF.

    ENDIF.

    "***************************************************************
    " DELETE Operation Logging
    "***************************************************************
    IF delete-zhims_i_zphar_rcpt IS NOT INITIAL.

      lt_zphar_rcpt = CORRESPONDING #( delete-zhims_i_zphar_rcpt
*                                       MAPPING
**                                        CLIENT
*                                        BILL_NO         = BILLNO
*                                        ZPATIENT_ID     = ZPATIENTID
*                                        RCPTNO          = RCPTNO
*                                        ZPATIENT_NAME   = PAT_NAME
*                                        ZFNAME          = ZFNAME
*                                        ZMNAME          = ZMNAME
*                                        ZLNAME          = ZLNAME
*                                        ZPHAR_NO        = ZPHARNO
*                                        ZDATE           = ZDATE
*                                        ZTIME           = ZTIME
*                                        TOTAL_DUE_AMT   = TOTALDUEAMT
*                                        RECPT_AMT       = RECPTAMT
*                                        ZREVSL_RESN     = ZREVSLRESN
*                                        CUSTOMER_STATUS = CUSTOMERSTATUS
*                                        CUKY            = CUKY
*                                        RCPT_ATTACHMENT = RCPT_ATTACHMENT
*                                        RCPT_MTYPE      = RCPT_MTYPE
*                                        RCPT_FILENAME   = RCPT_FILENAME
*                                        ZCREATEDBY      = ZCREATEDBY
*                                        ZCREATEDAT      = ZCREATEDAT
*                                        ZCHNGDBY        = ZCHNGDBY
*                                        ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                        ZLASTCHANGED    = ZLASTCHANGED
      ).

      TRY.
          lo_get_number->if_numberrange_buffer~number_get_main_memory(
            EXPORTING iv_object   = |{ lv_object }|
                      iv_interval = lv_interval
                      iv_quantity = lv_quantity
            IMPORTING ev_number   = lv_number
                      ev_returned_quantity = lv_returned_quantity ).
          SHIFT lv_number LEFT DELETING LEADING '0'.
        CATCH cx_number_ranges INTO DATA(lx_nr_err_delete_hdr).
      ENDTRY.

      LOOP AT lt_zphar_rcpt INTO DATA(ls_zphar_rcpt_del).
        GET TIME STAMP FIELD ztime.
        CLEAR ls_rcpt_log.
        MOVE-CORRESPONDING ls_zphar_rcpt_del TO ls_rcpt_log.
        ls_rcpt_log-logid              = lv_number.
        ls_rcpt_log-zchangedby         = sy-uname.
        ls_rcpt_log-zchangeat          = ztime.
        ls_rcpt_log-changing_operation = 'DELETE'.
        APPEND ls_rcpt_log TO lt_rcpt_log.
      ENDLOOP.

      IF lt_rcpt_log IS NOT INITIAL.
        INSERT zphar_rcpt_log FROM TABLE @lt_rcpt_log.
      ENDIF.

      "-------------- Delete Items Logging -----------------
      IF delete-zhims_i_zphar_rcpt_itm IS NOT INITIAL.
        lt_zphar_rcpt_itm = CORRESPONDING #( delete-zhims_i_zphar_rcpt_itm
*                                             MAPPING
**                                             client         =
*                                            BILL_NO         = BILLNO
*                                            ZPATIENT_ID     = ZPATIENTID
*                                            RCPTNO          = RCPTNO
*                                            ITEM_NO         = ITEMNO
*                                            ZPAYMNT_MODE    = ZPAYMNTMODE
*                                            ZAMT            = ZAMT
*                                            ZMERCHANT_BANK  = ZMERCHANTBANK
*                                            TRACE_NO        = TRACENO
*                                            APPRVL_CODE     = APPRVLCODE
*                                            ECS_NO          = ECSNO
*                                            CHEQUE_DD_NO    = CHEQUEDDNO
*                                            ZDOC_NO         = ZDOCNO
*                                            ZDATE           = ZDATE
*                                            ZBANK           = ZBANK
*                                            CUKY            = CUKY
**                                            rcpt_attachment =
**                                            rcpt_mtype      =
**                                            rcpt_filename   =
*                                            ZCREATEDBY      = ZCREATEDBY
*                                            ZCREATEDAT      = ZCREATEDAT
*                                            ZCHNGDBY        = ZCHNGDBY
*                                            ZLCLLASTCHANGED = ZLCLLASTCHANGED
*                                            ZLASTCHANGED    = ZLASTCHANGED
        ).
        LOOP AT lt_zphar_rcpt_itm INTO DATA(ls_rcpt_itm_del).
          GET TIME STAMP FIELD ztime.
          CLEAR ls_rcpti_log.
          MOVE-CORRESPONDING ls_rcpt_itm_del TO ls_rcpti_log.
          ls_rcpti_log-logid              = lv_number.
          ls_rcpti_log-zchangedby         = sy-uname.
          ls_rcpti_log-zchangeat          = ztime.
          ls_rcpti_log-changing_operation = 'DELETE'.
          APPEND ls_rcpti_log TO lt_rcpti_log.
        ENDLOOP.
        IF lt_rcpti_log IS NOT INITIAL.
          INSERT zphar_rcpti_log FROM TABLE @lt_rcpti_log.
        ENDIF.
      ENDIF.

    ENDIF.

  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zphar_rcpt_itm DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS sys_field FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rcpt_itm~sys_field.
    METHODS caldueamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rcpt_itm~caldueamount.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zphar_rcpt_itm RESULT result.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rcpt_itm~mandatory_field_check.
    METHODS receiptdate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rcpt_itm~receiptdate.
    METHODS paymentmode FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rcpt_itm~paymentmode.
    METHODS default_values FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rcpt_itm~default_values.


ENDCLASS.

CLASS lhc_zhims_i_zphar_rcpt_itm IMPLEMENTATION.

  METHOD sys_field.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    DATA(lv_cuky) = 'INR'.
    READ ENTITY IN LOCAL MODE
   zhims_i_zphar_rcpt_itm
   ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(items).

*  LOOP AT items into data(item).
    MODIFY ENTITY IN LOCAL MODE
        zhims_i_zphar_rcpt_itm
        UPDATE FIELDS ( zdate cuky )
        WITH VALUE #( FOR item IN items  (
                %key = item-%key
                %is_draft = item-%is_draft
                zdate = sys_date
                cuky = lv_cuky
             %control = VALUE #(
                zdate    = if_abap_behv=>mk-on
                cuky = if_abap_behv=>mk-on

               ) ) ).
  ENDMETHOD.

  METHOD caldueamount.

    MODIFY ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
     ENTITY zhims_i_zphar_rcpt
     EXECUTE recaldueamount
     FROM CORRESPONDING #( keys ).
  ENDMETHOD.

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

    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
        ENTITY zhims_i_zphar_rcpt BY \_rcpt_itm
        ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(lt_custstatus).
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
  WHERE appname = 'PHARMARECE'
  AND userid = @lv_user_bp
  INTO @DATA(ls_auth).
    LOOP AT lt_custstatus INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zphar_rcpt_itm
        WHERE bill_no = @ls_custstatus-billno
        AND zpatient_id = @ls_custstatus-zpatientid
        AND rcptno = @ls_custstatus-rcptno
        AND item_no = @ls_custstatus-itemno INTO @DATA(receipt_db).


      APPEND VALUE #(
        %tky = ls_custstatus-%tky

        %field-zpaymntmode = cond #(
                                    when ls_custstatus-zmerchantbank is not initial
                                    then if_abap_behv=>fc-f-read_only
                                    )

        %field-zmerchantbank        = COND #(

                                         WHEN ls_custstatus-zpaymntmode = lv_debit
                                              OR ls_custstatus-zpaymntmode = lv_credit
                                              THEN if_abap_behv=>fc-f-mandatory
                                              ELSE if_abap_behv=>fc-f-read_only
                                              )

        %field-traceno              = COND #( WHEN ls_custstatus-zpaymntmode = lv_debit
                                           OR ls_custstatus-zpaymntmode = lv_credit
                                           THEN if_abap_behv=>fc-f-mandatory
                                           ELSE if_abap_behv=>fc-f-read_only )

        %field-apprvlcode           = COND #( WHEN ls_custstatus-zpaymntmode = lv_debit
                                           OR ls_custstatus-zpaymntmode = lv_credit
                                           THEN if_abap_behv=>fc-f-mandatory
                                           ELSE if_abap_behv=>fc-f-read_only )

        %field-ecsno                = COND #( WHEN ls_custstatus-zpaymntmode = lv_ecs
                                           THEN if_abap_behv=>fc-f-mandatory
                                           ELSE if_abap_behv=>fc-f-read_only )

        %field-chequeddno           = COND #( WHEN ls_custstatus-zpaymntmode = lv_cheque
                                          OR ls_custstatus-zpaymntmode = lv_demand
                                          THEN if_abap_behv=>fc-f-mandatory
                                          ELSE if_abap_behv=>fc-f-read_only )

        %field-zdocno               = COND #( WHEN ls_custstatus-zpaymntmode = lv_paytm
                                          OR ls_custstatus-zpaymntmode = lv_sbi
                                          THEN if_abap_behv=>fc-f-mandatory
                                          ELSE if_abap_behv=>fc-f-read_only )

        %field-zdate                = COND #( WHEN ls_custstatus-zpaymntmode = lv_cheque
                                          OR ls_custstatus-zpaymntmode = lv_demand
                                          OR ls_custstatus-zpaymntmode = lv_ecs
                                          OR ls_custstatus-zpaymntmode = lv_paytm
                                          OR ls_custstatus-zpaymntmode = lv_sbi
                                          THEN if_abap_behv=>fc-f-mandatory
                                          ELSE if_abap_behv=>fc-f-read_only )

        %field-zbank                = COND #( WHEN ls_custstatus-zpaymntmode = lv_cheque
                                          OR ls_custstatus-zpaymntmode = lv_demand
                                          OR ls_custstatus-zpaymntmode = lv_ecs
                                          OR ls_custstatus-zpaymntmode = lv_paytm
                                          OR ls_custstatus-zpaymntmode = lv_sbi
                                          THEN if_abap_behv=>fc-f-mandatory
                                          ELSE if_abap_behv=>fc-f-read_only )
         %update = COND #( WHEN      ls_auth-updateflag = abap_true
                                        OR  receipt_db IS INITIAL

                                        THEN if_abap_behv=>fc-o-enabled
                                        ELSE if_abap_behv=>fc-o-disabled )

*       %field-zopd

                  ) TO result.
                  clear:ls_custstatus , receipt_db.

    ENDLOOP.

  ENDMETHOD.


  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_zphar_rcpt_itm.
    DATA reported_patient LIKE LINE OF reported-zhims_i_zphar_rcpt_itm.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt_itm
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_zphar_rcpt_itm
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_zphar_rcpt_itm.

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

          APPEND reported_patient  TO reported-zhims_i_zphar_rcpt_itm.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
*
  ENDMETHOD.

  METHOD receiptdate.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    DATA(lv_cuky) = 'INR'.
    READ ENTITY IN LOCAL MODE
   zhims_i_zphar_rcpt_itm
   ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(items).
    LOOP AT items ASSIGNING FIELD-SYMBOL(<ls_items>).
      IF <ls_items>-zdate IS INITIAL.
        MODIFY ENTITY IN LOCAL MODE
            zhims_i_zphar_rcpt_itm
            UPDATE FIELDS ( zdate cuky )
            WITH VALUE #(  (
                    %key = <ls_items>-%key
                    %is_draft = <ls_items>-%is_draft
                    zdate = sys_date
                 %control = VALUE #(
                    zdate    = if_abap_behv=>mk-on
                   ) ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD paymentmode.
    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY ZHIMS_I_zphar_rcpt_itm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_data).

    LOOP AT it_data ASSIGNING FIELD-SYMBOL(<wa_data>).

      IF <wa_data>-zamt IS INITIAL OR <wa_data>-cuky IS INITIAL OR <wa_data>-cuky <> 'INR'.
        APPEND VALUE #(
        %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-warning
          text = |Fill amount & unit(INR),then choose payment mode|
        )
      ) TO reported-zhims_i_zphar_rcpt_itm.

      ELSEIF <wa_data>-zpaymntmode = 'Paytm'.

        DATA: lv_status      TYPE string,
              lv_temp        TYPE string,
              lv_off         TYPE i,
              lv_msg         TYPE string,
              lv_error       TYPE string,
              lv_status_code TYPE i.

        TYPES: BEGIN OF ty_status_body,
                 authcode             TYPE string,
                 retrievalreferenceno TYPE string,
                 documentnum          TYPE string,
                 issuingbankname      TYPE string,
                 resultcodeid         TYPE string,
                 resultmsg            TYPE string,
               END OF ty_status_body.

        DATA: ls_data TYPE ty_status_body.
        DATA: go_http_client TYPE REF TO if_http_destination.
        DATA: lv_url     TYPE string.
        DATA lv_body TYPE string.
        DATA:lv_amount TYPE string.
        DATA:lv_paisa TYPE p DECIMALS 0.

        lv_paisa = <wa_data>-zamt * 100.
        lv_amount = |{ lv_paisa }|.

        lv_body =
              '{' &&
                     '"body":' &&
                        '{' &&
                            '"paytmMid":"DESUNH57181934227602",' &&
                            '"paytmTid":"70002229",' &&
                         '"transactionAmount":"' && lv_amount && '"' &&
                        '}' &&
                '}'.
        lv_url = 'https://paytm.cfapps.us10-001.hana.ondemand.com/paytmRequest'.

        TRY.
            DATA(lo_dest) = cl_http_destination_provider=>create_by_url( i_url =  lv_url ).
            DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
            DATA(lo_request) = lo_client->get_http_request( ).

            lo_request->set_header_field( i_name  = 'Content-Type'
                                          i_value = 'application/json' ).

            lo_request->set_text( lv_body ).

            DATA(lo_response) = lo_client->execute( i_method = if_web_http_client=>post ).
            DATA(lv_response) = lo_response->get_text( ).

            DATA(lo_status) = lo_response->get_status( ).
            lv_status_code = lo_status-code..



            IF lv_status_code <> 200.
              lv_error = |HTTP Error: { lv_status_code }|.
            ENDIF.

            /ui2/cl_json=>deserialize(
  EXPORTING json = lv_response
  CHANGING  data = ls_data
).

            DATA(lv_auth)  = ls_data-authcode.
            DATA(lv_retrievalreferenceno) = ls_data-retrievalreferenceno.
            DATA(lv_documnet_no) = ls_data-documentnum.
            DATA(lv_customerbank) = ls_data-issuingbankname.
            lv_msg    = ls_data-resultmsg.
            DATA(lv_code_id)   = ls_data-resultcodeid.

*    DATA(lv_esc)   = ls_data-


            MODIFY ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
            ENTITY zhims_i_zphar_rcpt_itm
            UPDATE FIELDS ( ZmerchantBank TraceNo ApprvlCode ZdocNo )
            WITH VALUE #( ( %key = <wa_data>-%key
                           %is_draft = <wa_data>-%is_draft
                           ZmerchantBank = lv_customerbank
                           TraceNo =   lv_auth
                           ApprvlCode = lv_retrievalreferenceno"lv_auth
                           ZdocNo =  lv_documnet_no

                           %control = VALUE #( ZmerchantBank = if_abap_behv=>mk-on
                                               TraceNo = if_abap_behv=>mk-on
                                               ApprvlCode   = if_abap_behv=>mk-on
                                               ZdocNo  = if_abap_behv=>mk-on

                                                          )



                                                           ) ).




          CATCH cx_root INTO DATA(lx_error).

            lv_error = lx_error->get_text( ).

        ENDTRY.

        IF lv_error IS NOT INITIAL.

          APPEND VALUE #(
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Communication Error: { lv_error }|
            )
          ) TO reported-zhims_i_zphar_rcpt_itm.

          RETURN.

        ENDIF.

    APPEND VALUE #(
  %key = <wa_data>-%key
  %is_draft = <wa_data>-%is_draft
  %msg = new_message_with_text(
    severity = COND #(
      WHEN lv_code_id = '0000' OR lv_code_id = '0009'
      THEN if_abap_behv_message=>severity-success
      ELSE if_abap_behv_message=>severity-error )
    text = lv_msg
  )
) TO reported-zhims_i_zphar_rcpt_itm.


      ENDIF.

    ENDLOOP.

  ENDMETHOD.

 METHOD default_values.

  READ ENTITIES OF zhims_i_zphar_rcpt
    IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt_itm
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_data).

  MODIFY ENTITIES OF zhims_i_zphar_rcpt
    IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt_itm
    UPDATE FIELDS ( cuky )
    WITH VALUE #(
      FOR row IN it_data
      WHERE ( cuky IS INITIAL )
      (
        %key = row-%key
        %is_draft = row-%is_draft
        cuky = 'INR'
        %control = VALUE #( cuky = if_abap_behv=>mk-on )
      )
    ).

ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_zphar_rcpt DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 50000000,
               c_max  TYPE i VALUE 59999999,
               c_code TYPE char03 VALUE 'PR'.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zphar_rcpt RESULT result.
    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_rcpt~sys_fields.
    METHODS recaldueamount FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_rcpt~recaldueamount.
    METHODS checkrcptamt FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_rcpt~checkrcptamt.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zphar_rcpt RESULT result.
    METHODS printrcpt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_rcpt~printrcpt.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zphar_rcpt RESULT result.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_rcpt.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_rcpt\_rcpt_itm.
************************FOR PRINT**********************************************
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

CLASS lhc_zhims_i_zphar_rcpt IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zphar_rcpt FIELDS MAX( rcptno ) INTO @DATA(max_ph_bill).
    SELECT SINGLE FROM zphar_rcptdt FIELDS MAX( rcptno ) INTO @DATA(max_ph_bill_dt).
    DATA(id_max) = CONV i( max_ph_bill+2(8) ).
    DATA(id_max1) = CONV i( max_ph_bill_dt+2(8) ).

    LOOP AT entities INTO DATA(entity).
      IF id_max IS INITIAL AND id_max1 IS INITIAL.
        id_max = c_min.
      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max =  id_max1 + 1.
      ELSE.
        IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
          id_max = id_max1.
          id_max += 1.
        ELSE.
          id_max += 1.
        ENDIF.
      ENDIF.

      SELECT SINGLE zpatientid  FROM zvh_phar_rcpt WHERE zpharbillno = @entity-billno INTO @DATA(bill_pat_id).
      entity-rcptno = |{ c_code }|  && |{ id_max }|.
      entity-zpatientid = bill_pat_id.

      APPEND CORRESPONDING #( entity ) TO mapped-zhims_i_zphar_rcpt.
    ENDLOOP.
  ENDMETHOD.

  METHOD earlynumbering_cba_child.

    SELECT billno AS bno, itemno AS itemno, rcptno AS rcptno , zpatientid AS patid FROM zphar_rcpt_itmdt
FOR ALL ENTRIES IN @entities
WHERE billno = @entities-billno
AND zpatientid = @entities-zpatientid
AND rcptno = @entities-rcptno
 INTO TABLE @DATA(lt_tab).

    SELECT rcptno AS rcptno FROM zhims_i_zphar_rcpt
    INTO TABLE @DATA(lv_pharno).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE bno = @ls_final_key-billno
       AND   rcptno = @ls_final_key-rcptno
       AND patid = @ls_final_key-zpatientid
       INTO @DATA(lv_slno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_slno += 1.
        ls_item-itemno = lv_slno.
        ls_item-billno = ls_final_key-billno.
        ls_item-rcptno = ls_final_key-rcptno.
        ls_item-zpatientid = ls_final_key-zpatientid.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_zphar_rcpt_itm.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.

  METHOD sys_fields.
    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zphar_rcpt,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zphar_rcpt,
          lv_cuky       TYPE zhims_i_zphar_rcpt-cuky,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zphar_rcpt.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    lv_cuky = 'INR'.

    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(phar_rcpt)
     FAILED DATA(phar_rcpt_failed).
    LOOP AT phar_rcpt INTO DATA(wa_rcpt).
      SELECT SINGLE * FROM zvh_phar_rcpt WHERE zpharbillno = @wa_rcpt-billno INTO @DATA(bill_details).
    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
   ENTITY zhims_i_zphar_rcpt

   UPDATE
   FIELDS ( zdate ztime zfname zlname zmname totaldueamt cuky ) WITH
     VALUE #( FOR rcpt IN phar_rcpt (

                   %key = rcpt-%key
                   %is_draft = rcpt-%is_draft
                   zdate  = sys_date
                   ztime       = systime_local
                   zfname      = bill_details-patfname
                   zlname      = bill_details-patlname
                   zmname      = bill_details-patmname
                   totaldueamt = bill_details-znetamt
                   cuky        = lv_cuky

                %control = VALUE #(

                   zdate         = if_abap_behv=>mk-on
                   ztime         = if_abap_behv=>mk-on
                   zfname        = if_abap_behv=>mk-on
                   zlname        = if_abap_behv=>mk-on
                   zmname        = if_abap_behv=>mk-on
                   totaldueamt   = if_abap_behv=>mk-on
                   cuky          = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.
  ENDMETHOD.

  METHOD recaldueamount.
    TYPES: BEGIN OF ty_total,
             receipt TYPE zhims_i_zphar_rcpt-recptamt,
             due     TYPE zhims_i_zphar_rcpt-totaldueamt,
             cuky    TYPE zhims_i_zphar_rcpt-cuky,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .

    DATA: lv_receipt TYPE zhims_i_zphar_rcpt-recptamt,
          lv_due     TYPE zhims_i_zphar_rcpt-totaldueamt,
          lv_cuky    TYPE zhims_i_zphar_rcpt-cuky.

*    DATA temp_keys LIKE keys.
*    IF keys[ 1 ]-payer IS INITIAL.
*      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = keys[ 1 ]-%is_draft opd_bill = keys[ 1 ]-opd_bill payer = keys[ 2 ]-payer ) ).
*    ELSE.
*      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 1 ]-payer ) ).
*    ENDIF.
*DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_rcpt).

    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt BY \_rcpt_itm
    ALL FIELDS
    WITH CORRESPONDING #( it_rcpt )
    RESULT DATA(it_item).


    CLEAR : lt_total.

    LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_rcpt>).
*
      SELECT SINGLE znetamt FROM zhims_i_phar_bill WHERE zpharbillno = @<wa_rcpt>-billno
          INTO @DATA(bill_amount).
      DATA(round_bill_amt) = round( val = bill_amount dec = 0 ).
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>)
                                 USING KEY entity
                                 WHERE billno = <wa_rcpt>-billno
                                 AND zpatientid = <wa_rcpt>-zpatientid
                                 AND rcptno = <wa_rcpt>-rcptno.


        APPEND VALUE #( receipt =  <wa_item>-zamt  )
        TO lt_total.

      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_receipt  += <ls_total>-receipt.
        .

      ENDLOOP.

      <wa_rcpt>-recptamt =  lv_receipt.
      <wa_rcpt>-totaldueamt = round_bill_amt - lv_receipt.
*      <wa_rcpt>-Zdate = sys_date.



      MODIFY ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
      ENTITY zhims_i_zphar_rcpt
      UPDATE FIELDS (  totaldueamt recptamt )
      WITH CORRESPONDING #( it_rcpt ).
      CLEAR : lv_receipt.

    ENDLOOP.
  ENDMETHOD.


  METHOD checkrcptamt.
    DATA reported_patient LIKE LINE OF reported-zhims_i_zphar_rcpt.
    DATA failed_patient LIKE LINE OF failed-zhims_i_zphar_rcpt.
    DATA lv_amount TYPE zhims_i_zphar_rcpt-totaldueamt.
    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT entities INTO DATA(entity).
      SELECT SINGLE znetamt FROM zhims_i_phar_bill WHERE zpharbillno = @entity-billno
      INTO @DATA(bill_amount).
      DATA(round_bill_amt) = round( val = bill_amount dec = 0 ).
      IF entity-recptamt GT round_bill_amt.
        lv_amount = entity-recptamt - bill_amount.
        failed_patient-%key = entity-%key.
        reported_patient-%element-recptamt = if_abap_behv=>mk-on.
        error_name =  entity-recptamt.

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |RecptAmt| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = |Receipt Amount is grater than bill amount { bill_amount }| ).
        APPEND reported_patient  TO reported-zhims_i_zphar_rcpt.
        APPEND failed_patient TO failed-zhims_i_zphar_rcpt.
        CLEAR: failed_patient.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'PHARMARECE'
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
  METHOD printrcpt.
**********************************************************************
    TYPES: BEGIN OF ty_ipd_rcpt_itm,
             rcv_frm  TYPE zpatient_name,
             amt_word TYPE c LENGTH 60,
             pay_mode TYPE zphar_rcpt_itm-zpaymnt_mode,
             amt      TYPE zphar_rcpt_itm-zamt,
             doc_no   TYPE zphar_rcpt_itm-zdoc_no,
             bank     TYPE zphar_rcpt_itm-zbank,
             date     TYPE zphar_rcpt_itm-zdate,
           END OF ty_ipd_rcpt_itm.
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
             row1           TYPE STANDARD TABLE OF ty_ipd_rcpt_itm WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_phar_rcpt.

    DATA: wa_phar_rcpt TYPE ty_phar_rcpt.
    DATA: it_phar_rcpt_item TYPE TABLE OF ty_ipd_rcpt_itm,
          wa_phar_rcpt_item TYPE ty_ipd_rcpt_itm.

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

    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_phar_pdf).


    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_rcpt BY \_rcpt_itm
    ALL FIELDS
    WITH CORRESPONDING #( it_phar_pdf )
    RESULT DATA(it_rcpt_pdf).
    IF it_rcpt_pdf IS NOT INITIAL.
      LOOP AT it_phar_pdf ASSIGNING FIELD-SYMBOL(<fs_phar_pdf>).
        SELECT SINGLE zfname, zmname, zlname FROM zpatient_reg
          WHERE customerid EQ @<fs_phar_pdf>-zpatientid INTO ( @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname)  ).

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE  customerid EQ @<fs_phar_pdf>-zpatientid INTO @DATA(lv_location).

        SELECT SINGLE znetamt FROM zhims_i_phar_bill WHERE zpharbillno = @<fs_phar_pdf>-billno
            INTO @DATA(bill_amount).
        wa_phar_rcpt-bill_no = <fs_phar_pdf>-billno.
        wa_phar_rcpt-cust_name = <fs_phar_pdf>-pat_name.
        wa_phar_rcpt-ref_no = <fs_phar_pdf>-rcptno.
        wa_phar_rcpt-pat_code = <fs_phar_pdf>-zpatientid.
        wa_phar_rcpt_item-rcv_frm = <fs_phar_pdf>-pat_name.
        wa_phar_rcpt-total_bill_amt = bill_amount.
        wa_phar_rcpt-rec_amt = <fs_phar_pdf>-recptamt.
        wa_phar_rcpt-amt_due = <fs_phar_pdf>-totaldueamt.
        wa_phar_rcpt-ref_date = <fs_phar_pdf>-zdate.
        wa_phar_rcpt-ref_time = <fs_phar_pdf>-ztime.
        wa_phar_rcpt-bill_date = <fs_phar_pdf>-zdate.
        wa_phar_rcpt_item-date = <fs_phar_pdf>-zdate.

        LOOP AT it_rcpt_pdf ASSIGNING FIELD-SYMBOL(<fs_rcpt_pdf>).
          wa_phar_rcpt_item-amt = <fs_rcpt_pdf>-zamt.
*          wa_phar_rcpt_item-date = <fs_rcpt_pdf>-zamt.
          wa_phar_rcpt_item-pay_mode = <fs_rcpt_pdf>-zpaymntmode.
          wa_phar_rcpt_item-doc_no =  <fs_rcpt_pdf>-zdocno .
          IF <fs_rcpt_pdf>-zbank IS INITIAL.
            wa_phar_rcpt_item-bank =  <fs_rcpt_pdf>-zmerchantbank.
          ELSE.
            wa_phar_rcpt_item-bank = <fs_rcpt_pdf>-zbank.
          ENDIF.

          APPEND wa_phar_rcpt_item TO it_phar_rcpt_item.

        ENDLOOP.
        CLEAR wa_phar_rcpt_item.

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
                 cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_RECEIPT' ).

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
            IF lv_location = 'KOLKATA'.
              "create http destination by url; API endpoint for API sandbox
              DATA(lo_http_destination3_rcpt) =
                   cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_RECEIPT/templates/ZPHARMACY_RECEIPT' ).
            ELSEIF lv_location = 'SILIGURI'.
              lo_http_destination3_rcpt =
                     cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_RECEIPT/templates/ZPHARMACY_RECEIPT_SILIGURI' ).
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

        MOVE-CORRESPONDING it_phar_rcpt_item TO wa_phar_rcpt-row1.
        CALL TRANSFORMATION ztrans_pharmacy_recpt SOURCE root = wa_phar_rcpt  RESULT XML lo_xml_conv2.

        DATA(ls_output2) = lo_xml_conv2->get_output(  ).

        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*                iv_pq_name      = 'PRINT_QUEUE'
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

        <fs_phar_pdf>-rcpt_attachment = lv_pdf_rcpt.
        <fs_phar_pdf>-rcpt_mtype = 'APPLICATION/PDF'.

        CONCATENATE <fs_phar_pdf>-rcptno '.PDF' INTO <fs_phar_pdf>-rcpt_filename.

        MODIFY ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
        ENTITY zhims_i_zphar_rcpt
        UPDATE FIELDS (  rcpt_attachment rcpt_mtype rcpt_filename )
        WITH CORRESPONDING #( it_phar_pdf )
        REPORTED DATA(report_pdf)
        FAILED DATA(failed_pdf).

      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_zphar_rcpt IN LOCAL MODE
        ENTITY zhims_i_zphar_rcpt
        ALL FIELDS WITH
        CORRESPONDING #( keys )
        RESULT DATA(lt_rcpt).


    LOOP AT lt_rcpt INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zpharmacy_bill
        WHERE zphar_bill_no = @ls_custstatus-billno
        AND zpatient_id = @ls_custstatus-zpatientid
       INTO @DATA(bill_db).
      APPEND VALUE #(
        %tky = ls_custstatus-%tky

         %update = COND #( WHEN      bill_db-med_mov_doc IS INITIAL AND bill_db-so IS INITIAL
                                        THEN if_abap_behv=>fc-o-disabled
                                        ELSE if_abap_behv=>fc-o-enabled )
         %action-edit = COND #( WHEN      bill_db-med_mov_doc IS INITIAL AND bill_db-so IS INITIAL
                                        THEN if_abap_behv=>fc-o-disabled
                                        ELSE if_abap_behv=>fc-o-enabled )

                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
