CLASS lhc_zhims_i_opd_rcpt DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_rcpt~calculatenetamt.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_opd_rcpt RESULT result.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_opd_rcpt~mandatory_field_check.
    METHODS opd_rcpt_print FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_rcpt~opd_rcpt_print.

    METHODS autopulate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_rcpt~autopulate.
    METHODS receiptdate FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_rcpt~receiptdate.
    METHODS check_paymentmode FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_rcpt~check_paymentmode.
*    METHODS default_values FOR DETERMINE ON MODIFY
*      IMPORTING keys FOR zhims_i_opd_rcpt~default_values.
    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response.
ENDCLASS.

CLASS lhc_zhims_i_opd_rcpt IMPLEMENTATION.
  METHOD __close_request.

  ENDMETHOD.

  METHOD __conv_path.

  ENDMETHOD.

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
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

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.


  METHOD calculatenetamt.
    DATA: report LIKE LINE OF reported-zhims_i_opd_bill.
    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    EXECUTE recaldue
    FROM CORRESPONDING #( keys )
    REPORTED DATA(lv_report).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
   ENTITY zhims_i_opd_bill
   ALL FIELDS
   WITH CORRESPONDING #(  keys )
   RESULT DATA(it_rcpt).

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

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhims_i_opd_bill BY \_rcpt
        ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_custstatus).


    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDRECEIPT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT lt_custstatus INTO DATA(ls_custstatus).
      SELECT SINGLE * FROM zopd_rcpt_bill
   WHERE opd_bill = @ls_custstatus-opd_bill
   AND payer = @ls_custstatus-payer
   AND payeruhid = @ls_custstatus-payeruhid
   AND slno = @ls_custstatus-slno
        INTO @DATA(receipt_db).
      APPEND VALUE #(
        %tky = ls_custstatus-%tky

           %field-cuky = COND #( WHEN ls_custstatus-cuky IS INITIAL
                              THEN if_abap_behv=>fc-f-read_only
                                    )
       %field-opdamount = COND #( WHEN ls_custstatus-opdamount IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only    )
          %field-paymentmode = COND #( WHEN ls_custstatus-documentsno IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only    )
        %field-marchantbank = COND #(
                                WHEN ls_custstatus-chequeno IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                    WHEN ls_custstatus-paymentmode = lv_debit
                                       OR ls_custstatus-paymentmode = lv_credit
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
        %field-traceno = COND #(
                         WHEN ls_custstatus-traceno IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                             WHEN ls_custstatus-paymentmode = lv_debit
                                  OR ls_custstatus-paymentmode = lv_credit
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-approvalcode = COND #(
                                     WHEN ls_custstatus-approvalcode IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                WHEN ls_custstatus-paymentmode = lv_debit
                                    OR ls_custstatus-paymentmode = lv_credit
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-ecsno = COND #(
                             WHEN ls_custstatus-ecsno IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                WHEN ls_custstatus-paymentmode = lv_ecs
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-chequeno = COND #(
                                   WHEN ls_custstatus-chequeno IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                   WHEN ls_custstatus-paymentmode = lv_cheque
                                   OR ls_custstatus-paymentmode = lv_demand
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )

     %field-documentsno = COND #(
                                WHEN ls_custstatus-documentsno IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                    WHEN ls_custstatus-paymentmode = lv_paytm
                                    OR ls_custstatus-paymentmode = lv_sbi
                                THEN if_abap_behv=>fc-f-mandatory
                                ELSE if_abap_behv=>fc-f-read_only )

        %field-opddate = COND #(
                                    WHEN ls_custstatus-opddate  IS NOT INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                 WHEN ls_custstatus-paymentmode = lv_cheque
                                   OR ls_custstatus-paymentmode = lv_demand
                                   OR ls_custstatus-paymentmode = lv_ecs
                                   OR ls_custstatus-paymentmode = lv_paytm
                                   OR ls_custstatus-paymentmode = lv_sbi
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )
        %field-bank = COND #(
                                 WHEN ls_custstatus-bank  IS NOT INITIAL OR ls_custstatus-bank IS INITIAL
                                  THEN if_abap_behv=>fc-f-read_only
                                WHEN ls_custstatus-paymentmode = lv_cheque
                                   OR ls_custstatus-paymentmode = lv_demand
                                   OR ls_custstatus-paymentmode = lv_ecs
                                   OR ls_custstatus-paymentmode = lv_paytm
                                   OR ls_custstatus-paymentmode = lv_sbi
                                  THEN if_abap_behv=>fc-f-mandatory
                                  ELSE if_abap_behv=>fc-f-read_only )

       %update = COND #( WHEN ls_auth-updateflag = abap_true OR receipt_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
      %delete = COND #( WHEN ls_auth-deleteflag = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.

      CLEAR : ls_custstatus,receipt_db.
    ENDLOOP.



*  MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*  ENTITY zhims_i_opd_rcpt
*  UPDATE FIELDS ( CUKY )
*  WITH CORRESPONDING #( IT_DATA ).

    CLEAR: lt_custstatus, ls_auth.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_opd_rcpt.
    DATA reported_patient LIKE LINE OF reported-zhims_i_opd_rcpt.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_opd_rcpt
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_opd_rcpt.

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
            text     = |Mandatory field { error_lable } is Empty| ).

          APPEND reported_patient  TO reported-zhims_i_opd_rcpt.

        ENDIF.
      ENDLOOP.

    ENDLOOP.

  ENDMETHOD.

  METHOD opd_rcpt_print.

  ENDMETHOD.

  METHOD autopulate.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt
    ALL FIELDS WITH CORRESPONDING #( keys )
    RESULT DATA(lt_rcpt).
    LOOP AT lt_rcpt INTO DATA(ls_rcpt).
      ls_rcpt-cuky = 'INR'.
      TRY.
          DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
      GET TIME STAMP FIELD DATA(systime1).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(sys_date).

      MODIFY ENTITY IN LOCAL MODE zhims_i_opd_rcpt
            UPDATE FIELDS ( cuky opddate )

                WITH VALUE #( ( %key = ls_rcpt-%key
                             %is_draft = ls_rcpt-%is_draft
                              cuky = ls_rcpt-cuky
                              opddate  = sys_date
                         %control = VALUE #(
                              cuky    = if_abap_behv=>mk-on
                              opddate = if_abap_behv=>mk-on
                       )  ) )
            REPORTED DATA(report_pdf)
            FAILED DATA(failed_pdf).
    ENDLOOP.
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
   zhims_i_opd_rcpt
   ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(items).
    LOOP AT items ASSIGNING FIELD-SYMBOL(<ls_items>).
      IF <ls_items>-opddate IS INITIAL.
        MODIFY ENTITY IN LOCAL MODE
            zhims_i_opd_rcpt
            UPDATE FIELDS ( opddate cuky )
            WITH VALUE #(  (
                    %key = <ls_items>-%key
                    %is_draft = <ls_items>-%is_draft
                    opddate = sys_date
                 %control = VALUE #(
                    opddate    = if_abap_behv=>mk-on
                   ) ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD check_paymentmode.
    READ ENTITIES OF zhims_i_opd_bill
    IN LOCAL MODE
    ENTITY zhims_i_opd_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_data).

    LOOP AT it_data ASSIGNING FIELD-SYMBOL(<wa_data>).
      IF <wa_data>-opdamount IS INITIAL OR <wa_data>-cuky IS INITIAL OR <wa_data>-cuky <> 'INR'.
        APPEND VALUE #(
     %msg = new_message_with_text(
       severity = if_abap_behv_message=>severity-warning
       text = |Please fill the amount,then choose payment mode|
     )
   ) TO reported-zhims_i_opd_rcpt.



        RETURN.

      ELSEIF <wa_data>-paymentmode = 'Paytm'.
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
        lv_paisa = <wa_data>-opdamount * 100.

        lv_amount = |{ lv_paisa }|.
*        lv_amount = |{ <wa_data>-opdamount DECIMALS = 0 }|.
        lv_body =
        '{' &&
               '"body":' &&
                  '{' &&
                      '"paytmMid":"DESUNH57181934227602",' &&
                      '"paytmTid":"70002229",' &&
                   '"transactionAmount":"' && lv_amount && '"' &&
                  '}' &&
          '}'.
*        LV_URL = 'https://paytm-app.cfapps.us10-001.hana.ondemand.com/paytmRequest'.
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


            MODIFY ENTITIES OF zhims_i_opd_bill
            IN LOCAL MODE
            ENTITY zhims_i_opd_rcpt
             UPDATE FIELDS ( marchantbank traceno approvalcode documentsno )
             WITH VALUE #( ( %key = <wa_data>-%key
                           %is_draft = <wa_data>-%is_draft
                           marchantbank = lv_customerbank
                           traceno =   lv_auth
                           approvalcode = lv_retrievalreferenceno"lv_auth
                           documentsno =  lv_documnet_no

                           %control = VALUE #( marchantbank = if_abap_behv=>mk-on
                                                traceno = if_abap_behv=>mk-on
                                              approvalcode   = if_abap_behv=>mk-on
                                                documentsno  = if_abap_behv=>mk-on
                                                          ) ) ).



          CATCH cx_root INTO DATA(lx_error).

            lv_error = lx_error->get_text( ).

        ENDTRY.

        IF lv_error IS NOT INITIAL.

          APPEND VALUE #(
            %msg = new_message_with_text(
              severity = if_abap_behv_message=>severity-error
              text = |Communication Error: { lv_error }|
            )
          ) TO reported-zhims_i_opd_rcpt.

          RETURN.

        ENDIF.


*        DATA(lv_final_msg) = COND string(
*  WHEN lv_status = 'SUCCESS'
*    THEN 'Payment Successful'
*  WHEN lv_status = 'ACCEPTED_SUCCESS'
*    THEN 'Payment Initiated - Complete on EDC'
*  WHEN lv_status = 'PENDING'
*    THEN 'Payment Pending - Check EDC Machine'
*  ELSE lv_msg
*).



*========================
* 🔹 Show Popup (Success + Error)
*========================
        APPEND VALUE #(
          %msg = new_message_with_text(
            severity = COND #(
                          WHEN lv_code_id = '0000' OR lv_code_id = '0009'
                          THEN if_abap_behv_message=>severity-success
                          ELSE if_abap_behv_message=>severity-error )
            text =  lv_msg
          )
        ) TO reported-zhims_i_opd_rcpt.

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

*  METHOD default_values.
*
*  read ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*  ENTITY zhims_i_opd_rcpt
*  ALL FIELDS WITH CORRESPONDING #( keys )
*  RESULT data(it_data).
*
*  loop at it_data ASSIGNING FIELD-SYMBOL(<wa_data>).
*   IF <wa_data>-cuky IS INITIAL.
*     <wa_data>-cuky = 'INR'.
*      MODIFY ENTITY IN LOCAL MODE
*            zhims_i_opd_rcpt
*            UPDATE FIELDS ( opddate cuky )
*            WITH VALUE #(  (
*                    %key = <wa_data>-%key
*                    %is_draft = <wa_data>-%is_draft
*                   ) ).
*   ENDIF.
*  ENDLOOP.

*  MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*  ENTITY zhims_i_opd_rcpt
*  UPDATE FIELDS ( CUKY )
*  WITH CORRESPONDING #( IT_DATA ).

*  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_clinicz_book DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS netamountclinic FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_clinicz_book~netamountclinic.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_clinicz_book~calculatenetamt.
    METHODS weekdayscal FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_clinicz_book~weekdayscal.
    METHODS docmatnr FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_clinicz_book~docmatnr.

    METHODS refundclinic FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_clinicz_book~refundclinic RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_clinicz_book RESULT result.
    METHODS updatectbslot FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_clinicz_book~updatectbslot.
    METHODS telebooking FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_clinicz_book~telebooking.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_clinicz_book RESULT result.
    METHODS cancelclinic FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_clinicz_book~cancelclinic RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_clinicz_book RESULT result.
    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_clinicz_book~mandatory_field_check.

ENDCLASS.

CLASS lhc_zhims_i_clinicz_book IMPLEMENTATION.

  METHOD netamountclinic.
    DATA: lt_keys TYPE TABLE FOR KEY OF zhims_i_opd_bill.
    DATA: ls_key LIKE LINE OF lt_keys.

    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2,
          lv_disc_amt  TYPE p LENGTH 10 DECIMALS 2.

    SELECT FROM zvh_clinictype FIELDS value_position, value_low  INTO TABLE @DATA(lt_clinictype).
    SORT: lt_clinictype BY value_position.
    DATA(lv_gen)  =  lt_clinictype[ 1 ]-value_low .
    DATA(lv_sund) =  lt_clinictype[ 2 ]-value_low .
    DATA(lv_spec) =  lt_clinictype[ 3 ]-value_low .
    DATA(lv_tele) =  lt_clinictype[ 4 ]-value_low .
    DATA(lv_paed) =  lt_clinictype[ 5 ]-value_low .

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY  zhims_i_clinicz_book
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).


    LOOP AT it_clinic INTO DATA(ls_item).
      SELECT SINGLE FROM zhims_i_opd_doc_sch_hd FIELDS docid WHERE docname = @ls_item-docname INTO @DATA(lv_docid).
      IF lv_docid IS NOT INITIAL.
        ls_item-doctorid = lv_docid.
      ENDIF.
      SELECT SINGLE spec FROM yvh_opd_cb_spec WHERE doctorid = @ls_item-doctorid INTO @DATA(lv_type).
      IF ls_item-book_cat = 'FREE REPORTING'.
        lv_total_amt = 0.
        CLEAR: ls_item-amount.
      ELSE.
        IF ls_item-clinic_type NE lv_tele AND ls_item-clinic_type NE lv_paed .
          DATA doc_rate TYPE zamount.
*          SELECT SINGLE  docid FROM zdoc_payer_rate
*            WHERE payer = @ls_item-payer
*            AND uhid = @ls_item-payeruhid
*            AND docid = @ls_item-doctorid
*            INTO @DATA(lv_matnr).
          SELECT SINGLE patient_id FROM zopd_bill_dt WHERE opd_bill = @ls_item-opd_id AND
          payer = @ls_item-payer AND payeruhid = @ls_item-payeruhid INTO @DATA(lv_customerid).
          SELECT SINGLE upper( zloc_detl )  FROM zpatient_reg
                    WHERE customerid = @lv_customerid
                    INTO @DATA(lv_loc).
          SELECT SINGLE uhid FROM zpayer_rate_hd
                    WHERE payer = @ls_item-payer
                    AND uhid = @ls_item-payeruhid
                    INTO @DATA(lv_uhid).


          SELECT SINGLE  outrate FROM zdoc_payer_rate
          WHERE payer = @ls_item-payer
          AND uhid = @ls_item-payeruhid
          AND docid = @lv_docid
          AND validfo LE @ls_item-book_date
          AND validto GE @ls_item-book_date
          AND location = @lv_loc
          INTO @doc_rate.

          SELECT SINGLE outdis FROM zdoc_payer_rate
          WHERE payer = @ls_item-payer
          AND uhid = @ls_item-payeruhid
          AND docid = @lv_docid
          AND validfo LE @ls_item-book_date
          AND validto GE @ls_item-book_date
          AND location = @lv_loc
          INTO @DATA(doc_dis)    .
          IF doc_rate IS INITIAL.
            SELECT SINGLE outrate FROM zdoc_payer_rate
            WHERE payer = @ls_item-payer
            AND uhid IS INITIAL
            AND docid = @lv_docid
            AND validfo LE @ls_item-book_date
            AND validto GE @ls_item-book_date
            AND location = @lv_loc
            INTO  @doc_rate.
          ENDIF.
          IF doc_dis IS INITIAL.
            SELECT SINGLE outdis FROM zdoc_payer_rate
            WHERE payer = @ls_item-payer
            AND uhid IS INITIAL
            AND docid = @lv_docid
            AND validfo LE @ls_item-book_date
            AND validto GE @ls_item-book_date
            AND location = @lv_loc
            INTO  @doc_dis.


          ENDIF.
        ELSEIF ls_item-clinic_type EQ lv_tele. "AND ls_item-payer  = 'ZIND' AND ls_item-payeruhid = 4000000001.
          doc_rate = 1000.
        ELSEIF ls_item-clinic_type EQ lv_paed AND ls_item-book_cat NE 'FOLLOW UP' AND ls_item-payer  = 'ZIND' AND ls_item-payeruhid = 4000000001 .
          doc_rate = 2500.
        ELSEIF ls_item-clinic_type EQ lv_paed AND ls_item-book_cat EQ 'FOLLOW UP' AND ls_item-payer  = 'ZIND' AND ls_item-payeruhid = 4000000001 .
          doc_rate = 1250.
        ENDIF.

        lv_total_amt = ( doc_rate * 1 ) .
        IF ls_item-disc IS NOT INITIAL.
          lv_disc_amt = ( lv_total_amt * ( ls_item-disc / 100 ) ).

        ELSE.
          lv_disc_amt = ( lv_total_amt * ( doc_dis / 100 ) ).
          ls_item-disc = doc_dis.
        ENDIF.
        ls_item-amount = lv_total_amt - lv_disc_amt.
        ls_item-cuky_field = 'INR'.

      ENDIF.

      MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
         UPDATE FIELDS ( amount doctor_pymt doctorid cuky_field disc spec )
         WITH VALUE #( ( %key = ls_item-%key
                         %is_draft = ls_item-%is_draft
                         clinic_type =  ls_item-clinic_type
                         patient_id = ls_item-patient_id
                         doctorid = ls_item-doctorid
                         spec = lv_type
                         doctor_pymt = doc_rate
                         disc = ls_item-disc
                         amount = ls_item-amount
                         cuky_field = ls_item-cuky_field
                     %control = VALUE #(
                     clinic_type = if_abap_behv=>mk-on
                    amount    = if_abap_behv=>mk-on
                    doctor_pymt = if_abap_behv=>mk-on
                    spec = if_abap_behv=>mk-on
                    doctorid = if_abap_behv=>mk-on
                    cuky_field = if_abap_behv=>mk-on
                    disc = if_abap_behv=>mk-on

                   ) ) ) .
      CLEAR: ls_item, doc_rate, doc_dis, lv_docid.
    ENDLOOP.

  ENDMETHOD.

  METHOD calculatenetamt.
    DATA : it_opdbill TYPE STANDARD TABLE OF zhims_i_opd_bill WITH UNIQUE SORTED KEY key COMPONENTS  opd_bill payer .
    it_opdbill = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING opd_bill = opd_id payer = payer ).

    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
   ENTITY zhims_i_opd_bill
   EXECUTE recalcnetamt
   FROM VALUE #( ( opd_bill = keys[ 1 ]-opd_id )  ( payer = keys[ 1 ]-payer ) ( payeruhid = keys[ 1 ]-payeruhid ) ).

  ENDMETHOD.

  METHOD weekdayscal.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY  zhims_i_clinicz_book
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY  zhims_i_opd_bill
    ALL FIELDS WITH VALUE #(
    ( opd_bill = keys[ 1 ]-opd_id payer = keys[ 1 ]-payer payeruhid = keys[ 1 ]-payeruhid %is_draft = keys[ 1 ]-%is_draft )
    ) RESULT DATA(it_opd).

    DATA(pat_id) = it_opd[ 1 ]-patient_id.

    SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @pat_id INTO @DATA(lv_location).
    LOOP AT it_clinic INTO DATA(ls_clinic).

      MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
            UPDATE FIELDS ( patient_id patlocation )
            WITH VALUE #( ( %key = ls_clinic-%key
                            %is_draft = ls_clinic-%is_draft
                             patient_id = pat_id
                             patlocation = lv_location
                            %control = VALUE #(
                             patient_id    = if_abap_behv=>mk-on
                             patlocation   = if_abap_behv=>mk-on
                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD docmatnr.


    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
   ENTITY  zhims_i_clinicz_book
   ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).


    LOOP AT it_clinic INTO DATA(ls_clinic).
      SELECT SINGLE uhid FROM zpayer_rate_hd
          WHERE payer = @ls_clinic-payer
          AND uhid = @ls_clinic-payeruhid
          INTO @DATA(lv_uhid).

      SELECT SINGLE patient_id FROM zopd_bill_dt WHERE opd_bill = @ls_clinic-opd_id AND
      payer = @ls_clinic-payer AND payeruhid = @ls_clinic-payeruhid INTO @DATA(lv_customerid).

      SELECT SINGLE upper( zloc_detl )  FROM zpatient_reg
          WHERE customerid = @lv_customerid
          INTO @DATA(lv_loc).

      IF lv_uhid IS NOT INITIAL.
        IF lv_loc = 'SILIGURI'.
          SELECT SINGLE matnr FROM zdoc_payer_rate WHERE docid = @ls_clinic-doctorid
                                               AND payer = @ls_clinic-payer
                                               AND uhid = @ls_clinic-payeruhid
                                               AND location = @lv_loc
                                               INTO @DATA(lv_matnr).
        ELSE.
          SELECT SINGLE matnr FROM zdoc_payer_rate WHERE docid = @ls_clinic-doctorid
                                                         AND payer = @ls_clinic-payer
                                                         AND uhid = @ls_clinic-payeruhid
                                                         AND ( location = @lv_loc OR location IS NULL )
                                                         INTO @lv_matnr.
        ENDIF.
      ELSE.
        IF lv_loc = 'SILIGURI'.
          SELECT SINGLE matnr FROM zdoc_payer_rate WHERE docid = @ls_clinic-doctorid
                                                         AND payer = @ls_clinic-payer
                                                         AND uhid IS INITIAL
                                                         AND location = @lv_loc
                                                         INTO @lv_matnr.
        ELSE.
          SELECT SINGLE matnr FROM zdoc_payer_rate WHERE docid = @ls_clinic-doctorid
                                                           AND payer = @ls_clinic-payer
                                                           AND uhid IS INITIAL
                                                           AND ( location = @lv_loc OR location IS NULL )
                                                           INTO @lv_matnr.
        ENDIF.
      ENDIF.

      MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
      UPDATE FIELDS ( docmatnr )
      WITH VALUE #( ( %key = ls_clinic-%key
                   %is_draft = ls_clinic-%is_draft
                    docmatnr = lv_matnr
               %control = VALUE #(
                   docmatnr    = if_abap_behv=>mk-on

             ) ) ) .
    ENDLOOP.


  ENDMETHOD.

  METHOD refundclinic.

    DATA : refund         TYPE zhims_i_clinicz_book-refundstatus,
           reported_error LIKE LINE OF reported-zhims_i_clinicz_book,
           failed_error   LIKE LINE OF failed-zhims_i_clinicz_book.

    DATA(lt_keys) = keys.
    refund = 'REFUND'.
    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).

    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY  zhims_i_clinicz_book
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).
    LOOP AT lt_keys INTO DATA(ls_keys).
      MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
     UPDATE FIELDS ( refundstatus refundedby refunddate refundtime refundmode refundrefno )
     WITH VALUE #( (   %key = ls_keys-%key
                     %is_draft = ls_keys-%is_draft
*                       patient_id = ls_item-patient_id
                     refundstatus = refund
                     refundedby   = username
                     refunddate   = valid_date
                     refundtime   = valid_time
                     refundmode   = ls_keys-%param-paymentmode
                       refundrefno  = ls_keys-%param-refno
                   %control = VALUE #(
                  refundstatus    = if_abap_behv=>mk-on
                  refundedby   = if_abap_behv=>mk-on
                  refunddate   = if_abap_behv=>mk-on
                  refundtime   = if_abap_behv=>mk-on
                  refundmode   = if_abap_behv=>mk-on
                  refundrefno  = if_abap_behv=>mk-on

               ) ) ) .
    ENDLOOP.

    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    EXECUTE refundnetamt
    FROM VALUE #( ( opd_bill = keys[ 1 ]-opd_id ) ( payer = keys[ 1 ]-payer ) ( payeruhid = keys[ 1 ]-payeruhid ) )
    RESULT DATA(result_clinic)
    FAILED DATA(failed_clinic).
    IF failed_clinic-zhims_i_opd_bill IS NOT INITIAL.
      LOOP AT it_clinic INTO DATA(wa_clinic).
        failed_error-%key = wa_clinic-%key.
        reported_error-%msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text     = |Refund is not possible. Receipt the amount first .| ).
        APPEND reported_error  TO reported-zhims_i_clinicz_book.
        CLEAR: reported_error.
        APPEND failed_error TO failed-zhims_i_clinicz_book.
        CLEAR: failed_error.
        CLEAR : refund, username, valid_date.
        MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
              UPDATE FIELDS ( refundstatus refundedby refunddate )
              WITH VALUE #( FOR ls_item IN it_clinic ( %key = ls_item-%key
                              %is_draft = ls_item-%is_draft

                              patient_id = ls_item-patient_id

                              refundstatus = refund
                              refundedby   = username
                              refunddate   = valid_date
                          %control = VALUE #(
                         refundstatus    = if_abap_behv=>mk-on
                         refundedby   = if_abap_behv=>mk-on
                         refunddate   = if_abap_behv=>mk-on

                        ) ) ) .
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_features.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY  zhims_i_clinicz_book
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDBILL_CL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).
    LOOP AT it_clinic INTO DATA(wa_clinic).
      SELECT SINGLE * FROM zclinic_book
      WHERE opd_id = @wa_clinic-opd_id
      AND payer = @wa_clinic-payer
      AND payeruhid = @wa_clinic-payeruhid
      AND slno = @wa_clinic-slno
      INTO @DATA(clinic_db).
      APPEND VALUE #(
          %tky = wa_clinic-%tky

          %action-refundclinic  = COND #( WHEN wa_clinic-refundstatus IS INITIAL
                                          AND wa_clinic-%is_draft = if_abap_behv=>mk-off
                                           AND ls_auth-readflag  = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
          %action-cancelclinic  = COND #( WHEN wa_clinic-refundstatus NE 'CANCEL'
                                          AND wa_clinic-%is_draft = if_abap_behv=>mk-off
                                          AND ls_auth-cancelflag  = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
           %update = COND #( WHEN ls_auth-updateflag = abap_true OR clinic_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
           %delete = COND #( WHEN ls_auth-deleteflag = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
            %field-clinic_type = COND #( WHEN wa_clinic-payer = 'ZIND'
                                       AND wa_clinic-payeruhid = 4000000001
                                       THEN if_abap_behv=>fc-f-mandatory
                                       ELSE if_abap_behv=>fc-f-read_only )
           %field-disc = COND #( WHEN ls_auth-discountflag = abap_true
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
           %field-spec = COND #(  WHEN wa_clinic-docname IS NOT INITIAL
                                     THEN if_abap_behv=>fc-f-read_only
                                     ELSE if_abap_behv=>fc-f-unrestricted )

          ) TO result.
      CLEAR: clinic_db, wa_clinic.
    ENDLOOP.
  ENDMETHOD.



  METHOD updatectbslot.
    DATA(obj_update) = NEW zcl_slots_api_handler(  ).
    TYPES: tt_slots TYPE STANDARD TABLE OF yctb_scom_api_v4=>tys_zhims_c_opd_ctb_slotstype.
    DATA ls_slot    TYPE LINE OF tt_slots.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_bills).

    READ ENTITY  IN LOCAL MODE
     zhims_i_clinicz_book
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_clinic).

    LOOP AT it_bills INTO DATA(wa_bills).
      LOOP AT it_clinic INTO DATA(wa_clinic).

        SELECT SINGLE * FROM zopd_ctb_slots
         WHERE slot = @wa_clinic-doctor_slot
         AND bookdate = @wa_clinic-book_date
         AND doctorid = @wa_clinic-doctorid
         INTO @DATA(ls_slots).

        ls_slot-doctorid      = ls_slots-doctorid.
        ls_slot-bookdate      = ls_slots-bookdate.
        ls_slot-slno          = ls_slots-slno.
        ls_slot-slot          = ls_slots-slot.
        ls_slot-patient       = wa_bills-pat_name.
        ls_slot-patientid     = wa_bills-patient_id.
        ls_slot-telebookingid = ls_slots-telebookingid.

        TRY.
            obj_update->doctorslotupdate( ls_slots = ls_slot ).
          CATCH cx_static_check.
            "handle exception
        ENDTRY.



      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD telebooking.
    DATA report_error LIKE LINE OF reported-zhims_i_clinicz_book.
    DATA failed_error LIKE LINE OF failed-zhims_i_clinicz_book.
    DATA lv_exqty TYPE i.
    READ ENTITY  IN LOCAL MODE
     zhims_i_clinicz_book
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_clinic).

    LOOP AT it_clinic INTO DATA(wa_clinic)  .
      IF wa_clinic-tele_book_id IS NOT INITIAL.
        DATA error_name TYPE sxco_ad_object_name.
        SELECT SINGLE tele_book_id FROM zclinic_book WHERE tele_book_id = @wa_clinic-tele_book_id
                                             INTO @DATA(lv_tele).
        IF wa_clinic-tele_book_id EQ lv_tele.

          failed_error-%key = wa_clinic-%key.
          report_error-%element-%field-tele_book_id = if_abap_behv=>mk-on.
*        report_error-%element-%state_area = 'qty_not_null'
*        report_error-%element-%assoc- = if_abap_behv=>mk-on.
          error_name =  'Telebooking ID'.
          DATA(error_label) = CONV string( '' ).
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |TELE_BOOK_ID| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
            severity = if_abap_behv_message=>severity-error
            text     = |Telebooking ID { lv_tele } already used | ).
          APPEND report_error  TO reported-zhims_i_clinicz_book.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhims_i_clinicz_book.
          CLEAR: failed_error.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD cancelclinic.

    DATA : cancel TYPE zhims_i_clinicz_book-refundstatus.
    DATA : cancel_rsn TYPE zhims_i_clinicz_book-cancel_rsn.
    DATA : remarks TYPE zhims_i_clinicz_book-remarks.
    DATA : failed_error   LIKE LINE OF failed-zhims_i_clinicz_book,
           reported_error LIKE LINE OF reported-zhims_i_clinicz_book.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY  zhims_i_clinicz_book
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_clinic).
    DATA(lt_keys) = keys.
    cancel = 'CANCEL'.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).

    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    LOOP AT lt_keys INTO DATA(wa_clinic).
      cancel_rsn = wa_clinic-%param-cancel_reson.
      remarks = wa_clinic-%param-remarks.

      MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
         UPDATE FIELDS ( refundstatus cancel_rsn remarks cancelby canceldate canceltime )
         WITH VALUE #( FOR ls_item IN it_clinic (
                         %key = wa_clinic-%key
                         %is_draft = wa_clinic-%is_draft
                         cancelby = username
                         canceldate = valid_date
                         canceltime = valid_time
                         refundstatus = cancel
                         cancel_rsn   = cancel_rsn
                         remarks   = remarks
                     %control = VALUE #(
                     cancelby = if_abap_behv=>mk-on
                     canceldate = if_abap_behv=>mk-on
                     canceltime = if_abap_behv=>mk-on
                    refundstatus    = if_abap_behv=>mk-on
                    cancel_rsn   = if_abap_behv=>mk-on
                    remarks   = if_abap_behv=>mk-on

                   ) ) ) .
    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill

    EXECUTE refcancelnetamt
    FROM VALUE #( ( opd_bill = keys[ 1 ]-opd_id ) ( payer = keys[ 1 ]-payer ) ( payeruhid = keys[ 1 ]-payeruhid ) )
    RESULT DATA(result_clinic)
    FAILED DATA(failed_clinic).
    IF failed_clinic-zhims_i_opd_bill IS NOT INITIAL.
      LOOP AT it_clinic INTO DATA(wa_clinic1).
        failed_error-%key = wa_clinic-%key.
        reported_error-%msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text     = |Cancel is not possible. Refund the amount first .| ).
        APPEND reported_error  TO reported-zhims_i_clinicz_book.
        CLEAR: reported_error.
        APPEND failed_error TO failed-zhims_i_clinicz_book.
        CLEAR: failed_error.
        CLEAR : cancel, username, valid_date.
        MODIFY ENTITY IN LOCAL MODE zhims_i_clinicz_book
              UPDATE FIELDS ( refundstatus refundedby refunddate )
              WITH VALUE #( FOR ls_item IN it_clinic ( %key = ls_item-%key
                              %is_draft = ls_item-%is_draft
                              patient_id = ls_item-patient_id
                              refundstatus = cancel
                              refundedby   = username
                              refunddate   = valid_date
                          %control = VALUE #(
                         refundstatus    = if_abap_behv=>mk-on
                         refundedby   = if_abap_behv=>mk-on
                         refunddate   = if_abap_behv=>mk-on

                        ) ) ) .
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_clinicz_book.
    DATA reported_patient LIKE LINE OF reported-zhims_i_clinicz_book.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_clinicz_book
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_clinicz_book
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_clinicz_book.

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
            text     = |Mandatory field { error_lable } is Empty| ).
          APPEND reported_patient  TO reported-zhims_i_clinicz_book.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhim_i_services DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS netamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhim_i_services~netamount.
    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhim_i_services~calculatenetamt.
    METHODS payeruhid FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhim_i_services~payeruhid.

    METHODS refundservice FOR MODIFY
      IMPORTING keys FOR ACTION zhim_i_services~refundservice RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhim_i_services RESULT result.
    METHODS chargeclassify FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhim_i_services~chargeclassify.
    METHODS bookdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhim_i_services~bookdate.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhim_i_services RESULT result.
    METHODS mandatory_fieldcheck FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhim_i_services~mandatory_fieldcheck.
    METHODS service_ratecheck FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhim_i_services~service_ratecheck.
    METHODS cancelservice FOR MODIFY
      IMPORTING keys FOR ACTION zhim_i_services~cancelservice RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhim_i_services RESULT result.
**********************************************************************
    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response.

*****************************************************************************

ENDCLASS.

CLASS lhc_zhim_i_services IMPLEMENTATION.
  METHOD __close_request.

  ENDMETHOD.

  METHOD __conv_path.

  ENDMETHOD.

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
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

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.
  METHOD netamount.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2,
          lv_disc_amt  TYPE p LENGTH 10 DECIMALS 2.


    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*    ENTITY zhims_i_opd_bill
*    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_opb_bill)
  ENTITY  zhim_i_services
  ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).


    LOOP AT it_service INTO DATA(ls_item).
      IF ls_item-quanty IS NOT INITIAL.
        lv_total_amt = ( ls_item-charge * ls_item-quanty ) .
      ELSE.
        lv_total_amt = 0.
      ENDIF.
      lv_disc_amt = ( lv_total_amt * ( ls_item-disc / 100 ) ).
      ls_item-amount = lv_total_amt - lv_disc_amt.
      MODIFY ENTITY IN LOCAL MODE zhim_i_services
         UPDATE FIELDS ( amount cuky_field )
         WITH VALUE #( ( %key = ls_item-%key
                         %is_draft = ls_item-%is_draft

                         patient_id = ls_item-patient_id
                         amount = ls_item-amount
                         cuky_field = ls_item-cuky_field
                     %control = VALUE #(
                    amount    = if_abap_behv=>mk-on

                   ) ) ) .
    ENDLOOP.
  ENDMETHOD.

  METHOD calculatenetamt.
    DATA : it_opd TYPE STANDARD TABLE OF zhims_i_opd_bill WITH UNIQUE SORTED KEY key COMPONENTS  opd_bill payer .
    it_opd = CORRESPONDING #( keys DISCARDING DUPLICATES MAPPING opd_bill = opd_id payer = payer ).

    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    EXECUTE recalcnetamt
    FROM VALUE #( ( opd_bill = keys[ 1 ]-opd_id ) ( payer = keys[ 1 ]-payer ) ( payeruhid = keys[ 1 ]-payeruhid )  )
    .
  ENDMETHOD.

  METHOD chargeclassify.
    DATA: lv_total_amt TYPE p LENGTH 10 DECIMALS 2,
          lv_disc_amt  TYPE p LENGTH 10 DECIMALS 2.
    DATA it_material TYPE zpayer_rate_itm.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
   ENTITY  zhim_i_services
   ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).

    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).
    LOOP AT it_service INTO DATA(wa_sarvice).
      IF wa_sarvice-book_dt IS INITIAL.
        wa_sarvice-book_dt = valid_date.
      ENDIF.
      SELECT SINGLE matnr FROM zpayer_rate_itm
        WHERE payer = @wa_sarvice-payer
        AND uhid = @wa_sarvice-payeruhid
        AND matnr = @wa_sarvice-sermatnr
        INTO @DATA(lv_matnr).
      SELECT SINGLE patient_id FROM zopd_bill_dt WHERE opd_bill = @wa_sarvice-opd_id AND
      payer = @wa_sarvice-payer AND payeruhid = @wa_sarvice-payeruhid INTO @DATA(lv_customerid).
      SELECT SINGLE upper( zloc_detl )  FROM zpatient_reg
                         WHERE customerid = @lv_customerid
                         INTO @DATA(lv_loc).

      SELECT SINGLE uhid FROM zpayer_rate_hd
                WHERE payer = @wa_sarvice-payer
                AND uhid = @wa_sarvice-payeruhid
                INTO @DATA(lv_uhid).

      SELECT SINGLE  * FROM zpayer_rate_itm
  WHERE payer = @wa_sarvice-payer
  AND uhid = @wa_sarvice-payeruhid
  AND matnr = @wa_sarvice-sermatnr
  AND validfo LE @wa_sarvice-book_dt
  AND validto GE @wa_sarvice-book_dt
  AND ( location = @lv_loc OR location IS NULL )
  INTO @it_material.

*      SELECT SINGLE discount FROM zbillhead_disc
*      WHERE payer = @wa_sarvice-payer
*       AND payeruhid = @wa_sarvice-payeruhid
*       AND mtart = @wa_sarvice-sermtart
*       INTO @DATA(lv_discount).
*      IF lv_discount IS INITIAL.
      DATA(lv_discount) =  it_material-outdis.
*      ENDIF.
      IF it_material IS INITIAL.
        SELECT SINGLE  * FROM zpayer_rate_itm
           WHERE payer = @wa_sarvice-payer
           AND uhid IS INITIAL
           AND matnr = @wa_sarvice-sermatnr
           AND validfo LE @wa_sarvice-book_dt
           AND validto GE @wa_sarvice-book_dt
           AND ( location = @lv_loc OR location IS NULL )
           INTO @it_material.
      ENDIF.
*      IF lv_discount IS INITIAL.
**        SELECT SINGLE discount FROM zbillhead_disc
**           WHERE payer = @wa_sarvice-payer
**           AND payeruhid IS INITIAL
**           AND mtart = @wa_sarvice-sermtart
**         AND ( validfo GE @wa_sarvice-book_date AND validto LE @wa_sarvice-book_date  )
**         AND ( location = @lv_loc OR location IS NULL )
**       INTO @lv_discount.
*      ENDIF.
      IF lv_discount IS INITIAL.
        lv_discount =  it_material-outdis.
      ENDIF.
      IF wa_sarvice-ser_pack IS NOT INITIAL.
        lv_total_amt = it_material-rate8 * 1.
        lv_disc_amt = ( lv_total_amt * ( lv_discount / 100 ) ).
        wa_sarvice-charge = it_material-rate8.
        IF  wa_sarvice-disc IS INITIAL.
          wa_sarvice-disc   = lv_discount.
        ENDIF.
        wa_sarvice-amount = lv_total_amt - lv_disc_amt.
        wa_sarvice-quanty = 1.
      ELSE.
        lv_total_amt = 0.
        lv_disc_amt = 0.
        wa_sarvice-charge = 0.
        wa_sarvice-disc   = 0.
        wa_sarvice-amount = 0.
        wa_sarvice-quanty = 0.
        CLEAR wa_sarvice-sermatnr.
      ENDIF.
      wa_sarvice-quan = 'EA'.
      wa_sarvice-cuky_field = 'INR'.

      MODIFY ENTITY IN LOCAL MODE zhim_i_services
              UPDATE FIELDS ( charge cuky_field disc quanty quan amount sermatnr )
              WITH VALUE #( ( %key = wa_sarvice-%key
                              %is_draft = wa_sarvice-%is_draft

                              patient_id = wa_sarvice-patient_id
                              disc      = wa_sarvice-disc
                              quan = wa_sarvice-quan
                              quanty = wa_sarvice-quanty
                              charge = wa_sarvice-charge
                              cuky_field = wa_sarvice-cuky_field
                              amount =   wa_sarvice-amount
                              sermatnr = wa_sarvice-sermatnr
                          %control = VALUE #(
                              disc      = if_abap_behv=>mk-on
                              charge    = if_abap_behv=>mk-on
                              cuky_field = if_abap_behv=>mk-on
                              quan    = if_abap_behv=>mk-on
                              quanty = if_abap_behv=>mk-on
                              amount = if_abap_behv=>mk-on
                              sermatnr = if_abap_behv=>mk-on

                        ) ) ) .

    ENDLOOP.
    CLEAR wa_sarvice.
  ENDMETHOD.

  METHOD payeruhid.
  ENDMETHOD.

  METHOD refundservice.
    DATA : refund         TYPE zhim_i_services-refundstatus,
           reported_error LIKE LINE OF reported-zhim_i_services,
           failed_error   LIKE LINE OF failed-zhim_i_services.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
  ENTITY zhims_i_opd_bill ALL FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_final_lab).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY  zhim_i_services
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).
    DATA(lt_keys) = keys.
    refund = 'REFUND'.
*    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime1).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).


    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    LOOP AT lt_keys INTO DATA(ls_keys).
      MODIFY ENTITY IN LOCAL MODE zhim_i_services
        UPDATE FIELDS ( refundstatus refunddate refundedby refundmode refundrefno refundtime )
        WITH VALUE #( ( %key = ls_keys-%key
                        %is_draft = ls_keys-%is_draft

*                      patient_id = ls_item-patient_id

                        refundstatus = refund
                        refundedby   = username
                        refunddate   = valid_date
                        refundtime   = valid_time
                        refundmode   = ls_keys-%param-paymentmode
                        refundrefno  = ls_keys-%param-refno
                    %control = VALUE #(
                   refundstatus = if_abap_behv=>mk-on
                   refundedby   = if_abap_behv=>mk-on
                   refunddate   = if_abap_behv=>mk-on
                   refundtime   = if_abap_behv=>mk-on
                   refundrefno  = if_abap_behv=>mk-on
                   refundmode   = if_abap_behv=>mk-on

                  ) ) ) .
    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    EXECUTE refundnetamt
    FROM VALUE #( ( opd_bill = keys[ 1 ]-opd_id ) ( payer = keys[ 1 ]-payer ) ( payeruhid = keys[ 1 ]-payeruhid ) )
    RESULT DATA(result_ser)
    FAILED DATA(failed_ser).
    IF failed_ser-zhims_i_opd_bill IS NOT INITIAL.
      LOOP AT it_service INTO DATA(wa_service).
        failed_error-%key = wa_service-%key.
*        report_error_ser-%element- = if_abap_behv=>mk-on.
*        error_name =  entity-rcpt_amount.
        reported_error-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Refund is not possible. Receipt the amount first. | ).
        APPEND reported_error  TO reported-zhim_i_services.
        CLEAR: reported_error.
        APPEND failed_error TO failed-zhim_i_services.
        CLEAR: failed_error.
        CLEAR : refund, username, valid_date.
        MODIFY ENTITY IN LOCAL MODE zhim_i_services
     UPDATE FIELDS ( refundstatus refunddate refundedby )
     WITH VALUE #( FOR ls_item IN it_service ( %key = ls_item-%key
                     %is_draft = ls_item-%is_draft

                     patient_id = ls_item-patient_id

                     refundstatus = refund
                     refundedby   = username
                     refunddate   = valid_date
                 %control = VALUE #(
                refundstatus    = if_abap_behv=>mk-on
                refundedby   = if_abap_behv=>mk-on
                refunddate   = if_abap_behv=>mk-on

               ) ) ) .
      ENDLOOP.

    ELSE.

***************************Service*******************************************
*    ***********************************************************
      DATA: ls_api_log TYPE zspr_can_api_log. "API Log Table update  28.01.2026

*    ***********************************************************
      TYPES: BEGIN OF ty_billdata,
               pcode           TYPE c LENGTH 10,
               ipdopdno        TYPE zadm_id,
               requisitionno   TYPE c LENGTH 10,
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


      LOOP AT it_service ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE ser_pack IS NOT INITIAL.
        SELECT SINGLE * FROM zopd_bill WHERE opd_bill = @<fs_item>-opd_id INTO @DATA(wa_service_rend).
        wa_billdata-pcode = wa_service_rend-patient_id.
        wa_billdata-ipdopdno = <fs_item>-opd_id.
        wa_billdata-requisitionno = <fs_item>-opd_id.
        wa_billdata-requisitiondate = <fs_item>-book_dt.
        wa_billdata-servicecode = <fs_item>-sermatnr.
        wa_billdata-servicename = <fs_item>-ser_pack.
        wa_billdata-servicecharge = <fs_item>-amount.
        wa_billdata-remarks = <fs_item>-refundstatus.
        IF wa_service_rend-int_doctor IS NOT INITIAL.
          wa_billdata-doctorname = wa_service_rend-int_doctor.
        ELSEIF wa_service_rend-ext_doctor IS NOT INITIAL.
          wa_billdata-doctorname = wa_service_rend-ext_doctor.
        ENDIF.
        wa_billdata-plant = 'KL01'.

        APPEND wa_billdata TO it_billdata.
        CLEAR: wa_billdata.


*        ****************************************************************
        " --- 1. NEW: Fetch User Info ---
        DATA(lv_userid)   = cl_abap_context_info=>get_user_technical_name( ).
        TRY.
            DATA(lv_username) = cl_abap_context_info=>get_user_formatted_name( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.

        SELECT MAX( logid )
          FROM zspr_can_api_log
          WHERE
*          adm_id    = @<fs_item>-opd_id
*            AND patientid = @<fs_item>-patient_id
          sprno     = @<fs_item>-opd_id
          INTO @DATA(lv_max_logid).

        ls_api_log-client         = '100'.
        ls_api_log-logid          = lv_max_logid + 1.
        ls_api_log-adm_id         = <fs_item>-payer.
        ls_api_log-patientid      = <fs_item>-payeruhid.
        ls_api_log-sprno          = <fs_item>-opd_id.
        ls_api_log-zdate          = <fs_item>-book_dt.
        ls_api_log-ztime          = valid_time.
        ls_api_log-system_date    = valid_date.
        ls_api_log-system_time    = valid_time.
        ls_api_log-status         = 'REFUND'.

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
            cl_http_destination_provider=>create_by_url( lv_url ).
*            cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/BillData ' ).

          "create HTTP client by destination
          DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .


          lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).
          lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).

          DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
          DATA(response_api)  =  lo_web_http_client_api->get_http_request( )->get_text( ).

**********************************************************************
          DATA(lv_status) = http_response_api->get_status( ).
          " --- NEW: Capture Status and Response Text ---
          ls_api_log-statuscode   = lv_status-code.
          ls_api_log-responsetext = response_api.
          IF response_api IS NOT INITIAL AND lv_status-code = '200'.
            ls_api_log-flag = 'X'.
            " --- UPDATED: Save API Log with New Fields ---
            IF ls_api_log IS NOT INITIAL.
              LOOP AT it_service ASSIGNING FIELD-SYMBOL(<fs_lab>).
                MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
                 ENTITY zhims_i_opd_bill
                   CREATE BY \_refund_log
                     AUTO FILL CID
                     " Added fields: StatusCode, ResponseText
                     FIELDS ( logid patientid admid sprno zdate ztime url json
                     flag systemdate systemtime  statuscode responsetext status )
                     WITH VALUE #(
                      FOR ls_c IN it_service
                         ( %is_draft = ls_c-%is_draft
                           %key-opd_bill      = ls_c-%key-opd_id
                           %key-payer         = ls_c-%key-payer
                           %key-payeruhid     = ls_c-%key-payeruhid
                           %target   = VALUE #(
                             ( %is_draft       = ls_c-%is_draft
                             %key-admid        = ls_c-%key-payer
                             %key-logid        = ls_api_log-logid
                             %key-sprno        = ls_c-%key-opd_id
                             %key-status       = ls_api_log-status
                             %key-patientid    = ls_api_log-patientid
                             %key-zdate        = valid_date
                                  ztime        = ls_api_log-ztime
                                  url          = ls_api_log-url
                                  json         = ls_api_log-json
                                  flag         = ls_api_log-flag
                                  systemdate   = ls_api_log-system_date
                                  systemtime   = ls_api_log-system_time

                               " New Assignments
                                 statuscode    = ls_api_log-statuscode
                                 responsetext  = ls_api_log-responsetext
*                                 zcreatedby  = ls_api_log-zcreatedby
*                                 zcreatedat  = ls_api_log-zcreatedat

                               %control = VALUE #(
                                admid          = if_abap_behv=>mk-on
                                logid          = if_abap_behv=>mk-on
                                sprno          = if_abap_behv=>mk-on
                                status         = if_abap_behv=>mk-on
                                patientid      = if_abap_behv=>mk-on
                                zdate          = if_abap_behv=>mk-on
                                ztime          = if_abap_behv=>mk-on
                                url            = if_abap_behv=>mk-on
                                json           = if_abap_behv=>mk-on
                                flag           = if_abap_behv=>mk-on
                                systemdate     = if_abap_behv=>mk-on
                                systemtime     = if_abap_behv=>mk-on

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

            LOOP AT it_service ASSIGNING FIELD-SYMBOL(<fs_err_item>).
              APPEND VALUE #( %tky = <fs_err_item>-%tky ) TO failed-zhim_i_services.
              APPEND VALUE #(
                %tky = <fs_err_item>-%tky
                %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text     =  |API Error ({ lv_status-code })|
                       )
              ) TO reported-zhim_i_services.
            ENDLOOP.

          ENDIF.

**********************************************************************

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).

      ENDTRY.

**********************************************************************


    ENDIF.

  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY  zhim_i_services
      ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDBILL_SE'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    LOOP AT it_service INTO DATA(wa_ser).
      SELECT SINGLE * FROM zservices
      WHERE opd_id = @wa_ser-opd_id
      AND payer = @wa_ser-payer
      AND payeruhid = @wa_ser-payeruhid
      AND slno = @wa_ser-slno
        INTO @DATA(service_db).
      APPEND VALUE #(
          %tky = wa_ser-%tky

          %action-refundservice  = COND #( WHEN wa_ser-refundstatus IS INITIAL
                                          AND wa_ser-%is_draft = if_abap_behv=>mk-off
                                          AND ls_auth-readflag  = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
          %action-cancelservice  = COND #( WHEN wa_ser-refundstatus NE 'CANCEL'
                                          AND wa_ser-%is_draft = if_abap_behv=>mk-off
                                          AND ls_auth-cancelflag  = abap_true

                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
            %update = COND #( WHEN ls_auth-updateflag = abap_true OR service_db IS INITIAL
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
            %delete = COND #( WHEN ls_auth-deleteflag = abap_true
                                       THEN if_abap_behv=>fc-o-enabled
                                       ELSE if_abap_behv=>fc-o-disabled )
            %field-disc = COND #( WHEN ls_auth-discountflag = abap_true
                                       THEN if_abap_behv=>fc-f-unrestricted
                                       ELSE if_abap_behv=>fc-f-read_only )
          ) TO result.
      CLEAR: service_db, wa_ser.
    ENDLOOP.
  ENDMETHOD.

  METHOD bookdate.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
     ENTITY  zhim_i_services
     ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
   ENTITY  zhims_i_opd_bill
   ALL FIELDS WITH VALUE #(
   ( opd_bill = keys[ 1 ]-opd_id payer = keys[ 1 ]-payer payeruhid = keys[ 1 ]-payeruhid %is_draft = keys[ 1 ]-%is_draft )
   ) RESULT DATA(it_opd).

    DATA(pat_id) = it_opd[ 1 ]-patient_id.

    SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid = @pat_id INTO @DATA(lv_location).
    LOOP AT it_service INTO DATA(wa_service).
      IF wa_service-book_dt IS INITIAL.
        TRY.
            DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime1).
        CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
        CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(valid_date).

        MODIFY ENTITY IN LOCAL MODE zhim_i_services
           UPDATE FIELDS ( book_dt patient_id patlocation )
           WITH VALUE #( ( %key        = wa_service-%key
                           %is_draft   = wa_service-%is_draft
                           book_dt     = valid_date
                           patient_id  = pat_id
                           patlocation = lv_location
                         %control = VALUE #(
                          book_dt     = if_abap_behv=>mk-on
                          patient_id  = if_abap_behv=>mk-on
                          patlocation = if_abap_behv=>mk-on

                     ) ) ) .
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD mandatory_fieldcheck.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhim_i_services.
    DATA reported_patient LIKE LINE OF reported-zhim_i_services.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhim_i_services
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhim_i_services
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhim_i_services.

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
            text     = |Mandatory field { error_lable } is Empty| ).
*        REPORTED_PHAR_BILL_LI-%MSG = conv c( 'test |{ component_permission_request-name }|').

          APPEND reported_patient  TO reported-zhim_i_services.

        ENDIF.
      ENDLOOP.

    ENDLOOP.
  ENDMETHOD.

  METHOD service_ratecheck.
    DATA report_error LIKE LINE OF reported-zhim_i_services.
    DATA failed_error LIKE LINE OF failed-zhim_i_services.
    DATA lv_exqty TYPE i.
    DATA it_service TYPE STANDARD TABLE OF zservices .
    DATA error_name TYPE sxco_ad_object_name.
    READ ENTITY IN LOCAL MODE
       zhim_i_services ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(lt_service).
    MOVE-CORRESPONDING lt_service TO it_service.
    SORT it_service BY sermatnr.
    DATA(total_row)  = lines( it_service ).

    LOOP AT lt_service INTO DATA(ls_item)  .
      IF ls_item-amount LE 0 AND ls_item-disc LT 100 AND ls_item-ser_pack IS NOT INITIAL.
        error_name =  'Amount'.
        DATA(error_label) = CONV string( '' ).
        failed_error-%key = ls_item-%key.
        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        report_error-%msg = new_message_with_text(
                                                     severity = if_abap_behv_message=>severity-error
                                                     text       = | Maintain the { ls_item-ser_pack } price | ).

        APPEND report_error  TO reported-zhim_i_services.
        CLEAR: report_error.
        APPEND failed_error TO failed-zhim_i_services.
        CLEAR: failed_error.

      ENDIF.
      LOOP AT it_service INTO DATA(wa_ser) WHERE sermatnr = ls_item-sermatnr.
        DATA lv_count TYPE i.
        lv_count += 1.
        IF lv_count = 2.
          error_label = CONV string( '' ).
          failed_error-%key = ls_item-%key.
          TRY.
              error_label = xco_cp_abap_repository=>object->dtel->for( |AMOUNT| )->content( )->get_heading_field_label(  )-text.
            CATCH cx_root.
              error_label = error_name.
          ENDTRY.
          report_error-%msg = new_message_with_text(
                                                       severity = if_abap_behv_message=>severity-error
                                                       text       = | Duplicate { wa_ser-ser_pack } Entry | ).

          APPEND report_error  TO reported-zhim_i_services.
          CLEAR: report_error.
          APPEND failed_error TO failed-zhim_i_services.
          CLEAR: failed_error.
        ENDIF.
      ENDLOOP.
      CLEAR : lv_count.

    ENDLOOP.
  ENDMETHOD.

  METHOD cancelservice.
    DATA : cancel TYPE zhim_i_services-refundstatus.

    DATA : cancel_rsn TYPE zhim_i_services-cancel_rsn.
    DATA : remarks TYPE zhim_i_services-remarks.
    DATA : failed_error   LIKE LINE OF failed-zhim_i_services,
           reported_error LIKE LINE OF reported-zhim_i_services.


    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY  zhim_i_services
        ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).
    DATA(lt_keys) = keys.
    cancel = 'CANCEL'.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(valid_date).
    TRY.
        DATA(username)   = cl_abap_context_info=>get_user_description( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.


    LOOP AT lt_keys INTO DATA(wa_keys).
      cancel_rsn = wa_keys-%param-cancel_reson.
      remarks = wa_keys-%param-remarks.
      LOOP AT it_service INTO DATA(wa_service) WHERE %tky = wa_keys-%tky.
        MODIFY ENTITY IN LOCAL MODE zhim_i_services
           UPDATE FIELDS ( refundstatus cancel_rsn remarks canceldate cancelby canceltime )
           WITH VALUE #( FOR ls_item IN it_service (
                           %key = wa_service-%key
                           %is_draft = wa_service-%is_draft
                           canceldate = valid_date
                           canceltime = valid_time
                           refundstatus = cancel
                           cancel_rsn   = cancel_rsn
                           cancelby = username
                           remarks   = remarks
                       %control = VALUE #(
                       cancelby = if_abap_behv=>mk-on
                       canceldate = if_abap_behv=>mk-on
                       canceltime = if_abap_behv=>mk-on
                      refundstatus    = if_abap_behv=>mk-on
                      cancel_rsn   = if_abap_behv=>mk-on
                      remarks   = if_abap_behv=>mk-on

                     ) ) ) .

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

        wa_billdata-ipdopdno = wa_service-opd_id.
        wa_billdata-requisitionno = wa_service-opd_id.
        wa_billdata-requisitiondate = wa_service-book_dt.
        wa_billdata-servicecode = wa_service-sermatnr.
        wa_billdata-servicename = wa_service-ser_pack.
        wa_billdata-servicecharge = wa_service-amount.
        wa_billdata-remarks = cancel_rsn.

        wa_billdata-plant = 'KL01'.

        APPEND wa_billdata TO it_billdata.
        CLEAR: wa_billdata.

        wa_finaldata-limsauthkey = 'HMSAh!Q1s74e'.
        MOVE-CORRESPONDING it_billdata TO wa_finaldata-data.

        DATA(ld_billdata) = /ui2/cl_json=>serialize( data = wa_finaldata ).
        ld_billdata = /ui2/cl_json=>serialize( data          = wa_finaldata
*                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                       format_output = abap_true ).

        DATA http_header_fields2  TYPE if_web_http_request=>name_value_pairs  .
        http_header_fields2 = VALUE #(
                                      ( name = if_web_http_header=>content_type value =  |application/json|  ) ).

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination_api) =
              cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/CancelBillData ' ).

            "create HTTP client by destination
            DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .


            lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).

            lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).

            DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
            DATA(response_api)  =  lo_web_http_client_api->get_http_request( )->get_text( ).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).
        ENDTRY.

        """"""""""""""""""""""""""""""""""""""""""""""""""
      ENDLOOP.

    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    EXECUTE refcancelnetamt
    FROM VALUE #( ( opd_bill = keys[ 1 ]-opd_id ) ( payer = keys[ 1 ]-payer ) ( payeruhid = keys[ 1 ]-payeruhid ) )
    RESULT DATA(result_service)
    FAILED DATA(failed_clinic).
    IF failed_clinic-zhims_i_opd_bill IS NOT INITIAL.
      LOOP AT it_service INTO DATA(wa_clinic).
        failed_error-%key = wa_clinic-%key.
*        report_error_ser-%element- = if_abap_behv=>mk-on.
*        error_name =  entity-rcpt_amount.
        reported_error-%msg = new_message_with_text(
        severity = if_abap_behv_message=>severity-error
        text     = |Cancel is not possible. Refund the amount first .| ).
        APPEND reported_error  TO reported-zhim_i_services.
        CLEAR: reported_error.
        APPEND failed_error TO failed-zhim_i_services.
        CLEAR: failed_error.
        CLEAR : cancel, username, valid_date.
        MODIFY ENTITY IN LOCAL MODE zhim_i_services
              UPDATE FIELDS ( refundstatus refundedby refunddate )
              WITH VALUE #( FOR ls_item IN it_service ( %key = ls_item-%key
                              %is_draft = ls_item-%is_draft
                              patient_id = ls_item-patient_id
                              refundstatus = cancel
                              refundedby   = username
                              refunddate   = valid_date
                          %control = VALUE #(
                         refundstatus    = if_abap_behv=>mk-on
                         refundedby   = if_abap_behv=>mk-on
                         refunddate   = if_abap_behv=>mk-on

                        ) ) ) .
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_opd_bill DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PUBLIC SECTION.



    TYPES: BEGIN OF ty_hdr,
             business_partner_category TYPE c LENGTH 1,
             business_partner_grouping TYPE c LENGTH 4,
             correspondence_language   TYPE c LENGTH 2,
             last_name                 TYPE c LENGTH 40,
           END OF ty_hdr.

    TYPES: BEGIN OF ty_address,
             country     TYPE c LENGTH 3,
             city_name   TYPE c LENGTH 40,
             pobox       TYPE c LENGTH 10,
             postal_code TYPE c LENGTH 10,
           END OF ty_address.

    TYPES: BEGIN OF ty_role,
             businesspartnerrole TYPE c LENGTH 6,
           END OF ty_role.
    DATA: ls_bp   TYPE ty_hdr,
          ls_add  TYPE ty_address,
          ls_role TYPE ty_role.

    TYPES: tt_item_create TYPE STANDARD TABLE OF zopd_bill_scom=>tys_a_sales_order_item_partn_3 WITH NON-UNIQUE DEFAULT KEY.


    TYPES: BEGIN OF ty_s_deep_create.
             INCLUDE TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3.
    TYPES: END OF ty_s_deep_create.

    DATA: lt_key_pt  TYPE tt_item_create,
          lt_item_pt TYPE tt_item_create,
          ls_key_pt  TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3,
          ls_item_pt TYPE zopd_bill_scom=>tys_a_sales_order_item_partn_3.

**********************************************************************
    DATA:
      mo_http_destination TYPE REF TO if_http_destination,
      mv_client           TYPE REF TO if_web_http_client.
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
    DATA: rs_template TYPE ty_template_body.


    TYPES: BEGIN OF ty_xml,

             billno     TYPE zadm_id,
             pat_name   TYPE zpatient_name,
             pat_add    TYPE  c LENGTH 80,
             ref_no     TYPE zref_no,
             bill_date  TYPE zvdate,
             sex        TYPE zgender,
             age        TYPE zage,
             pat_code   TYPE zpatient_id,
             val_date   TYPE zvdate,
             payer      TYPE zpayer,
             doctor     TYPE zext_doctor,
             pre_by     TYPE c LENGTH 80,
             time       TYPE ztime,
             scheme     TYPE zscheme,
             hb         TYPE c LENGTH 40,
             glcuose    TYPE c LENGTH 40,
             serlogoy   TYPE c LENGTH 40,
             creat      TYPE c LENGTH 40,
             ecg        TYPE c LENGTH 40,
             eco_screen TYPE c LENGTH 40,
             doctor_con TYPE c LENGTH 40,
             total_rs   TYPE zamount,
             pay        TYPE zamount,
             save_rs    TYPE zamount,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.
    METHODS:   reder_pdf
      IMPORTING
                iv_xml             TYPE string
      RETURNING VALUE(rv_response) TYPE string.
**********************************************************************

  PRIVATE SECTION.
    CONSTANTS: c_min         TYPE i VALUE 40000000,
               c_max         TYPE i VALUE 49999999,
               c_code        TYPE char03 VALUE 'OP',
               comm_scenario TYPE if_com_management=>ty_cscn_id  VALUE 'ZCSCEN_API_HANDLE',
               service_id    TYPE if_com_management=>ty_cscn_outb_srv_id  VALUE 'ZOB_SALESORDER_REST'.
    CONSTANTS: c_min_rcpt  TYPE i VALUE 700000000,
               c_max_rcpt  TYPE i VALUE 799999999,
               c_code_rcpt TYPE char03 VALUE 'OPR'.
    TYPES: tt_chartab TYPE TABLE OF zfname.


    METHODS submitinvoice FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~submitinvoice.
    METHODS str_to_chartab IMPORTING
                                     im_string  TYPE string
                           EXPORTING et_chartab TYPE tt_chartab.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_opd_bill RESULT result.

    METHODS generateinvoice FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_bill~generateinvoice.
    METHODS recalcnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~recalcnetamt.

    METHODS calculatenetamt FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_bill~calculatenetamt.
    METHODS refundnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~refundnetamt RESULT result.
    METHODS receipt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~receipt.
    METHODS recaldue FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~recaldue.
    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~print RESULT result.

    METHODS updatectb FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~updatectb.
    METHODS sysdate FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_bill~sysdate.
    METHODS checkrcptamount FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_bill~checkrcptamount.
    METHODS checkrcptamt FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_opd_bill~checkrcptamt.

    METHODS prescription FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~prescription.
    METHODS path_lab_api FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_bill~path_lab_api.
    METHODS refcancelnetamt FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~refcancelnetamt RESULT result.
    METHODS precheck_cba_child1 FOR PRECHECK
      IMPORTING entities FOR CREATE zhims_i_opd_bill\_child1.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_opd_bill RESULT result.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_opd_bill RESULT result.
    METHODS opd_bill_id FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_opd_bill~opd_bill_id.
    METHODS generate_opdbillno FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_bill~generate_opdbillno.
    METHODS refundmode FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~refundmode.
    METHODS pathlabapi FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_opd_bill~pathlabapi.
    METHODS postsavemessage FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_opd_bill~postsavemessage.
    METHODS precheck_create FOR PRECHECK
      IMPORTING entities FOR CREATE zhims_i_opd_bill.
    METHODS default_values FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_opd_bill~default_values.
*    METHODS lock FOR LOCK
*      IMPORTING keys FOR LOCK zhims_i_opd_bill.
    METHODS earlynumbering_cba_rcpt FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_bill\_rcpt.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_bill.

    METHODS earlynumbering_create_item1 FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_bill\_child.

    METHODS earlynumbering_create_item2 FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_opd_bill\_child1.

**********************************************************************
    DATA:
    mv_use_dest_srv TYPE abap_boolean.
    METHODS:
      __close_request,
      __conv_path
        IMPORTING
                  iv_path        TYPE string
        RETURNING VALUE(rv_path) TYPE string,
      __get_request
        RETURNING VALUE(ro_request) TYPE REF TO if_web_http_request,
      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data,
      __execute
        IMPORTING
                  i_method           TYPE if_web_http_client=>method
        RETURNING VALUE(ro_response) TYPE REF TO if_web_http_response,
      map_messages
        IMPORTING
          opd_bill TYPE zadm_id
          messages TYPE any
        CHANGING
          failed   TYPE any
          reported TYPE any.

**********************************************************************

ENDCLASS.

CLASS lhc_zhims_i_opd_bill IMPLEMENTATION.



  METHOD earlynumbering_create.
*DATA(OBJ) = zcl_custombadi.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    SELECT SINGLE MAX( opd_bill ) FROM zopd_bill  INTO @DATA(max_opd_bill).
    SELECT SINGLE MAX( opd_bill ) FROM zopd_bill_dt INTO @DATA(max_opd_bill_dt).
    DATA(id_max) = CONV i( max_opd_bill+2(8) ).
    DATA(id_max1) = CONV i( max_opd_bill_dt+2(8) ).

    DATA it_opdbill TYPE STANDARD TABLE OF zopd_bill.
    LOOP AT entities INTO DATA(entity).
      IF entity-payer IS INITIAL.
        entity-payer = 'ZIND'.
      ENDIF.
      IF entity-payeruhid IS INITIAL.

      ENDIF.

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
          entity-opd_bill = |{ c_code }|  && |{ id_max }| .
          APPEND VALUE #( %cid = entity-%cid  %is_draft = entity-%is_draft %key = entity-%key )
          TO mapped-zhims_i_opd_bill.

        ELSE.
*
          DATA: lv_object TYPE c LENGTH 10  VALUE  'ZOPD_BILL'.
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
              entity-opd_bill = |{ c_code }|  && |{ lv_number }| .
              APPEND VALUE #( %cid = entity-%cid  %is_draft = entity-%is_draft %key = entity-%key )
              TO mapped-zhims_i_opd_bill.

            CATCH cx_number_ranges INTO DATA(lr_error).

          ENDTRY.

        ENDIF.
      ENDIF.

    ENDLOOP.



  ENDMETHOD.

  METHOD earlynumbering_create_item1.

    SELECT opd_id, slno, payer FROM zclinic_book_dt
    FOR ALL ENTRIES IN @entities
    WHERE opd_id = @entities-opd_bill
    AND payer = @entities-payer
     INTO TABLE @DATA(lt_tab_draft).


    SELECT opd_id, slno, payer FROM zclinic_book
  FOR ALL ENTRIES IN @entities
  WHERE opd_id = @entities-opd_bill
  AND payer = @entities-payer
   INTO TABLE @DATA(lt_tab_db).


    DATA lv_itemno TYPE zclinic_book-slno.
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      IF lt_tab_db IS NOT INITIAL.
        SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
         WHERE opd_id = @ls_final_key-opd_bill
           AND payer = @ls_final_key-payer
         INTO @DATA(lv_itemno_db).
      ELSEIF lt_tab_draft IS NOT INITIAL.
        SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
           WHERE opd_id = @ls_final_key-opd_bill
             AND payer = @ls_final_key-payer
           INTO @DATA(lv_itemno_draft).
      ENDIF.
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
        ls_item-slno = lv_itemno.
*        ls_item-opd_id = ls_final_key-opd_bill.
*        ls_item-payer = ls_final_key-payer.

        DATA temp_cid TYPE string.

        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_clinicz_book.

      ENDLOOP.
********************************

    ENDLOOP.



  ENDMETHOD.

  METHOD earlynumbering_create_item2.

    SELECT opd_id, slno, payer FROM zservices_dt
    FOR ALL ENTRIES IN @entities
    WHERE opd_id = @entities-opd_bill
    AND payer = @entities-payer
     INTO TABLE @DATA(lt_tab_draft).

    SELECT opd_id, slno, payer FROM zservices
    FOR ALL ENTRIES IN @entities
    WHERE opd_id = @entities-opd_bill
    AND payer = @entities-payer
     INTO TABLE @DATA(lt_tab_db).
    DATA lv_itemno TYPE zservices-slno.
    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

*    Code refered from OPD CS *
      SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
       WHERE opd_id = @ls_final_key-opd_bill
        AND payer = @ls_final_key-payer
       INTO @DATA(lv_itemno_draft).

      SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
    WHERE opd_id = @ls_final_key-opd_bill
     AND payer = @ls_final_key-payer
    INTO @DATA(lv_itemno_db).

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
        ls_item-slno = lv_itemno.
*        ls_item-opd_id = ls_final_key-opd_bill.
*        ls_item-payer = ls_final_key-payer.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhim_i_services.
      ENDLOOP.
********************************

    ENDLOOP.

  ENDMETHOD.


  METHOD submitinvoice.

    DATA(obj_so) = NEW zcl_so_api_handler(  ).
    DATA: ls_so_data TYPE zopd_bill_scom=>tys_a_sales_order_type.
    DATA: ls_item_data TYPE zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA: lt_item_data TYPE TABLE OF zopd_bill_scom=>tys_a_sales_order_item_type.
    DATA: lt_partner TYPE TABLE OF zopd_bill_scom=>tys_a_sales_order_header_par_2. "16.04.2026
    DATA: ls_partner TYPE  zopd_bill_scom=>tys_a_sales_order_header_par_2. "16.04.2026
    DATA: lt_error_tab TYPE TABLE OF zfname.
    DATA: reported_so LIKE LINE OF reported-zhims_i_opd_bill.
    DATA: reported_extra LIKE LINE OF reported-zhims_i_opd_bill.

    DATA lv_so_create TYPE c LENGTH 1.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_opb_bill)
    ENTITY zhims_i_opd_bill BY \_child
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_clinic)
        ENTITY zhims_i_opd_bill BY \_child1 " Service
    ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_service).

    DATA(lv_uhid) = lt_opb_bill[ 1 ]-patient_id.
    SELECT SINGLE upper( zloc_detl )  FROM zpatient_reg WHERE customerid = @lv_uhid
    INTO @DATA(lv_location).
* *************************************************   location wise profit center

    SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'CRM000' AND distchannel = 'OP' AND division = 'SR'
    INTO @DATA(ls_bp_sales).
    SELECT SINGLE * FROM zbp_masterdata WHERE location = @lv_location AND role = 'FLCU00'
    INTO @DATA(ls_bp_company).
    LOOP AT lt_opb_bill ASSIGNING FIELD-SYMBOL(<fs_hdr>).

      ls_so_data-sales_order_type = 'OR'.
      ls_so_data-sales_organization = ls_bp_sales-salesorg.
      ls_so_data-distribution_channel = ls_bp_sales-distchannel.
      ls_so_data-organization_division = ls_bp_sales-division.
      ls_so_data-sold_to_party = <fs_hdr>-patient_id.
      ls_so_data-sales_order_date = CONV datn( sys_date ).
      ls_so_data-purchase_order_by_customer = <fs_hdr>-opd_bill.
      ls_so_data-customer_purchase_order_da = CONV datn( sys_date ).
      ls_so_data-pricing_date = CONV datn( sys_date ).
      ls_so_data-requested_delivery_date = CONV datn( sys_date ).
      ls_so_data-transaction_currency = 'INR'.
      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""16.04.2026
*    Prepare Parter Data

      " Bill To (RE)
      ls_partner-partner_function = 'RE'.
      ls_partner-customer         = <fs_hdr>-payeruhid.
      APPEND ls_partner TO lt_partner.

      CLEAR ls_partner.

      " Payer (RG)
      ls_partner-partner_function = 'RG'.
      ls_partner-customer         = <fs_hdr>-payeruhid.
      APPEND ls_partner TO lt_partner.

      """"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
    ENDLOOP.

    DATA: lv_item LIKE ls_item_data-sales_order_item.
    DATA: lv_item_int TYPE i.
    lv_item_int = 1.
    IF <fs_hdr>-either = 'CL BOOKING'.
      LOOP AT lt_clinic ASSIGNING FIELD-SYMBOL(<fs_itm>) WHERE refundstatus IS INITIAL.
        DATA(lv_book_cat) = <fs_itm>-book_cat.
        IF <fs_itm>-book_cat NE 'FREE REPORTING'.
          lv_item =  lv_item_int * 10 .
          ls_item_data-sales_order_item = lv_item .
          ls_item_data-material              = <fs_itm>-docmatnr .
          ls_item_data-pricing_date          = CONV datn( <fs_itm>-book_date ).
          ls_item_data-requested_quantity    = '1'  .
          ls_item_data-requested_quantity_unit = 'EA'  .
          ls_item_data-billing_document_date   = CONV datn( sys_date ).
          ls_item_data-production_plant          = ls_bp_sales-salesorg.
          IF lv_location = 'SILIGURI'.
            SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_itm>-docmatnr AND plant = 'SL01' INTO @DATA(ls_profit).
*            SELECT SINGLE costcenter FROM i_costcenter WHERE profitcenter = @ls_profit-profitcenter INTO @DATA(lv_cost).
            ls_item_data-profit_center           = ls_profit-profitcenter.
          ELSE.
            SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_itm>-docmatnr AND plant = 'KL01' INTO @ls_profit.
*            SELECT SINGLE costcenter FROM i_costcenter WHERE profitcenter = @ls_profit-profitcenter INTO @lv_cost.
            ls_item_data-profit_center           = ls_profit-profitcenter.
          ENDIF.



******************Sales order will be create with the below condition************
          lv_so_create = 'Y'.


          APPEND ls_item_data TO lt_item_data.
          CLEAR: ls_item_data, lv_item, ls_profit.
          lv_item_int += 1.

        ENDIF.

      ENDLOOP.

    ELSE.

      LOOP AT lt_service ASSIGNING FIELD-SYMBOL(<fs_ser>) WHERE refundstatus IS INITIAL AND ser_pack IS NOT INITIAL.
        DATA(lv_ser) = CONV i( <fs_ser>-slno ) * 10.
        DATA(lv_ser_c) = |{ lv_ser }|.
        ls_item_data-sales_order_item        = lv_ser_c.
        ls_item_data-material                = <fs_ser>-sermatnr.
        ls_item_data-pricing_date            = CONV datn( sys_date ).
        ls_item_data-requested_quantity      = <fs_ser>-quanty.
        ls_item_data-requested_quantity_unit = <fs_ser>-quan.
        ls_item_data-material_group          = <fs_ser>-sermtart.
        ls_item_data-billing_document_date   = CONV datn( sys_date ).
        ls_item_data-production_plant          = ls_bp_sales-salesorg.
        IF lv_location = 'SILIGURI'.
          SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_ser>-sermatnr AND plant = 'SL01' INTO @ls_profit.
*            SELECT SINGLE costcenter FROM i_costcenter WHERE profitcenter = @ls_profit-profitcenter INTO @DATA(lv_cost).
          ls_item_data-profit_center           = ls_profit-profitcenter.
        ELSE.
          SELECT SINGLE * FROM zextc_bommaterialvh WHERE material = @<fs_ser>-sermatnr AND plant = 'KL01' INTO @ls_profit.
*            SELECT SINGLE costcenter FROM i_costcenter WHERE profitcenter = @ls_profit-profitcenter INTO @lv_cost.
          ls_item_data-profit_center           = ls_profit-profitcenter.
        ENDIF.

******************Sales order will be create with the below condition************
        lv_so_create = 'Y'.

        APPEND ls_item_data TO lt_item_data.
        CLEAR: ls_item_data, lv_item, ls_profit.
      ENDLOOP.

    ENDIF.




    IF lv_so_create = 'Y'.

      DATA lx_error TYPE string.
      DATA(ls_response) = obj_so->socreate( EXPORTING ls_so_data   = ls_so_data
                                                      lt_item_data = lt_item_data
                                                      lt_partner   = lt_partner "16.04.2026
                                            IMPORTING lx_error     = lx_error
                                                     ).

      IF ls_response-sales_order IS NOT INITIAL.
        reported_so-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-success
          text     = |Sales order { ls_response-sales_order } has been created.| ).
        APPEND reported_so TO reported-zhims_i_opd_bill.

        CLEAR: reported_so, lv_so_create.
      ENDIF.
      IF  lx_error IS NOT INITIAL.
        CLEAR reported_extra.
*      str_to_chartab( EXPORTING im_string = lv_error_msg
*                      IMPORTING et_chartab = lt_error_tab
*
*       ).
*     LOOP AT lt_error_tab INTO DATA(ls_error_tab).

        reported_extra-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = lx_error
        ).
        APPEND reported_extra TO reported-zhims_i_opd_bill .
        CLEAR: reported_extra.
*   ENDLOOP.
        reported_extra-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = | Sales order has not created|
        ).

*      APPEND reported_so TO reported-zhims_i_opd_bill.
        APPEND reported_extra TO reported-zhims_i_opd_bill .
      ENDIF.


      "handle exception

*******************************************************************************
      MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill UPDATE FIELDS ( so )
      WITH VALUE #( FOR ls_key IN keys (
                                          %key = ls_key-%key
                                          %is_draft = ls_key-%is_draft
                                          so = ls_response-sales_order
                                          %control = VALUE #(
                                          so = if_abap_behv=>mk-on ) ) ).

**********************************************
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
                comm_scenario = comm_scenario
                service_id    = service_id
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

            IF <fs_hdr>-either = 'CL BOOKING'.
              DATA: lv_item2 LIKE ls_item_data-sales_order_item.
              DATA: lv_item_int2 TYPE i.
              lv_item_int2 = 1.
              LOOP AT lt_clinic ASSIGNING FIELD-SYMBOL(<fs_items>) WHERE book_cat NE 'FREE REPORTING' AND refundstatus IS INITIAL.
* Prepare business data
                lv_item2 =  lv_item_int2 * 10 .
                ls_price_data = VALUE #(
                          sales_order                 = ls_response-sales_order
                          sales_order_item            = lv_item2
                          pricing_procedure_step      = '10'
                          condition_type              = 'ZPR0'
                          condition_rate_value            = <fs_items>-doctor_pymt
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
                      sales_order_item            = lv_item2
                      pricing_procedure_step      = '30'
                      condition_type              = 'ZK07'
                      condition_rate_value        = <fs_items>-disc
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

                lv_item_int2 += 1.
              ENDLOOP.

            ELSE.
              LOOP AT lt_service ASSIGNING FIELD-SYMBOL(<fs_sevice>) WHERE refundstatus IS INITIAL AND ser_pack IS NOT INITIAL.
* Prepare business data
                DATA(lv_ser2) = CONV i( <fs_sevice>-slno ) * 10.
                DATA(lv_ser_c2) = |{ lv_ser2 }|.
                ls_price_data = VALUE #(
                          sales_order                 = ls_response-sales_order
                          sales_order_item            = lv_ser_c2
                          pricing_procedure_step      = '10'
                          condition_type              = 'ZPR0'
                          condition_rate_value            = <fs_sevice>-charge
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
                      condition_rate_value        = <fs_sevice>-disc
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

*********************** Partner Function change********************************
            " Partner Function is not calling from zcl_so_partner_function, discussed with Mahidur on 21-01-2025
            " If Require this portion may need to Comment Out
            ls_key_pt-sales_order = ls_response-sales_order.
            ls_item_pt-sales_order = ls_response-sales_order.

          ENDIF.
          IF lx_error IS INITIAL.
            DATA(obj_invoice) = NEW zcl_inv_api_handler(  ).
            TRY.
                DATA(lv_salesorder) = CONV vbeln( |{ ls_response-sales_order  ALPHA = IN }| ) .
                obj_invoice->createinvoice( lv_sales_order = lv_salesorder ).
                reported_so-%msg = new_message_with_text(
                  severity = if_abap_behv_message=>severity-success
                  text     = |Invoice  has been created.| ).
                APPEND reported_so TO reported-zhims_i_opd_bill.
              CATCH cx_static_check.
                "handle exception
            ENDTRY.

          ENDIF.
        CATCH /iwbep/cx_cp_remote INTO DATA(lx_remote).
          " Handle remote Exception
          " It contains details about the problems of your http(s) connection


        CATCH /iwbep/cx_gateway INTO DATA(lx_gateway).
          " Handle Exception

        CATCH cx_web_http_client_error INTO DATA(lx_web_http_client_error).
          " Handle Exception
          RAISE SHORTDUMP lx_web_http_client_error.

      ENDTRY.



    ENDIF.



  ENDMETHOD.


  METHOD get_instance_features.
    SELECT FROM zvh_either FIELDS value_position, value_low  INTO TABLE @DATA(lt_either).
    SORT: lt_either BY value_position.
    DATA(lv_clinic) = lt_either[ 2 ]-value_low.
    DATA(lv_service) = lt_either[ 1 ]-value_low.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDRECEIPT'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_rcpt).

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDBILL_CL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_clinic).

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDBILL_SE'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_service).

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'OPDBILL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_opd).


    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill  ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_bills).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_lab
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_service).

    LOOP AT it_bills INTO DATA(ls_key).
      DATA(lv_already_sent) = abap_false.
      DATA(lv_has_items)    = abap_false.
      LOOP AT it_service INTO DATA(ls_service) .

        IF ls_service-flag = 'X'.
          lv_already_sent = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      DATA(lv_state) = if_abap_behv=>fc-o-disabled.

      IF lv_already_sent = abap_false
      AND ls_key-%is_draft = if_abap_behv=>mk-off
      AND ls_key-either = 'OPD SERVIC'
      AND ls_key-zdate GT '20251230'.
        lv_state = if_abap_behv=>fc-o-enabled.
      ENDIF.

    ENDLOOP.

    LOOP AT it_bills INTO DATA(wa_bills).
      SELECT SINGLE * FROM zservices
      WHERE patient_id = @wa_bills-patient_id
      AND opd_id = @wa_bills-opd_bill
      INTO @DATA(ls_opd_service).

      SELECT SINGLE * FROM zclinic_book
      WHERE patient_id = @wa_bills-patient_id
      AND opd_id = @wa_bills-opd_bill
      INTO @DATA(ls_opd_clinic).

      APPEND VALUE #(
          %tky = wa_bills-%tky


         %assoc-_child  = COND #(        WHEN wa_bills-either = lv_clinic
                                         AND ls_auth_clinic-createflag = abap_true
                                         AND ls_opd_clinic IS INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
         %assoc-_child1 = COND #(        WHEN wa_bills-either = lv_service
                                         AND ls_auth_service-createflag = abap_true
                                         AND ls_opd_service IS INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
         %assoc-_rcpt = COND #(          WHEN wa_bills-due_amount GT 0
                                         AND ls_auth_rcpt-createflag = abap_true
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
         %field-ext_doctor = COND #( WHEN wa_bills-int_doctor IS INITIAL
                                         THEN if_abap_behv=>fc-f-unrestricted
                                         ELSE if_abap_behv=>fc-f-read_only )
         %field-int_doctor = COND #( WHEN wa_bills-ext_doctor IS INITIAL
                                         THEN if_abap_behv=>fc-f-unrestricted
                                         ELSE if_abap_behv=>fc-f-read_only )
         %field-srdiscount = COND #( WHEN wa_bills-either = lv_service
                                          AND ls_auth_opd-discountflag = abap_true
                                         THEN if_abap_behv=>fc-f-unrestricted
                                         ELSE if_abap_behv=>fc-f-read_only )
         %action-submitinvoice  = COND #( WHEN ( wa_bills-so IS INITIAL
                                          OR wa_bills-net_amount GT 0 )
                                          AND (  ls_auth_opd-readflag = abap_true )
                                          AND wa_bills-%is_draft = if_abap_behv=>mk-off
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
         %action-edit  = COND #( WHEN wa_bills-so IS INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
         %update = COND #(  WHEN wa_bills-so IS INITIAL
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
         %action-print  =    COND #( WHEN wa_bills-%is_draft = if_abap_behv=>mk-off
                                         THEN if_abap_behv=>fc-o-enabled
                                         ELSE if_abap_behv=>fc-o-disabled )
          %action-pathlabapi = lv_state
          ) TO result.
    ENDLOOP.
    CLEAR : ls_auth_clinic, ls_auth_rcpt, ls_auth_service, it_bills, wa_bills, lv_user_bp.
  ENDMETHOD.

  METHOD generateinvoice.

************************************************Edit By Anannya************************************************************


  ENDMETHOD.

  METHOD recalcnetamt.
    TYPES: BEGIN OF ty_total,
             netprice  TYPE zhims_i_opd_bill-net_amount,
             discprice TYPE zhims_i_opd_bill-discount,
             refund    TYPE zhims_i_opd_bill-refund_amount,
             cancel    TYPE zhims_i_opd_bill-cancel_amount,
             receipt   TYPE zhims_i_opd_bill-due_amount,
             cuky      TYPE zhims_i_opd_bill-cuky_field,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .

    DATA: lv_netprice       TYPE zhims_i_opd_bill-net_amount,
          lv_discprice      TYPE zhims_i_opd_bill-gross_amount,
          lv_grossprice     TYPE zhims_i_opd_bill-gross_amount,
          lv_refund         TYPE zhims_i_opd_bill-refund_amount,
          lv_cancel         TYPE zhims_i_opd_bill-cancel_amount,
          lv_cancel_hd      TYPE zhims_i_opd_bill-cancel_amount,
          lv_netprice_child TYPE zhims_i_opd_bill-net_amount,
          lv_refund_child   TYPE zhims_i_opd_bill-refund_amount,
          lv_cuky           TYPE zhims_i_opd_bill-cuky_field.

    DATA temp_keys LIKE keys.
    IF keys[ 1 ]-payer IS INITIAL AND keys[ 1 ]-payeruhid IS INITIAL.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 2 ]-payer payeruhid = keys[ 3 ]-payeruhid ) ).
    ELSE.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 1 ]-payer payeruhid = keys[ 1 ]-payeruhid ) ).
    ENDIF.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    ALL FIELDS
    WITH CORRESPONDING #(  temp_keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child1
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_service).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_clinic).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_rcpt).

    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).

*
      LOOP AT it_service ASSIGNING FIELD-SYMBOL(<wa_service>)
                                 USING KEY entity
                                 WHERE opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid

                                .
        DATA :   lv_disc_service TYPE zhims_i_opd_bill-gross_amount.
        DATA :   lv_disc_hdr TYPE zhims_i_opd_bill-gross_amount.
        "FOR Service All over bill discount


        IF <wa_service>-refundstatus = 'REFUND'.
          lv_refund_child = <wa_service>-amount.
*        ELSEIF <wa_service>-refundstatus IS INITIAL.
        ELSEIF <wa_service>-refundstatus = 'CANCEL'.
          lv_cancel = <wa_service>-amount.
        ENDIF.

        IF <wa_service>-disc IS INITIAL.
          <wa_service>-disc = <wa_bills>-srdiscount.
          lv_disc_service  =  (  <wa_service>-charge * <wa_service>-quanty  ) * ( <wa_service>-disc / 100 ) .
          <wa_service>-amount = (  <wa_service>-charge * <wa_service>-quanty  ) - lv_disc_service.
        ENDIF.
        lv_disc_service  =  (  <wa_service>-charge * <wa_service>-quanty  ) * ( <wa_service>-disc / 100 ) .
        lv_netprice_child = <wa_service>-amount.

        APPEND VALUE #(   netprice = lv_netprice_child
                          discprice = lv_disc_service
                          cuky = <wa_service>-cuky_field
                          refund = lv_refund_child
                          cancel = lv_cancel )
        TO lt_total.



        CLEAR : lv_netprice_child, lv_refund_child, lv_disc_service, lv_cancel.
      ENDLOOP.


      LOOP AT it_clinic ASSIGNING FIELD-SYMBOL(<wa_clinic>)
                                 USING KEY entity
                                 WHERE  opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid
                                 .
        DATA : lv_disc_clinic TYPE zhims_i_opd_bill-gross_amount,
               lv_rcpt        TYPE zhims_i_opd_bill-due_amount.

*        IF <wa_clinic>-refundstatus IS INITIAL.

        IF <wa_clinic>-refundstatus = 'REFUND'.
          lv_refund_child = <wa_clinic>-amount.
*        ELSEIF <wa_clinic>-refundstatus IS INITIAL.
        ELSEIF <wa_clinic>-refundstatus = 'CANCEL'.
          lv_cancel = <wa_clinic>-amount.
        ENDIF.
        lv_netprice_child = <wa_clinic>-amount.
        lv_disc_clinic  =  (  <wa_clinic>-doctor_pymt * 1  ) * ( <wa_clinic>-disc / 100 ) .
        APPEND VALUE #(   netprice = lv_netprice_child
                          discprice = lv_disc_clinic
                          cuky = <wa_clinic>-cuky_field
                          refund = lv_refund_child
                          cancel = lv_cancel )
        TO lt_total.

        CLEAR : lv_netprice_child, lv_refund_child, lv_cancel.
      ENDLOOP.

      LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_item>)
                                       USING KEY entity
                                       WHERE opd_bill = <wa_bills>-opd_bill
                                       AND payer = <wa_bills>-payer
                                       AND payeruhid = <wa_bills>-payeruhid.


        APPEND VALUE #( receipt =  <wa_item>-opdamount  )
        TO lt_total.

      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netprice  += <ls_total>-netprice.
        lv_discprice += <ls_total>-discprice.
        lv_refund    += <ls_total>-refund.
        lv_cancel_hd += <ls_total>-cancel.
        lv_rcpt      += <ls_total>-receipt.
        <wa_bills>-cuky_field = 'INR'.

      ENDLOOP.

      <wa_bills>-net_amount  = lv_netprice - lv_cancel_hd.
      <wa_bills>-refund_amount = lv_refund.
      <wa_bills>-cancel_amount = lv_cancel_hd.
*      ENDIF.
      <wa_bills>-discount = lv_discprice. "+ lv_hdr_disamt.
      <wa_bills>-gross_amount = ( lv_netprice +  <wa_bills>-discount ).
      <wa_bills>-amount = <wa_bills>-net_amount.
      <wa_bills>-due_amount = <wa_bills>-net_amount - ( lv_rcpt - lv_refund ).
      <wa_bills>-rcpt_amount = lv_rcpt.

**********************************************************************

**********************************************************************
      MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
      UPDATE FIELDS ( net_amount amount refund_amount discount gross_amount cuky_field due_amount rcpt_amount cancel_amount )
      WITH CORRESPONDING #( it_bills ).

      CLEAR : lv_netprice, lv_discprice, lv_refund.

    ENDLOOP.

  ENDMETHOD.

  METHOD calculatenetamt.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
      ALL FIELDS
      WITH CORRESPONDING #(  keys )
      RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child1
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_service).
    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).

*
      LOOP AT it_service ASSIGNING FIELD-SYMBOL(<wa_service>)
                                 USING KEY entity
                                 WHERE opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid.
        DATA :   lv_disc_service TYPE zhims_i_opd_bill-gross_amount.
        DATA :   lv_disc_hdr TYPE zhims_i_opd_bill-gross_amount.
        "FOR Service All over bill discount

        <wa_service>-disc = <wa_bills>-srdiscount.
        lv_disc_service  =  (  <wa_service>-charge * <wa_service>-quanty  ) * ( <wa_service>-disc / 100 ) .
        <wa_service>-amount = (  <wa_service>-charge * <wa_service>-quanty  ) - lv_disc_service.


      ENDLOOP.
    ENDLOOP.
    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhim_i_services
        UPDATE FIELDS (  amount disc  )
        WITH CORRESPONDING #( it_service )
        FAILED DATA(fail_service)
        REPORTED DATA(report_service)
        MAPPED DATA(map_service).
    MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    EXECUTE recalcnetamt
    FROM CORRESPONDING #( keys ).
  ENDMETHOD.
****************************************************REFUND AMOUNT***********************************************************************
  METHOD refundnetamt.
    TYPES: BEGIN OF ty_total,
             netprice  TYPE zhims_i_opd_bill-net_amount,
             discprice TYPE zhims_i_opd_bill-discount,
             refund    TYPE zhims_i_opd_bill-refund_amount,
             receipt   TYPE zhims_i_opd_bill-due_amount,
             cuky      TYPE zhims_i_opd_bill-cuky_field,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .
    DATA : failed_error   LIKE LINE OF failed-zhims_i_opd_bill.

    DATA: lv_netprice       TYPE zhims_i_opd_bill-net_amount,
          lv_discprice      TYPE zhims_i_opd_bill-gross_amount,
          lv_grossprice     TYPE zhims_i_opd_bill-gross_amount,
          lv_refund         TYPE zhims_i_opd_bill-refund_amount,
          lv_netprice_child TYPE zhims_i_opd_bill-net_amount,
          lv_refund_child   TYPE zhims_i_opd_bill-refund_amount,
          lv_cuky           TYPE zhims_i_opd_bill-cuky_field.

    DATA temp_keys LIKE keys.
    IF keys[ 1 ]-payer IS INITIAL AND keys[ 1 ]-payeruhid IS INITIAL.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = keys[ 1 ]-%is_draft opd_bill = keys[ 1 ]-opd_bill payer = keys[ 2 ]-payer payeruhid = keys[ 3 ]-payeruhid  ) ).
    ELSE.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 1 ]-payer payeruhid = keys[ 1 ]-payeruhid  ) ).
    ENDIF.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    ALL FIELDS
    WITH CORRESPONDING #(  temp_keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child1
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_service).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_clinic).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_rcpt).




    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
*
      LOOP AT it_service ASSIGNING FIELD-SYMBOL(<wa_service>)
                                 USING KEY entity
                                 WHERE opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid

                                .
        DATA :   lv_disc_service TYPE zhims_i_opd_bill-gross_amount.

*        IF <wa_service>-refundstatus IS INITIAL.
        lv_netprice_child = <wa_service>-amount.
        lv_disc_service  =  (  <wa_service>-charge * <wa_service>-quanty  ) * ( <wa_service>-disc / 100 ) .
        IF <wa_service>-refundstatus = 'REFUND'.
          lv_refund_child = <wa_service>-amount.

        ENDIF.

        APPEND VALUE #(   netprice = lv_netprice_child discprice = lv_disc_service cuky = <wa_service>-cuky_field refund = lv_refund_child )
        TO lt_total.
        CLEAR : lv_netprice_child, lv_refund_child.
      ENDLOOP.

      LOOP AT it_clinic ASSIGNING FIELD-SYMBOL(<wa_clinic>)
                                 USING KEY entity
                                 WHERE  opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid
                                 .
        DATA :   lv_disc_clinic TYPE zhims_i_opd_bill-gross_amount.

        IF <wa_clinic>-refundstatus IS INITIAL.
          lv_netprice_child = <wa_clinic>-amount.
          lv_disc_clinic  =  (  <wa_clinic>-doctor_pymt * 1  ) * ( <wa_clinic>-disc / 100 ) .
        ELSEIF <wa_clinic>-refundstatus = 'REFUND'.
          lv_refund_child = <wa_clinic>-amount.

        ENDIF.
        APPEND VALUE #(   netprice = lv_netprice_child discprice = lv_disc_clinic cuky = <wa_clinic>-cuky_field refund = lv_refund_child )
        TO lt_total.
        CLEAR : lv_netprice_child, lv_refund_child.
      ENDLOOP.
      LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_item>)
                                       USING KEY entity
                                       WHERE opd_bill = <wa_bills>-opd_bill
                                       AND payer = <wa_bills>-payer
                                       AND payeruhid = <wa_bills>-payeruhid.


        APPEND VALUE #( receipt =  <wa_item>-opdamount  )
        TO lt_total.
      ENDLOOP.
      DATA : lv_rcpt TYPE zhims_i_opd_bill-due_amount.
      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netprice  += <ls_total>-netprice.
        lv_discprice += <ls_total>-discprice.
        lv_refund += <ls_total>-refund.
        lv_rcpt += <ls_total>-receipt.
        <wa_bills>-cuky_field = 'INR'.

      ENDLOOP.
      IF lv_rcpt GE lv_refund..
        DATA :   lv_hdr_disamt TYPE zhims_i_opd_bill-gross_amount.

        <wa_bills>-refund_amount = lv_refund.

        <wa_bills>-discount = lv_discprice + lv_hdr_disamt.
        <wa_bills>-due_amount = <wa_bills>-net_amount - lv_rcpt.
        <wa_bills>-rcpt_amount = lv_rcpt.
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
        <wa_bills>-refunddate = valid_date.
        <wa_bills>-refundedby = username.
        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhims_i_opd_bill
        UPDATE FIELDS ( net_amount amount refund_amount discount gross_amount cuky_field due_amount rcpt_amount refunddate refundedby
       )
        WITH CORRESPONDING #( it_bills ).
        CLEAR : lv_netprice, lv_discprice, lv_refund.
      ELSEIF lv_rcpt > 0  AND  lv_rcpt LT lv_refund .
        <wa_bills>-refund_amount = lv_rcpt.
        <wa_bills>-discount = lv_discprice + lv_hdr_disamt.
        <wa_bills>-due_amount = <wa_bills>-net_amount - lv_rcpt.
        <wa_bills>-rcpt_amount = lv_rcpt.
        TRY.
            time_zone = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD systime.
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME systime_local.
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE valid_date.
        TRY.
            username   = cl_abap_context_info=>get_user_description( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        <wa_bills>-refunddate = valid_date.
        <wa_bills>-refundedby = username.
        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhims_i_opd_bill
        UPDATE FIELDS ( net_amount amount refund_amount discount gross_amount cuky_field due_amount rcpt_amount refunddate refundedby
       )
        WITH CORRESPONDING #( it_bills ).
      ELSE.
        failed_error-%key = <wa_bills>-%key.
        APPEND failed_error TO failed-zhims_i_opd_bill.
        CLEAR: failed_error.
      ENDIF.
    ENDLOOP.
****************************************************REFUND AMOUNT***********************************************************************


  ENDMETHOD.

  METHOD earlynumbering_cba_rcpt.


    SELECT opd_bill, slno, payer FROM zopd_rcpt_billdt
    FOR ALL ENTRIES IN @entities
    WHERE opd_bill = @entities-opd_bill
    AND payer = @entities-payer
     INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.
    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( slno ) FROM @lt_tab AS itemkeys
       WHERE opd_bill = @ls_final_key-opd_bill
         AND payer = @ls_final_key-payer
       INTO @DATA(lv_itemno).
      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.
        ls_item-slno = lv_itemno.
        ls_item-opd_bill = ls_final_key-opd_bill.
        ls_item-payer = ls_final_key-payer.
        DATA temp_cid TYPE string.
        APPEND VALUE #( %cid = ls_item-%cid  %is_draft = ls_item-%is_draft %key = ls_item-%key  ) TO mapped-zhims_i_opd_rcpt.
      ENDLOOP.
********************************
    ENDLOOP.


  ENDMETHOD.

  METHOD receipt.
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
      BEGIN OF ty_form_body,
        form_name   TYPE c LENGTH 30,
        description TYPE c LENGTH 280,
        note        TYPE c LENGTH 30,
      END OF ty_form_body,
      BEGIN OF ty_version_history,
        version_object_id      TYPE string,
        version_number         TYPE string,
        is_latest_version      TYPE abap_boolean,
        last_modification_date TYPE string,
      END OF ty_version_history.
    TYPES: BEGIN OF ty_ipd_rcpt_itm,
             rcv_frm  TYPE zpatient_name,
             amt_word TYPE c LENGTH 60,
             pay_mode TYPE zopd_rcpt_bill-paymentmode,
             amt      TYPE zopd_rcpt_bill-opdamount,
             doc_no   TYPE zopd_rcpt_bill-documentsno,
             bank     TYPE zopd_rcpt_bill-bank,
             date     TYPE zopd_rcpt_bill-opddate,
           END OF ty_ipd_rcpt_itm.

    TYPES: BEGIN OF ty_xml,

             billno        TYPE zadm_id,
             pat_name      TYPE zpatient_name,
             rec_date      TYPE zdate,
             pat_code      TYPE zpatient_id,
             rec_time      TYPE ztime,
             rec_by        TYPE c LENGTH 80,
             time          TYPE ztime,
             total_rcv_amt TYPE zamount,
             billnof       TYPE c LENGTH 15,
             due_amt       TYPE zamount,
             row1          TYPE STANDARD TABLE OF ty_ipd_rcpt_itm WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.
    DATA : it_xml TYPE STANDARD TABLE OF ty_xml,
           wa_xml TYPE ty_xml
           .
    TYPES: BEGIN OF ty_xml_rcpt,

             billno        TYPE zadm_id,
             pat_name      TYPE zpatient_name,
             rec_date      TYPE zdate,
             pat_code      TYPE zpatient_id,
             rec_time      TYPE ztime,
             rec_by        TYPE c LENGTH 80,
             time          TYPE ztime,
             total_rcv_amt TYPE zamount,
             billnof       TYPE c LENGTH 15,
             due_amt       TYPE zamount,
             row1          TYPE STANDARD TABLE OF ty_ipd_rcpt_itm WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml_rcpt.
    DATA : it_xml_rcpt       TYPE STANDARD TABLE OF ty_xml_rcpt,
           wa_xml_rcpt       TYPE ty_xml_rcpt,
           it_xml_rcpt_itm   TYPE STANDARD TABLE OF ty_ipd_rcpt_itm,
           wa_xml_rcpt_itm   TYPE ty_ipd_rcpt_itm,

           tt_templates_rcpt TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,

           tt_forms_rcpt     TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,

           tt_versions_rcpt  TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form_rcpt TYPE ty_form_body.
    DATA: rs_template_rcpt TYPE ty_template_body.
    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
     ENTITY zhims_i_opd_bill
     ALL FIELDS
     WITH CORRESPONDING #(  keys )
     RESULT DATA(it_opd_pdf).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_rcpt_pdf).
    SORT it_rcpt_pdf BY slno.
    LOOP AT it_opd_pdf ASSIGNING FIELD-SYMBOL(<fs_opd_pdf>).
      SELECT SINGLE ztitle, zfname, zmname, zlname, zage, zage_unit, zgender FROM zpatient_reg
                WHERE customerid EQ @<fs_opd_pdf>-patient_id INTO
                ( @DATA(lv_title), @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @DATA(lv_age),  @DATA(lv_ageunit),  @DATA(lv_sex)  ).
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid =  @<fs_opd_pdf>-patient_id INTO @DATA(lv_location).
      IF <fs_opd_pdf>-%is_draft = if_abap_behv=>mk-off.
        wa_xml_rcpt-billno            = <fs_opd_pdf>-opd_bill.
        CONCATENATE lv_title lv_fname lv_mname lv_lname INTO wa_xml_rcpt-pat_name SEPARATED BY space.
        CONCATENATE lv_title lv_fname lv_mname lv_lname INTO   wa_xml_rcpt_itm-rcv_frm SEPARATED BY space.
        wa_xml_rcpt-rec_date          = <fs_opd_pdf>-zdate.
        wa_xml_rcpt-pat_code          = <fs_opd_pdf>-patient_id.
        wa_xml_rcpt-rec_time          = <fs_opd_pdf>-ztime.
        wa_xml_rcpt-time              = systime_local.
        wa_xml_rcpt-total_rcv_amt     = <fs_opd_pdf>-rcpt_amount.
        wa_xml_rcpt-billnof           = <fs_opd_pdf>-opd_bill.
        wa_xml_rcpt-due_amt           = <fs_opd_pdf>-due_amount.
        TRY.
            wa_xml_rcpt-rec_by    = cl_abap_context_info=>get_user_description( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        LOOP AT it_rcpt_pdf ASSIGNING FIELD-SYMBOL(<fs_rcpt_pdfs>).
          wa_xml_rcpt_itm-pay_mode      = <fs_rcpt_pdfs>-paymentmode.
          wa_xml_rcpt_itm-date       = <fs_rcpt_pdfs>-opddate.

          wa_xml_rcpt_itm-amt       = <fs_rcpt_pdfs>-opdamount.
          wa_xml_rcpt_itm-doc_no     = <fs_rcpt_pdfs>-documentsno.
          IF <fs_rcpt_pdfs>-bank IS INITIAL.
            wa_xml_rcpt_itm-bank =  <fs_rcpt_pdfs>-marchantbank.
          ELSE.
            wa_xml_rcpt_itm-bank = <fs_rcpt_pdfs>-bank.
          ENDIF.

          APPEND wa_xml_rcpt_itm TO it_xml_rcpt_itm.


        ENDLOOP.


        DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
        MOVE-CORRESPONDING it_xml_rcpt_itm TO wa_xml_rcpt-row1.
        CALL TRANSFORMATION ztrans_opd_recpt SOURCE root = wa_xml_rcpt  RESULT XML lo_xml_conv2.
        CLEAR : wa_xml_rcpt_itm.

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
**********************************************************************
*                           Call Adobe Form
**********************************************************************

        TRY.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination2) =
              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_RECEIPT' ).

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


            DATA lr_data_ser TYPE REF TO data.
            lr_data_ser = /ui2/cl_json=>generate(
              json        = lv_response2
              pretty_name = /ui2/cl_json=>pretty_mode-camel_case
            ).
            IF lr_data_ser IS BOUND.
              ASSIGN lr_data_ser->* TO FIELD-SYMBOL(<data3>).
              __json2abap(
                EXPORTING
                  ir_input_data = <data3>
                CHANGING
                  cr_abap_data  = rs_form_rcpt
              ).

            ENDIF.
          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
            "error handling
        ENDTRY.


        TRY.
            "create http destination by url; API endpoint for API sandbox
            IF lv_location = 'KOLKATA'.
              DATA(lo_http_destination3) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_RECEIPT/templates/ZOPD_RECEIPT' ).
            ELSEIF lv_location = 'SILIGURI'.

              lo_http_destination3 =
              cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_RECEIPT/templates/ZOPD_RECEIPT_SILIGURI' ).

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

        DATA lr_data4 TYPE REF TO data.
        lr_data4 = /ui2/cl_json=>generate(
          json        = lv_response3
          pretty_name = /ui2/cl_json=>pretty_mode-camel_case
        ).
        IF lr_data4 IS BOUND.
          ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
          __json2abap(
            EXPORTING
              ir_input_data = <data4>
            CHANGING
              cr_abap_data  = rs_template_rcpt
          ).
        ENDIF.

        DATA(ls_output) = lo_xml_conv2->get_output(  ).
        TRY.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
*               iv_pq_name      = 'PRINT_QUEUE'
                iv_xml_data     = ls_output
                iv_xdp_layout   = rs_template_rcpt-xdp_template
                is_options      = VALUE #(
                  trace_level = 4 "Use 0 in production environment
                )
              IMPORTING
                ev_trace_string = DATA(lv_trace)
                ev_pdf          = DATA(lv_pdf)
                ev_pages        = DATA(lv_pages)
            ).



          CATCH cx_fp_ads_util.
            "handle exception
        ENDTRY.
        DATA lv_itemno TYPE n.
        lv_itemno += 1.
        <fs_opd_pdf>-rcpt_attachment = lv_pdf.
        <fs_opd_pdf>-rcpt_mimetype = 'APPLICATION/PDF'.

        CONCATENATE <fs_opd_pdf>-opd_bill 'RCPT.PDF' INTO <fs_opd_pdf>-rcpt_filename.


        MODIFY ENTITY IN LOCAL MODE zhims_i_opd_bill
         UPDATE FIELDS ( rcpt_attachment rcpt_mimetype rcpt_filename  )

             WITH VALUE #( ( %key = <fs_opd_pdf>-%key
                          %is_draft = <fs_opd_pdf>-%is_draft

                           rcpt_attachment = <fs_opd_pdf>-rcpt_attachment
                           rcpt_mimetype = <fs_opd_pdf>-rcpt_mimetype
                           rcpt_filename = <fs_opd_pdf>-rcpt_filename

                      %control = VALUE #(
                           rcpt_attachment    = if_abap_behv=>mk-on
                           rcpt_mimetype = if_abap_behv=>mk-on
                           rcpt_filename = if_abap_behv=>mk-on

                    )  ) )
         REPORTED DATA(report_pdf)
         FAILED DATA(failed_pdf).

      ENDIF.
    ENDLOOP.
    CLEAR : lv_itemno.
  ENDMETHOD.

  METHOD recaldue.
    TYPES: BEGIN OF ty_total,
             receipt TYPE zhims_i_opd_bill-amount,
             due     TYPE zhims_i_opd_bill-due_amount,
             cuky    TYPE zhims_i_opd_bill-cuky_field,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .
    DATA: report LIKE LINE OF reported-zhims_i_opd_rcpt.

    DATA: lv_receipt TYPE zhims_i_opd_bill-amount,
          lv_due     TYPE zhims_i_opd_bill-due_amount,
          lv_cuky    TYPE zhims_i_opd_bill-cuky_field.


    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_rcpt).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( it_rcpt )
    RESULT DATA(it_item).


    CLEAR : lt_total.

    LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_rcpt>).
*
      LOOP AT it_item ASSIGNING FIELD-SYMBOL(<wa_item>)
                                 USING KEY entity
                                 WHERE opd_bill = <wa_rcpt>-opd_bill.


        APPEND VALUE #( receipt =  <wa_item>-opdamount  )
        TO lt_total.

      ENDLOOP.

      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_receipt  += <ls_total>-receipt.

      ENDLOOP.


*      <wa_rcpt>-rcpt_amount = lv_receipt.
      <wa_rcpt>-due_amount = ( <wa_rcpt>-net_amount  - <wa_rcpt>-cancel_amount  ) - ( lv_receipt  ) .
      <wa_rcpt>-rcpt_amount = lv_receipt.
      <wa_rcpt>-cuky_field = 'INR'.
      MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
      UPDATE FIELDS ( due_amount rcpt_amount )
      WITH CORRESPONDING #( it_rcpt ) .

      CLEAR : lv_receipt.

    ENDLOOP.
  ENDMETHOD.

  METHOD print.


    " -----------------------------------------------------------------------
    " 1. TYPE DEFINITIONS
    " -----------------------------------------------------------------------
    TYPES: BEGIN OF ty_comp,
             comp     TYPE c LENGTH 40,
             comp_des TYPE c LENGTH 500,
           END OF ty_comp.

    TYPES: BEGIN OF ty_foot_total,
             total_rs TYPE zamount,
             pay_rs   TYPE zamount,
           END OF ty_foot_total.

    TYPES: BEGIN OF ty_foot_you_save,
             save_rs TYPE zamount,
           END OF ty_foot_you_save.

    TYPES: BEGIN OF ty_foot_sign,
             prepared_by TYPE c LENGTH 80,
             pre_time    TYPE ztime,
           END OF ty_foot_sign.

    TYPES: BEGIN OF ty_footer,
             gross_amt TYPE zamount,
             net_amt   TYPE zamount,
             paid      TYPE zamount,
             due_amt   TYPE zamount,
             discount  TYPE zamount,
           END OF ty_footer.

    TYPES: BEGIN OF ty_pre,
             pre_by TYPE c LENGTH 80,
             time   TYPE ztime,
           END OF ty_pre.

    TYPES: BEGIN OF ty_xml, " Structure for BOM
             billno        TYPE zadm_id,
             pat_name      TYPE zpatient_name,
             pat_add       TYPE c LENGTH 120,
             ref_no        TYPE zref_no,
             bill_date     TYPE zvdate,
             sex           TYPE zgender,
             age           TYPE c LENGTH 40,
             pat_code      TYPE zpatient_id,
             val_date      TYPE zvdate,
             payer         TYPE c LENGTH 120,
             doctor        TYPE zext_doctor,
             scheme        TYPE c LENGTH 10,
             package_name  TYPE c LENGTH 120,
             body          TYPE STANDARD TABLE OF ty_comp WITH NON-UNIQUE DEFAULT KEY,
             foot_total    TYPE STANDARD TABLE OF ty_foot_total WITH NON-UNIQUE DEFAULT KEY,
             foot_you_save TYPE STANDARD TABLE OF ty_foot_you_save WITH NON-UNIQUE DEFAULT KEY,
             foot_sign     TYPE STANDARD TABLE OF ty_foot_sign WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    TYPES: BEGIN OF ty_ser_item,
             sl_no     TYPE zslno,
             pack_name TYPE c LENGTH 300,
             remarks   TYPE c LENGTH 40,
             qty       TYPE zquanty,
             charge    TYPE zamount,
             disc      TYPE zdiscount,
             dis_amt   TYPE zamount,
             amt       TYPE zamount,
           END OF ty_ser_item.
    DATA: lv_pack_name   TYPE c LENGTH 300.
    TYPES: BEGIN OF ty_xml_opdser, " Structure for OPD Service
             service_item_1 TYPE STANDARD TABLE OF ty_ser_item WITH NON-UNIQUE DEFAULT KEY,
             footer         TYPE STANDARD TABLE OF ty_footer WITH NON-UNIQUE DEFAULT KEY,
             pre            TYPE STANDARD TABLE OF ty_pre WITH NON-UNIQUE DEFAULT KEY,
             billno         TYPE zadm_id,
             pat_name       TYPE zpatient_name,
             pat_add        TYPE c LENGTH 100,
             ref_no         TYPE zref_no,
             bill_date      TYPE zvdate,
             sex            TYPE zgender,
             age            TYPE c LENGTH 40,
             pat_code       TYPE zpatient_id,
             val_date       TYPE zvdate,
             payer          TYPE c LENGTH 100,
             doctor         TYPE zext_doctor,
           END OF ty_xml_opdser.

    TYPES: BEGIN OF ty_clinic_item,
             clinic_type TYPE c LENGTH 100,
             doctor      TYPE zdoc_name,
             amt         TYPE zamount,
           END OF ty_clinic_item.

    TYPES: BEGIN OF ty_xml_opdclinic, " Structure for Clinic Booking
             clinic_item TYPE STANDARD TABLE OF ty_clinic_item WITH NON-UNIQUE DEFAULT KEY,
             billno      TYPE zadm_id,
             pat_name    TYPE zpatient_name,
             ref_no      TYPE zref_no,
             bill_date   TYPE zvdate,
             sex         TYPE zgender,
             age         TYPE c LENGTH 40,
             visit_date  TYPE zvdate,
             scheme      TYPE zscheme,
             pat_code    TYPE zpatient_id,
             val_date    TYPE zvdate,
             payer       TYPE c LENGTH 100,
             doctor      TYPE zext_doctor,
             gro_amt     TYPE zamount,
             net_amt     TYPE zamount,
             paid        TYPE zamount,
             due_amt     TYPE zamount,
             pre_by      TYPE c LENGTH 80,
             time        TYPE ztime,
           END OF ty_xml_opdclinic.

    " --- ADS API Types ---
    TYPES: BEGIN OF ty_template_body,
             xdp_template        TYPE xstring,
             template_name       TYPE c LENGTH 30,
             description         TYPE c LENGTH 280,
             note                TYPE c LENGTH 280,
             locale              TYPE c LENGTH 6,
             language            TYPE c LENGTH 280,
             master_language     TYPE c LENGTH 280,
             business_area       TYPE c LENGTH 280,
             business_department TYPE c LENGTH 280,
           END OF ty_template_body.


    " --- B. DATA RETRIEVAL ---
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_opd_pdf).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill BY \_child1
      ALL FIELDS WITH CORRESPONDING #( it_opd_pdf )
      RESULT DATA(it_seritem_pdf).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill BY \_child
      ALL FIELDS WITH CORRESPONDING #( it_opd_pdf )
      RESULT DATA(it_clinicitem_pdf).

    DATA: lv_pdf_output   TYPE xstring,
          lv_xml_data     TYPE xstring,
          lv_bearer_token TYPE string.

    " XML Structures & Internal Tables
    DATA: wa_xml_opdser TYPE ty_xml_opdser,
          wa_xml_bom    TYPE ty_xml,
          wa_xml_clinic TYPE ty_xml_opdclinic.

    DATA: it_seritem       TYPE STANDARD TABLE OF ty_ser_item,
          wa_seritem       TYPE ty_ser_item,
          it_clinicitem    TYPE STANDARD TABLE OF ty_clinic_item,
          wa_clinicitem    TYPE ty_clinic_item,
          wa_footer        TYPE ty_footer,
          it_footer        TYPE STANDARD TABLE OF ty_footer,
          wa_pre           TYPE ty_pre,
          it_pre           TYPE STANDARD TABLE OF ty_pre,
          wa_comp          TYPE ty_comp,
          it_comp          TYPE STANDARD TABLE OF ty_comp,
          wa_foot_total    TYPE ty_foot_total,
          it_foot_total    TYPE STANDARD TABLE OF ty_foot_total,
          wa_foot_you_save TYPE ty_foot_you_save,
          it_foot_you_save TYPE STANDARD TABLE OF ty_foot_you_save,
          wa_foot_sign     TYPE ty_foot_sign,
          it_foot_sign     TYPE STANDARD TABLE OF ty_foot_sign.

    DATA: lv_is_bom TYPE abap_bool.
    DATA: lv_total_rs      TYPE zamount, lv_disc_amt_ser TYPE zamount, lv_net_amt_ser TYPE zamount, lv_gross_amt_ser TYPE zamount.
    DATA: e_months TYPE i, e_days TYPE i, e_years TYPE i.
    DATA: lv_count TYPE i.

    DATA: rs_template TYPE ty_template_body.
    DATA: lv_form_name TYPE string.

    DATA(obj_class) = NEW zdate_to_age( ).
    DATA(sys_date)  = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
        GET TIME STAMP FIELD DATA(systime).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
      CATCH cx_root.
    ENDTRY.

    " --- C. MAIN LOOP ---
    LOOP AT it_opd_pdf ASSIGNING FIELD-SYMBOL(<fs_opd_pdf>).

      IF <fs_opd_pdf>-%is_draft NE if_abap_behv=>mk-off.
        CONTINUE.
      ENDIF.

      CLEAR: lv_pdf_output, lv_xml_data, lv_bearer_token, rs_template, lv_form_name.
      CLEAR: wa_xml_opdser, wa_xml_bom, wa_xml_clinic.
      CLEAR: it_seritem, it_clinicitem, it_footer, it_pre, it_comp, it_foot_total, it_foot_you_save, it_foot_sign.

      " =========================================================
      " 1. GET OAUTH TOKEN (Mandatory)
      " =========================================================
      TRY.
          DATA(lo_dest) = cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
          DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).

          lo_client->get_http_request( )->set_authorization_basic(
              i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
              i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8='
          ).
          lo_client->get_http_request( )->set_header_fields( VALUE #( ( name = 'Accept' value = 'application/json' ) ) ).

          DATA(lo_response) = lo_client->execute( if_web_http_client=>post ).
          DATA(lv_json) = lo_response->get_text( ).

          SPLIT lv_json AT '"access_token":"' INTO DATA(dummy) DATA(lv_temp).
          SPLIT lv_temp AT '"' INTO lv_bearer_token dummy.
          lv_bearer_token = |Bearer { lv_bearer_token }|.

        CATCH cx_root.
          CONTINUE. " Cannot proceed without token
      ENDTRY.

      " =========================================================
      " 2. FETCH COMMON PATIENT INFO
      " =========================================================
      SELECT SINGLE ztitle, zfname, zmname, zlname, zage, zage_unit, zgender, zstr_adr, zlocality, zps, zcity, zmob, zdob
        FROM zpatient_reg WHERE customerid EQ @<fs_opd_pdf>-patient_id
        INTO @DATA(ls_pat).
      SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid EQ @<fs_opd_pdf>-patient_id
              INTO @DATA(ls_location).
      DATA(lv_pat_name) = |{ ls_pat-ztitle } { ls_pat-zfname } { ls_pat-zmname } { ls_pat-zlname }|.
      CONDENSE lv_pat_name.

      DATA(lv_pat_add) = |{ ls_pat-zstr_adr } { ls_pat-zlocality } { ls_pat-zps } { ls_pat-zcity }|.
      IF ls_pat-zmob IS NOT INITIAL.
        lv_pat_add = |{ lv_pat_add }, { ls_pat-zmob }|.
      ENDIF.
      CONDENSE lv_pat_add.

      DATA lv_age_str TYPE c LENGTH 40.
      IF ls_pat-zdob IS NOT INITIAL.
        obj_class->date_to_age( EXPORTING i_from_date = ls_pat-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
        IF e_years IS NOT INITIAL.
          lv_age_str = |{ e_years } Year(s) { e_months } Month(s) { e_days } Day(s)|.
        ELSEIF e_months IS NOT INITIAL.
          lv_age_str = |{ e_months } Month(s) { e_days } Day(s)|.
        ELSE.
          lv_age_str = |{ e_days } Day(s)|.
        ENDIF.
      ELSE.
        SHIFT ls_pat-zage LEFT DELETING LEADING '0'.
        lv_age_str = |{ ls_pat-zage } { ls_pat-zage_unit }|.
      ENDIF.

      DATA(lo_xml_writer) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).

      " =========================================================
      " 3. LOGIC BRANCH: OPD SERVICE (Standard vs BOM)
      " =========================================================
      IF <fs_opd_pdf>-either = 'OPD SERVIC'.
        READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
           ENTITY zhims_i_opd_bill
             ALL FIELDS WITH CORRESPONDING #( keys )
             RESULT DATA(lt_opd_bill_check)
           ENTITY zhims_i_opd_bill BY \_lab
             ALL FIELDS WITH CORRESPONDING #( keys )
             RESULT DATA(lt_opd_services_check).

        LOOP AT lt_opd_bill_check ASSIGNING FIELD-SYMBOL(<fs_check_header>).
          DATA(lv_is_sent)       = abap_false.
          DATA(lv_has_lab_items) = abap_false.

          LOOP AT lt_opd_services_check ASSIGNING FIELD-SYMBOL(<fs_check_service>).

            lv_has_lab_items = abap_true.
            IF <fs_check_service>-flag = 'X'.
              lv_is_sent = abap_true.
              EXIT.
            ENDIF.
          ENDLOOP.

          IF lv_is_sent = abap_false.
            APPEND VALUE #( %tky = <fs_check_header>-%tky ) TO failed-zhims_i_opd_bill.
            APPEND VALUE #(
              %tky = <fs_check_header>-%tky
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'Print not allowed. Please click "POST" first.'
                     )
            ) TO reported-zhims_i_opd_bill.
            RETURN.
          ENDIF.
        ENDLOOP.

        lv_is_bom = abap_false.
        lv_total_rs = 0. lv_disc_amt_ser = 0. lv_net_amt_ser = 0. lv_count = 1.

        " --- 3a. Loop Items to Determine Type & Populate Data ---
        LOOP AT it_seritem_pdf INTO DATA(ls_item) WHERE opd_id = <fs_opd_pdf>-opd_bill AND refundstatus IS INITIAL AND ser_pack IS NOT INITIAL.
          IF ls_item-%is_draft = if_abap_behv=>mk-off.

            " Check for BOM Material
            SELECT SINGLE material FROM zopd_pack_hd WHERE material = @ls_item-sermatnr INTO @DATA(lv_mat).
            IF lv_mat IS NOT INITIAL.
              lv_is_bom = abap_true.
            ENDIF.

            " Alias Check Logic
            lv_pack_name = ls_item-ser_pack.
            SELECT SINGLE payer FROM zbm_serp_alias WHERE payer = @<fs_opd_pdf>-payername INTO @DATA(lv_payer_check).
            IF lv_payer_check IS NOT INITIAL.

              SELECT SINGLE spalias FROM zbm_serp_alias_i
                WHERE payer = @<fs_opd_pdf>-payername AND matnr = @ls_item-sermatnr
                AND validfo <= @ls_item-book_dt AND validto >= @ls_item-book_dt
                INTO @DATA(lv_alias).
            ELSE.
              SELECT SINGLE name FROM zpayer_rate_hd WHERE payer = @<fs_opd_pdf>-payer AND uhid IS INITIAL INTO @DATA(lv_ratepayer).

              SELECT SINGLE spalias FROM zbm_serp_alias_i
                 WHERE payer = @lv_ratepayer AND matnr = @ls_item-sermatnr
                 AND validfo <= @ls_item-book_dt AND validto >= @ls_item-book_dt
                 INTO @lv_alias.
            ENDIF.
            IF lv_alias IS NOT INITIAL.
              lv_pack_name = lv_alias.
            ENDIF.
            CLEAR lv_alias.
            wa_seritem-sl_no     = lv_count.
            wa_seritem-pack_name = lv_pack_name.
            wa_seritem-remarks   = ls_item-remarks.
            wa_seritem-qty       = ls_item-quanty.
            wa_seritem-charge    = ls_item-charge.
            wa_seritem-disc      = ls_item-disc.
            wa_seritem-dis_amt   = ( ls_item-charge * ls_item-quanty ) - ls_item-amount.
            wa_seritem-amt       = ls_item-amount.
            APPEND wa_seritem TO it_seritem.

            lv_net_amt_ser  += ls_item-amount.
            lv_disc_amt_ser += wa_seritem-dis_amt.
            lv_count += 1.

            " If BOM, populate components immediately
            IF lv_is_bom = abap_true.
              wa_xml_bom-package_name = ls_item-ser_pack.
              SELECT * FROM zopd_pack_it WHERE material = @ls_item-sermatnr INTO TABLE @DATA(lt_bom_comp).
              LOOP AT lt_bom_comp INTO DATA(wa_bom_db).
                wa_comp-comp = wa_bom_db-componentdes.
                wa_comp-comp_des = wa_bom_db-remarks.
                APPEND wa_comp TO it_comp.

              ENDLOOP.

            ENDIF.
          ENDIF.
        ENDLOOP.
        lv_gross_amt_ser = lv_net_amt_ser + lv_disc_amt_ser.

        " --- 3b. BOM Specific Logic ---
        IF lv_is_bom = abap_true.
          wa_xml_bom-billno    = <fs_opd_pdf>-opd_bill.
          wa_xml_bom-pat_name  = lv_pat_name.
          wa_xml_bom-pat_add   = lv_pat_add.
          wa_xml_bom-ref_no    = <fs_opd_pdf>-ref.
          wa_xml_bom-bill_date = <fs_opd_pdf>-zdate.
          wa_xml_bom-pat_code  = <fs_opd_pdf>-patient_id.
          wa_xml_bom-val_date  = <fs_opd_pdf>-vdate.
          wa_xml_bom-payer     = <fs_opd_pdf>-payername.
          wa_xml_bom-doctor    = COND #( WHEN <fs_opd_pdf>-int_doctor IS NOT INITIAL THEN <fs_opd_pdf>-int_doctor ELSE <fs_opd_pdf>-ext_doctor ).
          wa_xml_bom-age       = lv_age_str.
          wa_xml_bom-sex       = ls_pat-zgender.

          wa_foot_total-total_rs = <fs_opd_pdf>-gross_amount.
          wa_foot_total-pay_rs   = lv_net_amt_ser.
          APPEND wa_foot_total TO it_foot_total.

          wa_foot_you_save-save_rs = <fs_opd_pdf>-discount.
          APPEND wa_foot_you_save TO it_foot_you_save.

          wa_foot_sign-pre_time = systime_local.
          TRY.
              wa_foot_sign-prepared_by = cl_abap_context_info=>get_user_description( ).
            CATCH cx_root.
          ENDTRY.
          APPEND wa_foot_sign TO it_foot_sign.

          MOVE-CORRESPONDING it_comp TO wa_xml_bom-body.
          MOVE-CORRESPONDING it_foot_total TO wa_xml_bom-foot_total.
          MOVE-CORRESPONDING it_foot_you_save TO wa_xml_bom-foot_you_save.
          MOVE-CORRESPONDING it_foot_sign TO wa_xml_bom-foot_sign.

          CALL TRANSFORMATION ztrans_bom_mat SOURCE root = wa_xml_bom RESULT XML lo_xml_writer.
          lv_form_name = 'ZOPD_BILL_BOM'.

          " --- 3c. Standard Service Logic ---
        ELSE.
          wa_xml_opdser-billno    = <fs_opd_pdf>-opd_bill.
          wa_xml_opdser-pat_name  = lv_pat_name.
          wa_xml_opdser-pat_add   = lv_pat_add.
          wa_xml_opdser-ref_no    = <fs_opd_pdf>-ref.
          wa_xml_opdser-bill_date = <fs_opd_pdf>-zdate.
          wa_xml_opdser-sex       = ls_pat-zgender.
          wa_xml_opdser-age       = lv_age_str.
          wa_xml_opdser-pat_code  = <fs_opd_pdf>-patient_id.
          wa_xml_opdser-val_date  = <fs_opd_pdf>-vdate.
          wa_xml_opdser-payer     = <fs_opd_pdf>-payername.
          wa_xml_opdser-doctor    = |{ <fs_opd_pdf>-ext_doctor } { <fs_opd_pdf>-int_doctor }|.
          CONDENSE wa_xml_opdser-doctor.

          wa_footer-gross_amt = lv_gross_amt_ser.
          wa_footer-discount  = lv_disc_amt_ser.
          wa_footer-net_amt   = lv_net_amt_ser.
          wa_footer-paid      = <fs_opd_pdf>-rcpt_amount.
          wa_footer-due_amt   = <fs_opd_pdf>-due_amount.
          APPEND wa_footer TO it_footer.

          TRY.
              wa_pre-pre_by = cl_abap_context_info=>get_user_description( ).
            CATCH cx_root.
          ENDTRY.
          wa_pre-time = systime_local.
          APPEND wa_pre TO it_pre.

          MOVE-CORRESPONDING it_seritem TO wa_xml_opdser-service_item_1.
          MOVE-CORRESPONDING it_footer TO wa_xml_opdser-footer.
          MOVE-CORRESPONDING it_pre TO wa_xml_opdser-pre.

          CALL TRANSFORMATION ztrans_opd_bill_ser_mat SOURCE root = wa_xml_opdser RESULT XML lo_xml_writer.
          lv_form_name = 'ZOPD_SERVICE_BILL'.
        ENDIF.

        " =========================================================
        " 4. LOGIC BRANCH: CLINIC BOOKING
        " =========================================================
      ELSEIF <fs_opd_pdf>-either = 'CL BOOKING'.

        wa_xml_clinic-billno     = <fs_opd_pdf>-opd_bill.
        wa_xml_clinic-pat_name   = lv_pat_name.
        wa_xml_clinic-ref_no     = <fs_opd_pdf>-ref.
        wa_xml_clinic-bill_date  = <fs_opd_pdf>-zdate.
        wa_xml_clinic-visit_date = <fs_opd_pdf>-zdate.
        wa_xml_clinic-sex        = ls_pat-zgender.
        wa_xml_clinic-pat_code   = <fs_opd_pdf>-patient_id.
        wa_xml_clinic-val_date   = <fs_opd_pdf>-vdate.
        wa_xml_clinic-payer      = <fs_opd_pdf>-payername.
        wa_xml_clinic-gro_amt    = <fs_opd_pdf>-gross_amount.
        wa_xml_clinic-net_amt    = <fs_opd_pdf>-net_amount.
        wa_xml_clinic-paid       = <fs_opd_pdf>-rcpt_amount.
        wa_xml_clinic-due_amt    = <fs_opd_pdf>-due_amount.
        wa_xml_clinic-time       = systime_local.
        wa_xml_clinic-age        = lv_age_str.

        TRY.
            wa_xml_clinic-pre_by = cl_abap_context_info=>get_user_description( ).
          CATCH cx_root.
        ENDTRY.

        SELECT FROM zvh_clinictype FIELDS value_position, text INTO TABLE @DATA(lt_clinictype).

        LOOP AT it_clinicitem_pdf INTO DATA(ls_clinic_item) WHERE opd_id = <fs_opd_pdf>-opd_bill AND refundstatus IS INITIAL.
          IF ls_clinic_item-%is_draft = if_abap_behv=>mk-off.
            wa_xml_clinic-doctor = ls_clinic_item-docname.
            wa_clinicitem-doctor = ls_clinic_item-docname.
            wa_clinicitem-amt    = ls_clinic_item-amount.

            IF ls_clinic_item-clinic_type = 'TELE'.
              READ TABLE lt_clinictype INTO DATA(ls_ct) WITH KEY value_position = '04'.
              wa_clinicitem-clinic_type = |{ ls_clinic_item-spec }({ ls_ct-text })|.
            ELSEIF ls_clinic_item-clinic_type = 'PAED'.
              READ TABLE lt_clinictype INTO ls_ct WITH KEY value_position = '05'.
              wa_clinicitem-clinic_type = |{ ls_clinic_item-spec }({ ls_ct-text })|.
            ELSE.
              wa_clinicitem-clinic_type = |{ ls_clinic_item-spec }(Special Clinic)|.
            ENDIF.

            APPEND wa_clinicitem TO it_clinicitem.
          ENDIF.
        ENDLOOP.

        MOVE-CORRESPONDING it_clinicitem TO wa_xml_clinic-clinic_item.

        CALL TRANSFORMATION ztrans_opd_bill_clinic SOURCE root = wa_xml_clinic RESULT XML lo_xml_writer.
        lv_form_name = 'ZOPD_CLINIC_BILL'.

      ENDIF.

      " =========================================================
      " 5. FETCH TEMPLATE & RENDER PDF
      " =========================================================
      TRY.
          " Construct Template URL
          DATA(lv_template_url) = |https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/{ lv_form_name }/templates/{ lv_form_name }|.

          IF ls_location = 'SILIGURI'.
            lv_template_url = |{ lv_template_url }_SILIGURI|.
          ENDIF.

          DATA(lo_dest_temp) = cl_http_destination_provider=>create_by_url( lv_template_url ).
          DATA(lo_client_temp) = cl_web_http_client_manager=>create_by_http_destination( lo_dest_temp ).

          lo_client_temp->get_http_request( )->set_header_fields( VALUE #(
            ( name = 'Authorization' value = lv_bearer_token )
            ( name = 'DataServiceVersion' value = '2.0' )
            ( name = 'Accept' value = 'application/json' )
            ( name = 'Content-Type' value = 'application/json' )
          ) ).

          " ADS Required Body for Fetching Template (as per snippet)
    lo_client_temp->get_http_request( )->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).

          DATA(lo_resp_temp) = lo_client_temp->execute( if_web_http_client=>get ).
          DATA(lv_json_temp) = lo_resp_temp->get_text( ).

          /ui2/cl_json=>deserialize(
           EXPORTING
             json        = lv_json_temp
             pretty_name = /ui2/cl_json=>pretty_mode-camel_case
           CHANGING
             data        = rs_template
         ).

          " Render PDF if we have XML and Template
          lv_xml_data = lo_xml_writer->get_output( ).

          IF lv_xml_data IS NOT INITIAL AND rs_template-xdp_template IS NOT INITIAL.
            cl_fp_ads_util=>render_pdf(
              EXPORTING
                iv_locale       = 'en_US'
                iv_xml_data     = lv_xml_data
                iv_xdp_layout   = rs_template-xdp_template
                is_options      = VALUE #( trace_level = 4 )
              IMPORTING
                ev_pdf          = lv_pdf_output
            ).
          ENDIF.

        CATCH cx_root.
          " Handle error (Log or return)
      ENDTRY.

      " =========================================================
      " 6. SAVE PDF TO DATABASE
      " =========================================================
      IF lv_pdf_output IS NOT INITIAL.
        <fs_opd_pdf>-attachment = lv_pdf_output.
        <fs_opd_pdf>-mimetype   = 'APPLICATION/PDF'.

        IF <fs_opd_pdf>-either = 'OPD SERVIC'.
          <fs_opd_pdf>-filename = |{ <fs_opd_pdf>-opd_bill }_SERVICE.PDF|.
        ELSE.
          <fs_opd_pdf>-filename = |{ <fs_opd_pdf>-opd_bill }_CLBOOKING.PDF|.
        ENDIF.

        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
          ENTITY zhims_i_opd_bill
          UPDATE FIELDS ( attachment mimetype filename )
          WITH CORRESPONDING #( it_opd_pdf )
          REPORTED DATA(report_pdf)
          FAILED DATA(failed_pdf).
      ENDIF.

    ENDLOOP.

    " --- RESULT ---
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
      ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(opd).

    result = VALUE #( FOR opds IN opd
             ( %tky   = opds-%tky
               %param = opds ) ).


  ENDMETHOD.

  METHOD __close_request.

  ENDMETHOD.

  METHOD __conv_path.

  ENDMETHOD.

  METHOD __get_request.
    ro_request = mv_client->get_http_request( ).
    ro_request->set_header_fields( VALUE #(
      ( name = 'Accept' value = 'application/json, text/plain, */*'  )
      ( name = 'Content-Type' value = 'application/json;charset=utf-8'  )
    ) ).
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

  METHOD __execute.
    TRY.
        ro_response = mv_client->execute( i_method = i_method ).
        DATA(response_body) = ro_response->get_text( ).
        DATA(response_headers) = ro_response->get_header_fields( ).
      CATCH cx_web_message_error.

      CATCH cx_web_http_client_error INTO DATA(lo_http_error).

    ENDTRY.
  ENDMETHOD.

  METHOD reder_pdf.

  ENDMETHOD.



  METHOD updatectb.

  ENDMETHOD.



  METHOD sysdate.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
   ENTITY  zhims_i_opd_bill
   ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(it_service).
    LOOP AT it_service INTO DATA(wa_service).
      SELECT SINGLE concatenated_name  FROM zhims_i_patient_reg
     WHERE customerid = @wa_service-patient_id


     INTO @DATA(lv_patname).
      IF wa_service-vdate IS INITIAL.
        TRY.
            DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
          CATCH cx_abap_context_info_error.
            "handle exception
        ENDTRY.
        GET TIME STAMP FIELD DATA(systime).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
        CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(systime_date).
        MODIFY ENTITY IN LOCAL MODE zhims_i_opd_bill
           UPDATE FIELDS ( vdate zdate ztime pat_name )
           WITH VALUE #( ( %key = wa_service-%key
                           %is_draft = wa_service-%is_draft
                           vdate = systime_date
                           zdate = systime_date
                           ztime = systime_local
*                           payername = lv_payername
                           pat_name = lv_patname
                       %control = VALUE #(
                      vdate    = if_abap_behv=>mk-on
                      zdate    = if_abap_behv=>mk-on
                      ztime    = if_abap_behv=>mk-on
*                      payername = if_abap_behv=>mk-on
                      pat_name  = if_abap_behv=>mk-on

                     ) ) ) .
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD str_to_chartab.
    DATA: lv_part    TYPE zfname,
          lv_string  TYPE string,
          lt_chartab TYPE TABLE OF zfname,
          ls_tab     TYPE  zfname,
          lt_tab     TYPE TABLE OF zfname
          .
    lv_string = im_string.

    SPLIT lv_string AT space INTO TABLE lt_chartab.
    LOOP AT lt_chartab ASSIGNING FIELD-SYMBOL(<ls_chartab>).
      CONCATENATE ls_tab <ls_chartab> INTO ls_tab SEPARATED BY space.
      IF sy-tabix MOD 4 EQ 0.
        APPEND ls_tab TO lt_tab.
        CLEAR: ls_tab.
      ENDIF.
    ENDLOOP.
    et_chartab = lt_tab.

  ENDMETHOD.

  METHOD checkrcptamount.
    DATA: report LIKE LINE OF reported-zhims_i_opd_bill.
    DATA : lv_net_amt TYPE zamount.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
     ENTITY  zhims_i_opd_bill
     ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(it_bill).
    LOOP AT it_bill INTO DATA(wa_bill).
      lv_net_amt = wa_bill-net_amount + wa_bill-refund_amount + wa_bill-cancel_amount + wa_bill-discount.
      IF lv_net_amt LT wa_bill-rcpt_amount.
        report-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = | Receipt amount is grater than Bill amount |
        ).
        APPEND report TO reported-zhims_i_opd_bill.
        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
           ENTITY zhims_i_opd_bill  UPDATE FIELDS ( due_amount )
           WITH VALUE #( (
           %key = wa_bill-%key
           %is_draft = wa_bill-%is_draft
            due_amount = 0
            %control-due_amount = if_abap_behv=>mk-on ) ).
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD checkrcptamt.

    DATA reported_patient LIKE LINE OF reported-zhims_i_opd_bill.
    DATA failed_patient LIKE LINE OF failed-zhims_i_opd_bill.
    DATA lv_amount TYPE zhims_i_opd_bill-net_amount.
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
      ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(entities).
    DATA(error_label) = CONV string( '' ).
    DATA error_name TYPE sxco_ad_object_name.
    LOOP AT entities INTO DATA(entity).
      lv_amount = entity-net_amount + entity-cancel_amount .
      IF entity-rcpt_amount GT lv_amount.


        failed_patient-%key = entity-%key.
        reported_patient-%element-rcpt_amount = if_abap_behv=>mk-on.
        error_name =  entity-rcpt_amount.

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |RCPT_AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Receipt Amount { entity-rcpt_amount } is grater than bill amount| ).
        APPEND reported_patient  TO reported-zhims_i_opd_bill.
        CLEAR: reported_patient.
        APPEND failed_patient TO failed-zhims_i_opd_bill.
        CLEAR: failed_patient.


      ENDIF.
      CLEAR lv_amount.
      lv_amount = entity-net_amount + entity-refund_amount + entity-cancel_amount + entity-discount.
      IF lv_amount LE 0 AND entity-either = 'OPD SERVIC'.


        failed_patient-%key = entity-%key.
        reported_patient-%element-rcpt_amount = if_abap_behv=>mk-on.
        error_name =  entity-rcpt_amount.

        TRY.
            error_label = xco_cp_abap_repository=>object->dtel->for( |NET_AMOUNT| )->content( )->get_heading_field_label(  )-text.
          CATCH cx_root.
            error_label = error_name.
        ENDTRY.
        reported_patient-%msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error
          text     = |Net Amount is 0| ).
        APPEND reported_patient  TO reported-zhims_i_opd_bill.
        CLEAR: reported_patient.
        APPEND failed_patient TO failed-zhims_i_opd_bill.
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
    WHERE appname = 'OPDBILL'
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
    ENDIF.

  ENDMETHOD.


  METHOD prescription.

    TYPES: BEGIN OF ty_footerrow,
             gross_amt TYPE zamount,
             net_amt   TYPE zamount,
             paid_amt  TYPE zamount,
             due_amt   TYPE zamount,
           END OF ty_footerrow.

    TYPES: BEGIN OF ty_row1,
             doctor_name TYPE c LENGTH 80,
             clini_type  TYPE c LENGTH 100,
             amount      TYPE zamount,
           END OF ty_row1.

    DATA: it_row1 TYPE STANDARD TABLE OF ty_row1,
          wa_row1 TYPE ty_row1.
    DATA: it_footerrow TYPE STANDARD TABLE OF ty_footerrow,
          wa_footerrow TYPE ty_footerrow.

    TYPES: BEGIN OF ty_xml,
             book_doc_no   TYPE zadm_id,
             pat_name      TYPE zpatient_name,
             doc_name      TYPE c LENGTH 80,
             ref_no        TYPE zref_no,
             bill_date     TYPE zvdate,
             sex           TYPE zgender,
             age           TYPE c LENGTH 40,
             pat_code      TYPE zpatient_id,
             visit_date    TYPE zvdate,
             validity_date TYPE zvdate,
             payer         TYPE c LENGTH 100,
             scheme        TYPE c LENGTH 10,
             row1          TYPE STANDARD TABLE OF ty_row1 WITH NON-UNIQUE DEFAULT KEY,
             footerrow     TYPE STANDARD TABLE OF ty_footerrow WITH NON-UNIQUE DEFAULT KEY,
           END OF ty_xml.

    DATA: pres TYPE ty_xml.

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
    DATA: rs_template TYPE ty_template_body.


    DATA: ls_cookies TYPE if_web_http_request=>cookies .
    DATA: base64encoder TYPE REF TO cl_web_http_utility.
    DATA(demo_mode) = abap_false.

    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.
    DATA temp_keys LIKE keys.
    DATA: lv_cdate TYPE datum .

    DATA: e_months TYPE i,
          e_days   TYPE i,
          e_years  TYPE i,
          e_year   TYPE string,
          e_month  TYPE string,
          e_day    TYPE string.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
     ENTITY zhims_i_opd_bill
     ALL FIELDS
     WITH CORRESPONDING #(  keys )
     RESULT DATA(it_opd_pdf).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_opd_pdf )
    RESULT DATA(it_seritem_pdf).
    SELECT FROM zvh_clinictype FIELDS value_position, value_low , text INTO TABLE @DATA(lt_clinictype).
    SORT: lt_clinictype BY value_position.
    DATA(lv_gen)  =  lt_clinictype[ 1 ]-text .
    DATA(lv_sund) =  lt_clinictype[ 2 ]-text .
    DATA(lv_spec) =  lt_clinictype[ 3 ]-text .
    DATA(lv_tele) =  lt_clinictype[ 4 ]-text .
    DATA(lv_paed) =  lt_clinictype[ 5 ]-text .
    LOOP AT it_opd_pdf ASSIGNING FIELD-SYMBOL(<fs_opd_pdf>).
      IF <fs_opd_pdf>-%is_draft = if_abap_behv=>mk-off.

        SELECT SINGLE ztitle, zfname, zmname, zlname, zage, zage_unit, zgender, zdob
          FROM zpatient_reg WHERE customerid EQ @<fs_opd_pdf>-patient_id
        INTO  ( @DATA(lv_title), @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname), @DATA(lv_age),  @DATA(lv_ageunit),  @DATA(lv_sex), @DATA(lv_dob) ).

        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg WHERE customerid =  @<fs_opd_pdf>-patient_id INTO @DATA(lv_location).

        DATA(obj_class) = NEW zdate_to_age(  ).
        lv_cdate = sys_date.
        obj_class->date_to_age( EXPORTING i_from_date = lv_dob i_to_date = lv_cdate IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).
        e_year = e_years.
        e_month = e_months.
        e_day = e_days.
        pres-book_doc_no           = <fs_opd_pdf>-opd_bill.
        CONCATENATE lv_title lv_fname lv_mname lv_lname INTO  pres-pat_name  SEPARATED BY space.
        pres-ref_no                = <fs_opd_pdf>-ref.
        pres-bill_date             = <fs_opd_pdf>-zdate.
        pres-visit_date             = <fs_opd_pdf>-zdate.
        pres-sex                   = lv_sex.
        SHIFT lv_age LEFT DELETING LEADING '0'.
        IF lv_dob IS NOT INITIAL.
          IF e_year IS NOT INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
            CONCATENATE e_year 'Year(s)' e_month 'Month(s)' e_day 'Day(s)' INTO pres-age SEPARATED BY space.
          ELSEIF e_year IS INITIAL AND e_month IS NOT INITIAL AND e_day IS NOT INITIAL.
            CONCATENATE  e_month 'Month(s)' e_day 'Day(s)' INTO pres-age SEPARATED BY space.
          ELSEIF e_year IS INITIAL AND e_month IS INITIAL AND e_day IS NOT INITIAL .
            CONCATENATE e_day 'Day(s)' INTO pres-age SEPARATED BY space.
          ENDIF.
        ELSE.
          CONCATENATE lv_age lv_ageunit INTO pres-age SEPARATED BY space.
        ENDIF.
        pres-pat_code              = <fs_opd_pdf>-patient_id.
        pres-validity_date         = <fs_opd_pdf>-vdate.
        pres-payer                 = <fs_opd_pdf>-payername.
        wa_footerrow-gross_amt     = <fs_opd_pdf>-gross_amount.
        wa_footerrow-net_amt       = <fs_opd_pdf>-net_amount      .
        wa_footerrow-paid_amt      = <fs_opd_pdf>-rcpt_amount      .
        wa_footerrow-due_amt       = <fs_opd_pdf>-due_amount      .

        APPEND wa_footerrow TO it_footerrow.
        CLEAR: wa_footerrow.
      ENDIF.
    ENDLOOP.
    IF <fs_opd_pdf>-either = 'CL BOOKING'.
      SORT it_seritem_pdf BY slno.
      LOOP AT it_seritem_pdf ASSIGNING FIELD-SYMBOL(<fs_opdser_pdf>).
        IF <fs_opdser_pdf>-%is_draft = if_abap_behv=>mk-off.
          pres-doc_name = <fs_opdser_pdf>-docname.
          wa_row1-doctor_name = <fs_opdser_pdf>-docname.
          IF <fs_opdser_pdf>-clinic_type IS INITIAL.
            CONCATENATE <fs_opdser_pdf>-spec '(Special Clinic)' INTO wa_row1-clini_type.
          ELSE.
            CONCATENATE <fs_opdser_pdf>-spec '(' <fs_opdser_pdf>-clinic_type ')' INTO wa_row1-clini_type.
          ENDIF.
          wa_row1-amount        = <fs_opdser_pdf>-amount     .
          IF <fs_opdser_pdf>-clinic_type = 'TELE'.
            CONCATENATE <fs_opdser_pdf>-spec  '(' lv_tele ')' INTO wa_row1-clini_type.
          ELSEIF <fs_opdser_pdf>-clinic_type = 'PAED'.
            CONCATENATE <fs_opdser_pdf>-spec  '(' lv_paed ')' INTO wa_row1-clini_type.
          ELSE.
            CONCATENATE <fs_opdser_pdf>-spec '(Special Clinic)' INTO wa_row1-clini_type.
          ENDIF.

          APPEND wa_row1 TO it_row1.
          CLEAR wa_row1.
        ENDIF.
      ENDLOOP.


      MOVE-CORRESPONDING it_row1 TO pres-row1.
      MOVE-CORRESPONDING it_footerrow TO pres-footerrow.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION zopd_prescription SOURCE root = pres  RESULT XML lo_xml_conv2.

      DATA(ls_output_pres) = lo_xml_conv2->get_output(  ).


      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination_pres) =
       cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

          DATA(lo_web_http_client_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_pres ) .

          "adding headers
          DATA(lo_web_http_request_pres) = lo_web_http_client_pres->get_http_request( ).
          lo_web_http_request_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = 'basic' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
          lo_web_http_client_pres->get_http_request( )->set_authorization_basic( i_username = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
          i_password = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).


          DATA(http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>post ).  "--> works
          DATA(http_status_code_pres) = http_response_pres->get_status( ).
          DATA(x_csrf_token_pres) =  http_response_pres->get_header_field( 'x-csrf-token' ).


          DATA(cookies_pres) = http_response_pres->get_cookies(  ).
          DATA(http_response_body_pres) =  http_response_pres->get_text( ).

          http_header_fields = VALUE #( ( name = if_web_http_header=>accept value = |application/json| )
                                ( name = 'x-csrf-token' value =  x_csrf_token_pres )
                                ).
          LOOP AT cookies_pres ASSIGNING FIELD-SYMBOL(<fs_cookies_pres>).
            lo_web_http_client_pres->get_http_request(  )->set_cookie( i_name = <fs_cookies_pres>-name i_path = <fs_cookies_pres>-path i_value = <fs_cookies_pres>-value
                                                        i_domain = <fs_cookies_pres>-domain i_expires = <fs_cookies_pres>-expires i_secure = <fs_cookies_pres>-secure ).
          ENDLOOP.
          lo_web_http_client_pres->get_http_request( )->set_header_fields( http_header_fields ).

          "set request method and execute request
          DATA(lo_web_http_response_pres) = lo_web_http_client_pres->execute( if_web_http_client=>get ).
          DATA(bearer_pres) = lo_web_http_response_pres->get_header_field( 'access_token' ).
          DATA(lv_response_pres) = lo_web_http_response_pres->get_text( ).
          DATA(lv_header_ipd) = lo_web_http_response_pres->get_header_field( i_name = 'access_token' ).

        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      SPLIT lv_response_pres AT ',' INTO TABLE DATA(itab_pres).

      LOOP AT itab_pres INTO DATA(ls_tab_pres).

        IF sy-tabix EQ 1.
          SHIFT ls_tab_pres BY 17 PLACES LEFT.     "Deleting {"access_token":"
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.
**********************************************************************
*                           Call Adobe Form
**********************************************************************

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRESCRIPTION' ).

          "create HTTP client by destination
          DATA(lo_web_http_client2_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination2_pres ) .

          "adding headers
          DATA(lo_web_http_request2_pres) = lo_web_http_client2_pres->get_http_request( ).
          lo_web_http_request2_pres->set_header_fields( VALUE #(
          (  name = if_web_http_header=>authorization value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = if_web_http_header=>accept value = 'application/json' )
           ) ).

          "set request method and execute request
          DATA(lo_web_http_response2_pres) = lo_web_http_client2_pres->execute( if_web_http_client=>get ).
          DATA(lv_response2_pres) = lo_web_http_response2_pres->get_text( ).


          DATA lr_data_pres TYPE REF TO data.
          lr_data_pres = /ui2/cl_json=>generate(
            json        = lv_response2_pres
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_pres IS BOUND.
            ASSIGN lr_data_pres->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
              CHANGING
                cr_abap_data  = rs_form
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.


      TRY.
          IF lv_location = 'KOLKATA'.
            "create http destination by url; API endpoint for API sandbox
            DATA(lo_http_destination3_pres) =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRESCRIPTION/templates/ZOPD_PRESCRIPTION' ).
          ELSEIF lv_location = 'SILIGURI'.
            lo_http_destination3_pres =
cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZOPD_PRESCRIPTION/templates/ZOPD_PRESCRIPTION_SILIGURI' ).
          ENDIF.
          "create HTTP client by destination
          DATA(lo_web_http_client3_pres) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination3_pres ) .

          "adding headers
          DATA(lo_web_http_request3_pres) = lo_web_http_client3_pres->get_http_request( ).
          lo_web_http_request3_pres->set_header_fields( VALUE #(
          (  name = 'Authorization' value = bearer_token_pres )
          (  name = 'TPUSER' value = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
          (  name = 'TPPASSWORD' value = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
          (  name = 'DataServiceVersion' value = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'Content-Type' value = 'application/json' )
           ) ).

          TRY.
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' )
.
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.

      DATA lr_data4 TYPE REF TO data.
      lr_data4 = /ui2/cl_json=>generate(
        json        = lv_response3_pres
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
          EXPORTING
            ir_input_data = <data4>
          CHANGING
            cr_abap_data  = rs_template
        ).
      ENDIF.
**********************************************************************
      TRY.
          cl_fp_ads_util=>render_pdf(
            EXPORTING
              iv_locale       = 'en_US'
*             iv_pq_name      = 'PRINT_QUEUE'
              iv_xml_data     = ls_output_pres
              iv_xdp_layout   = rs_template-xdp_template
              is_options      = VALUE #(
                trace_level = 4 "Use 0 in production environment
              )
            IMPORTING
              ev_trace_string = DATA(lv_trace)
              ev_pdf          = DATA(lv_pdf)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_opd_pdf>-pres_attachment = lv_pdf.
      <fs_opd_pdf>-pres_mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Prescription' <fs_opd_pdf>-opd_bill  '.PDF' INTO <fs_opd_pdf>-pres_filename.



      MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
      UPDATE FIELDS ( pres_attachment pres_mimetype pres_filename  )
      WITH CORRESPONDING #( it_opd_pdf )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).
    ELSE.

    ENDIF.
  ENDMETHOD.

  METHOD path_lab_api.
*
*    TYPES: BEGIN OF ty_path_lab,
*             pcode            TYPE c LENGTH 10,
*             title            TYPE c LENGTH 10,
*             fname            TYPE c LENGTH 50,
*             mname            TYPE c LENGTH 50,
*             lname            TYPE c LENGTH 50,
*             gender           TYPE c LENGTH 1,
*             dateofbirth      TYPE c LENGTH 8,
*             age              TYPE c LENGTH 4,
*             age_unit         TYPE c LENGTH 10,
*             mobile_no        TYPE c LENGTH 10,
*             emailid          TYPE c LENGTH 100,
*             address          TYPE c LENGTH 255,
*             admissiondate    TYPE c LENGTH 8,
*             dischargedate    TYPE c LENGTH 8,
*             ipdopdno         TYPE zadm_id,
*             bedno            TYPE zalloc_bed,
*             underdoctor      TYPE c LENGTH 100,
*             casehistory      TYPE c LENGTH 200,
*             keyperson1name   TYPE c LENGTH 60,
*             keyperson1mobile TYPE c LENGTH 10,
*             keyperson2name   TYPE c LENGTH 60,
*             keyperson2mobile TYPE c LENGTH 10,
*             guardianname     TYPE c LENGTH 60,
*             guardianmobile   TYPE c LENGTH 10,
*             patienttype      TYPE c LENGTH 50,
*             corporatename    TYPE c LENGTH 100,
*             plant            TYPE c LENGTH 10,
*           END OF ty_path_lab.
*
*    TYPES: BEGIN OF ty_final,
*             limsauthkey TYPE c LENGTH 13,
*             data        TYPE ty_path_lab,
*           END OF ty_final.
*
*    DATA: wa_final TYPE ty_final.
*    DATA: wa_path_lab TYPE ty_path_lab.
*
*    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*      ENTITY zhims_i_opd_bill ALL FIELDS
*      WITH CORRESPONDING #( keys )
*      RESULT DATA(it_final_lab).
*    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*      ENTITY zhims_i_opd_bill BY \_child1
*      ALL FIELDS
*      WITH CORRESPONDING #( it_final_lab )
*      RESULT DATA(it_seritem_pdf).
*    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_path_lab>).
*
*      SELECT SINGLE *
*                     FROM zpatient_reg
*        WHERE customerid EQ @<fs_path_lab>-patient_id INTO @DATA(wa_pat_reg).
*
*
*      CONCATENATE wa_pat_reg-zstr_adr wa_pat_reg-zlocality wa_pat_reg-zps wa_pat_reg-zcity wa_pat_reg-zpin_code INTO wa_path_lab-address SEPARATED BY space.
*
*
*      IF wa_pat_reg-zgender = 'MALE'.
*        wa_path_lab-gender = 'M'.
*      ELSEIF wa_pat_reg-zgender = 'FEMALE'.
*        wa_path_lab-gender = 'F'.
*      ENDIF.
*
*      SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
*
*      wa_path_lab-pcode             = <fs_path_lab>-patient_id.
*      wa_path_lab-title             = wa_pat_reg-ztitle.
*      wa_path_lab-fname             = wa_pat_reg-zfname.
*      wa_path_lab-mname             = wa_pat_reg-zmname.
*      wa_path_lab-lname             = wa_pat_reg-zlname.
*      wa_path_lab-dateofbirth       = wa_pat_reg-zdob.
*      wa_path_lab-age               = wa_pat_reg-zage.
*      wa_path_lab-age_unit          = wa_pat_reg-zage_unit.
*      wa_path_lab-mobile_no         = wa_pat_reg-zmob.
*      wa_path_lab-emailid           = wa_pat_reg-zemail.
*      wa_path_lab-admissiondate     = ''.
*      wa_path_lab-dischargedate     = ''.
*      wa_path_lab-ipdopdno          = <fs_path_lab>-opd_bill.
*      wa_path_lab-bedno             = ''.
*      wa_path_lab-underdoctor       = ''.
*      wa_path_lab-casehistory       = ''.
*      wa_path_lab-keyperson1name    = ''.
*      wa_path_lab-keyperson1mobile  = ''.
*      wa_path_lab-keyperson2name    = ''.
*      wa_path_lab-keyperson2mobile  = ''.
*      wa_path_lab-guardianname      = ''.
*      wa_path_lab-guardianmobile    = ''.
*      wa_path_lab-patienttype       = ''.
*      wa_path_lab-corporatename     = ''.
*      wa_path_lab-plant             = 'KL01'.
*
*
*    ENDLOOP.
*
*
*    wa_final-limsauthkey = 'HMSAh!Q1s74e'.
*    MOVE-CORRESPONDING wa_path_lab TO wa_final-data.
*
*    DATA lr_data_rcpt TYPE REF TO data.
*    DATA: iv_xstring  TYPE xstring .
*    DATA(ld_json) = /ui2/cl_json=>serialize( data = wa_final ).
*    ld_json = /ui2/cl_json=>serialize( data          = wa_final
**                      pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                   format_output = abap_true ).
*
*    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
*    http_header_fields = VALUE #(
*                                  ( name = if_web_http_header=>content_type value =  |application/json|  ) ).
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(lo_http_destination) =
*          cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/PatientRegistration' ).
*
*        "create HTTP client by destination
*        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .
*        lo_web_http_client->get_http_request( )->set_header_fields( http_header_fields ).
*        lo_web_http_client->get_http_request( )->set_text( i_text = ld_json ).
*        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
*        DATA(response)  =  lo_web_http_client->get_http_request( )->get_text( ).
*
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
*    ENDTRY.
*
****************************Service*******************************************
*    TYPES: BEGIN OF ty_billdata,
*             pcode           TYPE c LENGTH 10,
*             ipdopdno        TYPE zadm_id,
*             requisitionno   TYPE c LENGTH 10,
*             requisitiondate TYPE c LENGTH 8,
*             servicecode     TYPE c LENGTH 18,
*             servicename     TYPE c LENGTH 100,
*             servicecharge   TYPE zamount,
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
**    ***********************************************************
*    DATA: ls_api_log TYPE zspr_api_log. "API Log Table update  26.11.2025
*
**    ***********************************************************
*
*    DATA: it_billdata TYPE STANDARD TABLE OF ty_billdata,
*          wa_billdata TYPE ty_billdata.
*
*    DATA: wa_finaldata TYPE ty_finaldata.
*
*    LOOP AT it_seritem_pdf ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE ser_pack IS NOT INITIAL.
*
*      wa_billdata-pcode = <fs_path_lab>-patient_id.
*      wa_billdata-ipdopdno = <fs_item>-opd_id.
*      wa_billdata-requisitionno = <fs_item>-opd_id.
*      wa_billdata-requisitiondate = <fs_item>-book_dt.
*      wa_billdata-servicecode = <fs_item>-sermatnr.
*      wa_billdata-servicename = <fs_item>-ser_pack.
*      wa_billdata-servicecharge = <fs_item>-amount.
*      wa_billdata-remarks = <fs_item>-remarks.
*      IF <fs_path_lab>-int_doctor IS NOT INITIAL.
*        wa_billdata-doctorname = <fs_path_lab>-int_doctor.
*      ELSEIF <fs_path_lab>-ext_doctor IS NOT INITIAL.
*        wa_billdata-doctorname = <fs_path_lab>-ext_doctor.
*      ENDIF.
*      wa_billdata-plant = 'KL01'.
*
*      APPEND wa_billdata TO it_billdata.
*      CLEAR: wa_billdata.
*
**    *********************************************************** "API Log Table update  26.11.2025
*      IF it_billdata IS NOT INITIAL.
*
*        DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
*        DATA(sys_time) = cl_abap_context_info=>get_system_time( ).
*        GET TIME STAMP FIELD DATA(lv_timestamp_utc).
*        CONVERT TIME STAMP lv_timestamp_utc
*              TIME ZONE 'INDIA'
*              INTO DATE sys_date
*                   TIME sys_time.
*
*        ls_api_log-client         = '100'.
*        ls_api_log-adm_id         = <fs_item>-opd_id.
*        ls_api_log-patientid      = <fs_path_lab>-patient_id.
*        ls_api_log-sprno          = <fs_item>-opd_id.
*        ls_api_log-zdate          = <fs_item>-book_dt.
*        ls_api_log-ztime          = sys_time.
*        ls_api_log-system_date    = sys_date.
*        ls_api_log-system_time    = sys_time.
*
*      ENDIF.
**    ***********************************************************
*
*    ENDLOOP.
*
*
*    wa_finaldata-limsauthkey = 'HMSAh!Q1s74e'.
*    MOVE-CORRESPONDING it_billdata TO wa_finaldata-data.
*
** ////////////////////////////////////////////////////////////// Add on 08.12.2025
*    DATA(lv_system) = sy-sysid.
*    DATA: lv_url TYPE string.
*    DATA:http_response_api     TYPE REF TO if_web_http_response.
*
*    lv_url = 'http://115.243.59.41:8080/api/BillData '.
*    ls_api_log-url = lv_url.
*
** //////////////////////////////////////////////////////////////
*
*    DATA(ld_billdata) = /ui2/cl_json=>serialize( data = wa_finaldata ).
*    ld_billdata = /ui2/cl_json=>serialize( data          = wa_finaldata
*
*                   format_output = abap_true ).
*    IF ld_billdata IS NOT INITIAL. "08.12.2025
*      ls_api_log-json           = ld_billdata.
*    ENDIF.
*    DATA http_header_fields2  TYPE if_web_http_request=>name_value_pairs  .
*    http_header_fields2 = VALUE #(
*                                  ( name = if_web_http_header=>content_type value =  |application/json|  ) ).
*
*    TRY.
*        DATA(lo_http_destination_api) =
*          cl_http_destination_provider=>create_by_url( lv_url ).
**        DATA(lo_http_destination_api) =
**          cl_http_destination_provider=>create_by_url( 'http://115.243.59.41:8080/api/BillData ' ).
*
*        DATA(lo_web_http_client_api) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ) .
*
*
*        lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).
*
*        lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).
*
*        http_response_api = lo_web_http_client_api->execute( if_web_http_client=>post ).
*        DATA(response_api)  =  lo_web_http_client_api->get_http_request( )->get_text( ).
*        DATA(lv_status) = http_response_api->get_status(  ).
**        //*************************************************************
*        IF response_api IS NOT INITIAL AND lv_status-code = '200'.
*          ls_api_log-flag = 'X'.
*        ELSE.
*          ls_api_log-flag = ''.
*        ENDIF.
**           //***********************************************************
*      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).
*
*    ENDTRY.
*
**    **************************************************************** 26.11.2025
*    IF response_api IS NOT INITIAL AND ls_api_log IS NOT INITIAL.
*
*      MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*        ENTITY zhims_i_opd_bill
*        CREATE BY \_lab
*        AUTO FILL CID
*       FIELDS ( patientid admid sprno zdate ztime url json flag systemdate systemtime )
*       WITH VALUE #(
*        FOR ls_c IN it_final_lab
*           ( %is_draft = ls_c-%is_draft
*            %key      = ls_c-%key
*" parent key
*             %target   = VALUE #(
*               ( %is_draft = ls_c-%is_draft
*                          %key-admid = ls_c-%key-payer
*                          %key-patientid = ls_c-%key-payeruhid
*                          %key-sprno = ls_c-%key-opd_bill
**                           Patientid   = ls_api_log-patientid
**                           AdmId       = ls_api_log-adm_id
**                           Sprno       = ls_api_log-sprno
*                           zdate       = ls_api_log-zdate
*                           ztime       = ls_api_log-ztime
*                           url         = ls_api_log-url
*                           json        = ls_api_log-json
*                           flag        = ls_api_log-flag
*                           systemdate  = ls_api_log-system_date
*                           systemtime  = ls_api_log-system_time
*                 %control = VALUE #(
*                           patientid  = if_abap_behv=>mk-on
*                           admid        = if_abap_behv=>mk-on
*                           sprno        = if_abap_behv=>mk-on
*                           zdate        = if_abap_behv=>mk-on
*                           ztime        = if_abap_behv=>mk-on
*
*                           url          = if_abap_behv=>mk-on
*                           json         = if_abap_behv=>mk-on
*                           flag         = if_abap_behv=>mk-on
*                           systemdate   = if_abap_behv=>mk-on
*                           systemtime   = if_abap_behv=>mk-on
*                 )
*               )
*             )
*           )
*       )
*           REPORTED DATA(it_reported)
*           FAILED DATA(it_failed)
*           MAPPED DATA(it_mapped).
*    ENDIF.
*
**    ****************************************************************
*
*
***********************************************************************

  ENDMETHOD.

  METHOD refcancelnetamt.
    TYPES: BEGIN OF ty_total,
             netprice  TYPE zhims_i_opd_bill-net_amount,
             discprice TYPE zhims_i_opd_bill-discount,
             cancel    TYPE zhims_i_opd_bill-refund_amount,
             receipt   TYPE zhims_i_opd_bill-due_amount,
             cuky      TYPE zhims_i_opd_bill-cuky_field,
           END OF ty_total.
    DATA: lt_total TYPE TABLE OF ty_total .

    DATA: lv_netprice       TYPE zhims_i_opd_bill-net_amount,
          lv_discprice      TYPE zhims_i_opd_bill-gross_amount,
          lv_grossprice     TYPE zhims_i_opd_bill-gross_amount,
          lv_cancel         TYPE zhims_i_opd_bill-refund_amount,
          lv_netprice_child TYPE zhims_i_opd_bill-net_amount,
          lv_cancel_child   TYPE zhims_i_opd_bill-refund_amount,
          lv_cuky           TYPE zhims_i_opd_bill-cuky_field.
    DATA : failed_error   LIKE LINE OF failed-zhims_i_opd_bill.

    DATA temp_keys LIKE keys.
    IF keys[ 1 ]-payer IS INITIAL AND keys[ 1 ]-payeruhid IS INITIAL.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = keys[ 1 ]-%is_draft opd_bill = keys[ 1 ]-opd_bill payer = keys[ 2 ]-payer payeruhid = keys[ 3 ]-payeruhid  ) ).
    ELSE.
      temp_keys = VALUE #( ( %cid_ref = keys[ 1 ]-%cid_ref %is_draft = if_abap_behv=>mk-on opd_bill = keys[ 1 ]-opd_bill payer = keys[ 1 ]-payer payeruhid = keys[ 1 ]-payeruhid  ) ).
    ENDIF.

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill
    ALL FIELDS
    WITH CORRESPONDING #(  temp_keys )
    RESULT DATA(it_bills).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child1
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_service).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_child
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_clinic).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
    ENTITY zhims_i_opd_bill BY \_rcpt
    ALL FIELDS
    WITH CORRESPONDING #( it_bills )
    RESULT DATA(it_rcpt).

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


    CLEAR : lt_total.

    LOOP AT it_bills ASSIGNING FIELD-SYMBOL(<wa_bills>).
*
      LOOP AT it_service ASSIGNING FIELD-SYMBOL(<wa_service>)
                                 USING KEY entity
                                 WHERE opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid

                                .
        DATA :   lv_disc_service TYPE zhims_i_opd_bill-gross_amount.

        IF <wa_service>-refundstatus NE 'CANCEL'.
          lv_netprice_child = <wa_service>-amount.
          lv_disc_service  =  (  <wa_service>-charge * <wa_service>-quanty  ) * ( <wa_service>-disc / 100 ) .
        ELSEIF <wa_service>-refundstatus = 'CANCEL'.
          lv_cancel_child = <wa_service>-amount.

        ENDIF.

        APPEND VALUE #(   netprice = lv_netprice_child discprice = lv_disc_service cuky = <wa_service>-cuky_field cancel = lv_cancel_child )
        TO lt_total.
        CLEAR : lv_netprice_child, lv_cancel_child.
      ENDLOOP.

      LOOP AT it_clinic ASSIGNING FIELD-SYMBOL(<wa_clinic>)
                                 USING KEY entity
                                 WHERE  opd_id = <wa_bills>-opd_bill
                                 AND payer = <wa_bills>-payer
                                 AND payeruhid = <wa_bills>-payeruhid
                                 .
        DATA :   lv_disc_clinic TYPE zhims_i_opd_bill-gross_amount.

        IF <wa_clinic>-refundstatus NE 'CANCEL'.
          lv_netprice_child = <wa_clinic>-amount.
          lv_disc_clinic  =  (  <wa_clinic>-doctor_pymt * 1  ) * ( <wa_clinic>-disc / 100 ) .
        ELSEIF <wa_clinic>-refundstatus = 'CANCEL'.
          lv_cancel_child = <wa_clinic>-amount.

        ENDIF.
        APPEND VALUE #(   netprice = lv_netprice_child discprice = lv_disc_clinic cuky = <wa_clinic>-cuky_field cancel = lv_cancel_child )
        TO lt_total.
        CLEAR : lv_netprice_child, lv_cancel_child.
      ENDLOOP.
      LOOP AT it_rcpt ASSIGNING FIELD-SYMBOL(<wa_item>)
                                       USING KEY entity
                                       WHERE opd_bill = <wa_bills>-opd_bill
                                       AND payer = <wa_bills>-payer
                                       AND payeruhid = <wa_bills>-payeruhid.


        APPEND VALUE #( receipt =  <wa_item>-opdamount  )
        TO lt_total.
      ENDLOOP.
      DATA : lv_rcpt TYPE zhims_i_opd_bill-due_amount.
      LOOP AT lt_total ASSIGNING FIELD-SYMBOL(<ls_total>).

        lv_netprice  += <ls_total>-netprice.
        lv_discprice += <ls_total>-discprice.
        lv_cancel += <ls_total>-cancel.
        lv_rcpt += <ls_total>-receipt.
        <wa_bills>-cuky_field = 'INR'.

      ENDLOOP.
      IF lv_rcpt IS INITIAL.
        DATA :   lv_hdr_disamt TYPE zhims_i_opd_bill-gross_amount.

        <wa_bills>-net_amount  = lv_netprice.
        <wa_bills>-cancel_amount = lv_cancel.
        <wa_bills>-discount = lv_discprice + lv_hdr_disamt.
        <wa_bills>-amount = <wa_bills>-net_amount.
        <wa_bills>-due_amount = ( <wa_bills>-net_amount + <wa_bills>-cancel_amount  ) - lv_rcpt.
        <wa_bills>-rcpt_amount = lv_rcpt.
        <wa_bills>-refunddate = valid_date.
        <wa_bills>-refundedby = username.

        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhims_i_opd_bill
        UPDATE FIELDS ( net_amount amount cancel_amount discount gross_amount cuky_field due_amount rcpt_amount refundedby
       )
        WITH CORRESPONDING #( it_bills ).
        CLEAR : lv_netprice, lv_discprice, lv_cancel.
      ELSEIF lv_rcpt IS NOT INITIAL AND <wa_bills>-refund_amount IS NOT INITIAL.
        <wa_bills>-net_amount  = lv_netprice.
        <wa_bills>-cancel_amount = lv_cancel.
        <wa_bills>-discount = lv_discprice + lv_hdr_disamt.
        <wa_bills>-amount = <wa_bills>-net_amount.
        <wa_bills>-due_amount = <wa_bills>-net_amount - lv_rcpt.
        <wa_bills>-rcpt_amount = lv_rcpt.
        <wa_bills>-refunddate = valid_date.
        <wa_bills>-refundedby = username.

        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhims_i_opd_bill
        UPDATE FIELDS ( net_amount amount cancel_amount discount gross_amount cuky_field due_amount rcpt_amount refundedby
       )
        WITH CORRESPONDING #( it_bills ).
        CLEAR : lv_netprice, lv_discprice, lv_cancel.
      ELSEIF lv_rcpt IS NOT INITIAL AND <wa_bills>-refund_amount IS INITIAL.
        failed_error-%key = <wa_bills>-%key.
        APPEND failed_error TO failed-zhims_i_opd_bill.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.


  METHOD precheck_cba_child1.
  ENDMETHOD.


  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD opd_bill_id.
  ENDMETHOD.

  METHOD map_messages.

  ENDMETHOD.

  METHOD generate_opdbillno.
    SELECT SINGLE MAX( opd_bill_no ) FROM zopd_bill  INTO @DATA(max_opd_bill).
    SELECT SINGLE MAX( opd_bill ) FROM zopd_bill INTO @DATA(max_opd_bill_dt).
    DATA(id_max) = CONV i( max_opd_bill+2(8) ).
    DATA(id_max1) = CONV i( max_opd_bill_dt+2(8) ).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
       ENTITY zhims_i_opd_bill
         ALL FIELDS
         WITH CORRESPONDING #( keys )
         RESULT DATA(entities).
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).

*      IF id_max IS INITIAL AND id_max1 IS INITIAL.
*        id_max = c_min.
*      ELSEIF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
*        id_max =  id_max1 + 1.
*      ELSE.
*        " Both are not initial


      IF id_max IS INITIAL AND id_max1 IS NOT INITIAL.
        id_max = id_max1.
        id_max += 1.
      ELSE.
        SELECT SINGLE MAX( opd_bill ) FROM zopd_bill INTO @max_opd_bill.
        CLEAR id_max.
        id_max = CONV i( max_opd_bill+2(8) ).
        id_max += 1.
      ENDIF.
      <entity>-opd_bill_no = |{ c_code }|  && |{ id_max }| .

      SELECT SINGLE * FROM zopd_bill WHERE opd_bill_no = @<entity>-opd_bill_no
      INTO @DATA(exist_opd).

      IF exist_opd IS INITIAL.

*      ENDIF.
        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
     ENTITY zhims_i_opd_bill
     UPDATE FIELDS ( opd_bill_no )
    WITH VALUE #( ( %key = <entity>-%key
                          %is_draft = <entity>-%is_draft
                         opd_bill_no = <entity>-opd_bill_no
                         %control = VALUE #(
                         opd_bill_no    = if_abap_behv=>mk-on
                    ) ) ) .
      ELSE.

        DATA(id_exist) = CONV i( exist_opd-opd_bill_no+2(8) ).
        id_exist += 1.
        <entity>-opd_bill_no = |{ c_code }|  && |{ id_exist }| .
        MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
       ENTITY zhims_i_opd_bill
       UPDATE FIELDS ( opd_bill_no )
      WITH VALUE #( ( %key = <entity>-%key
                            %is_draft = <entity>-%is_draft
                           opd_bill_no = <entity>-opd_bill_no
                           %control = VALUE #(
                           opd_bill_no    = if_abap_behv=>mk-on
                      ) ) ) .

      ENDIF.

    ENDLOOP.
  ENDMETHOD.

  METHOD refundmode.
  ENDMETHOD.

  METHOD pathlabapi.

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

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill ALL FIELDS
      WITH CORRESPONDING #( keys )
      RESULT DATA(it_final_lab).
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill BY \_child1
      ALL FIELDS
      WITH CORRESPONDING #( it_final_lab )
      RESULT DATA(it_seritem_pdf).
    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_path_lab>).

      SELECT SINGLE *
                     FROM zpatient_reg
        WHERE customerid EQ @<fs_path_lab>-patient_id INTO @DATA(wa_pat_reg).


      CONCATENATE wa_pat_reg-zstr_adr wa_pat_reg-zlocality wa_pat_reg-zps wa_pat_reg-zcity wa_pat_reg-zpin_code INTO wa_path_lab-address SEPARATED BY space.


      IF wa_pat_reg-zgender = 'MALE'.
        wa_path_lab-gender = 'M'.
      ELSEIF wa_pat_reg-zgender = 'FEMALE'.
        wa_path_lab-gender = 'F'.
      ENDIF.

      SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.

      wa_path_lab-pcode             = <fs_path_lab>-patient_id.
      wa_path_lab-title             = wa_pat_reg-ztitle.
      wa_path_lab-fname             = wa_pat_reg-zfname.
      wa_path_lab-mname             = wa_pat_reg-zmname.
      wa_path_lab-lname             = wa_pat_reg-zlname.
      wa_path_lab-dateofbirth       = wa_pat_reg-zdob.
      wa_path_lab-age               = wa_pat_reg-zage.
      wa_path_lab-age_unit          = wa_pat_reg-zage_unit.
      wa_path_lab-mobile_no         = wa_pat_reg-zmob.
      wa_path_lab-emailid           = wa_pat_reg-zemail.
*      wa_path_lab-admissiondate     = ''.
*      wa_path_lab-dischargedate     = ''.
      wa_path_lab-ipdopdno          = <fs_path_lab>-opd_bill.
      wa_path_lab-bedno             = ''.
      wa_path_lab-underdoctor       = ''.
      wa_path_lab-casehistory       = ''.
      wa_path_lab-keyperson1name    = ''.
      wa_path_lab-keyperson1mobile  = ''.
      wa_path_lab-keyperson2name    = ''.
      wa_path_lab-keyperson2mobile  = ''.
      wa_path_lab-guardianname      = ''.
      wa_path_lab-guardianmobile    = ''.
      wa_path_lab-patienttype       = ''.
      wa_path_lab-corporatename     = ''.
      wa_path_lab-plant             = 'KL01'.


    ENDLOOP.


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
        lo_web_http_client->get_http_request( )->set_text( i_text = ld_json ).
        DATA(http_response) = lo_web_http_client->execute( if_web_http_client=>post ).
        DATA(response)  =  lo_web_http_client->get_http_request( )->get_text( ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error).
    ENDTRY.

***************************Service*******************************************
    TYPES: BEGIN OF ty_billdata,
             pcode           TYPE c LENGTH 10,
             ipdopdno        TYPE zadm_id,
             requisitionno   TYPE c LENGTH 10,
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

*    ***********************************************************
    DATA: ls_api_log TYPE zspr_api_log. "API Log Table update  26.11.2025

*    ***********************************************************

    DATA: it_billdata TYPE STANDARD TABLE OF ty_billdata,
          wa_billdata TYPE ty_billdata.

    DATA: wa_finaldata TYPE ty_finaldata.

    " Loop through Headers
    LOOP AT it_final_lab ASSIGNING FIELD-SYMBOL(<fs_opd_header>).

      CLEAR: it_billdata, wa_finaldata.

      " 1. Check if already successfully sent (To prevent re-triggering logic if button wasn't disabled yet)
      READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
        ENTITY zhims_i_opd_bill BY \_lab
        ALL FIELDS WITH VALUE #( ( %tky = <fs_opd_header>-%tky ) )
        RESULT DATA(lt_existing_logs).

      LOOP AT lt_existing_logs INTO DATA(ls_existing_log) WHERE flag = 'X'.
        " Already sent successfully
        APPEND VALUE #( %tky = <fs_opd_header>-%tky ) TO failed-zhims_i_opd_bill.
        APPEND VALUE #(
          %tky = <fs_opd_header>-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-warning
                   text     = 'Data already sent successfully.'
                 )
        ) TO reported-zhims_i_opd_bill.
        RETURN.
      ENDLOOP.

      " ... (Continue with existing Child Item Collection Logic) ...
      LOOP AT it_seritem_pdf ASSIGNING FIELD-SYMBOL(<fs_item>) WHERE refundstatus IS INITIAL.

        IF <fs_item>-sermatnr IS INITIAL.
          APPEND VALUE #( %tky = <fs_item>-%tky ) TO failed-zhim_i_services.
          APPEND VALUE #(
            %tky = <fs_item>-%tky
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = 'Validation Error: Service Code is missing.'
                   )
          ) TO reported-zhim_i_services.
          CONTINUE.
        ENDIF.

        wa_billdata-pcode           = <fs_opd_header>-patient_id.
        wa_billdata-ipdopdno        = <fs_item>-opd_id.
        wa_billdata-requisitionno   = <fs_item>-opd_id.
        wa_billdata-requisitiondate = <fs_item>-book_dt.
        wa_billdata-servicecode     = <fs_item>-sermatnr.
        wa_billdata-servicename     = <fs_item>-ser_pack.
        wa_billdata-servicecharge   = <fs_item>-amount.
        wa_billdata-remarks         = <fs_item>-remarks.

        IF <fs_opd_header>-int_doctor IS NOT INITIAL.
          wa_billdata-doctorname = <fs_opd_header>-int_doctor.
        ELSEIF <fs_opd_header>-ext_doctor IS NOT INITIAL.
          wa_billdata-doctorname = <fs_opd_header>-ext_doctor.
        ENDIF.
        wa_billdata-plant = 'KL01'.

        APPEND wa_billdata TO it_billdata.
        CLEAR: wa_billdata.
      ENDLOOP.

      " Only proceed if we have valid items
      IF it_billdata IS NOT INITIAL.

        wa_finaldata-limsauthkey = 'HMSAh!Q1s74e'.
        MOVE-CORRESPONDING it_billdata TO wa_finaldata-data.

        DATA(ld_billdata) = /ui2/cl_json=>serialize( data = wa_finaldata format_output = abap_true ).

        " ... (Prepare API Log Variables - sys_date, user_id etc.) ...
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
        ls_api_log-adm_id         = <fs_opd_header>-opd_bill.
        ls_api_log-patientid      = <fs_opd_header>-patient_id.
        ls_api_log-sprno          = <fs_opd_header>-opd_bill.
        ls_api_log-zdate          = sys_date.
        ls_api_log-ztime          = sys_time.
        ls_api_log-system_date    = sys_date.
        ls_api_log-system_time    = sys_time.
        ls_api_log-json           = ld_billdata.
        ls_api_log-zcreatedby     = lv_userid.
*        ls_api_log-user_name      = lv_username.

        DATA lv_url TYPE string.
        lv_url = 'http://115.243.59.41:8080/api/BillData '.
        ls_api_log-url = lv_url.
        DATA(http_header_fields2) = VALUE if_web_http_request=>name_value_pairs( ( name = if_web_http_header=>content_type value = |application/json| ) ).

        TRY.
            DATA(lo_http_destination_api) = cl_http_destination_provider=>create_by_url( lv_url ).
            DATA(lo_web_http_client_api)  = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination_api ).

            lo_web_http_client_api->get_http_request( )->set_header_fields( http_header_fields2 ).
            lo_web_http_client_api->get_http_request( )->set_text( i_text = ld_billdata ).

            DATA(http_response_api) = lo_web_http_client_api->execute( if_web_http_client=>post ).
            DATA(lv_status)         = http_response_api->get_status( ).
            DATA(response_api)      = lo_web_http_client_api->get_http_request( )->get_text( ).

            ls_api_log-statuscode   = lv_status-code.
            ls_api_log-responsetext = response_api.

            " --- Success / Error Logic ---
            IF response_api IS INITIAL AND lv_status-code EQ '200'.
              " ERROR: Empty Response
              ls_api_log-flag = ''.
              APPEND VALUE #( %tky = <fs_opd_header>-%tky ) TO failed-zhims_i_opd_bill.
              APPEND VALUE #(
                %tky = <fs_opd_header>-%tky
                %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text     = 'API Error: No response received from server.'
                       )
              ) TO reported-zhims_i_opd_bill.

            ELSEIF lv_status-code NE '200'.
              " ERROR: Non-200 Status
              ls_api_log-flag = ''.
              APPEND VALUE #( %tky = <fs_opd_header>-%tky ) TO failed-zhims_i_opd_bill.
              APPEND VALUE #(
                %tky = <fs_opd_header>-%tky
                %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-error
                         text     = |API Error ({ lv_status-code }): { response_api }|
                       )
              ) TO reported-zhims_i_opd_bill.

            ELSE.
              " SUCCESS: 200 OK and Content exists
              ls_api_log-flag = 'X'.
              MODIFY ENTITY IN LOCAL MODE zhim_i_services

              UPDATE FIELDS ( sendtolab )
              WITH VALUE #( FOR ls_item IN it_seritem_pdf WHERE ( opd_id = <fs_opd_header>-opd_bill ) (
                              %key      = ls_item-%key
                              %is_draft = ls_item-%is_draft
                              sendtolab   =  ls_api_log-flag
                              %control-sendtolab = if_abap_behv=>mk-on
                          ) )
              FAILED DATA(api_failed)
              REPORTED DATA(api_reported).

              APPEND VALUE #(
                %tky = <fs_opd_header>-%tky
                %msg = new_message_with_text(
                         severity = if_abap_behv_message=>severity-success
                         text     = 'POST (Success).'
                       )
              ) TO reported-zhims_i_opd_bill.
            ENDIF.

            " Save Log
            MODIFY ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
              ENTITY zhims_i_opd_bill
              CREATE BY \_lab
              AUTO FILL CID
              FIELDS ( patientid admid sprno zdate ztime url json flag systemdate systemtime statuscode responsetext zcreatedby  )
              WITH VALUE #( FOR ls_c IN it_final_lab
                           ( %is_draft = ls_c-%is_draft
                             %key      = ls_c-%key
                            %target   = VALUE #(
                   (  %is_draft      = ls_c-%is_draft
                      %key-admid     = ls_c-%key-payer
                      %key-patientid = ls_c-%key-payeruhid
                      %key-sprno     = ls_c-%key-opd_bill
*                      patientid    = ls_api_log-patientid
*                      admid        = ls_api_log-adm_id
*                      sprno        = ls_api_log-sprno
                      zdate          = ls_api_log-zdate
                      ztime          = ls_api_log-ztime
                      url            = ls_api_log-url
                      json           = ls_api_log-json
                      flag           = ls_api_log-flag
                      systemdate     = ls_api_log-system_date
                      systemtime     = ls_api_log-system_time
                      statuscode     = ls_api_log-statuscode
                      responsetext   = ls_api_log-responsetext
                      zcreatedby     = ls_api_log-zcreatedby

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
                        statuscode   = if_abap_behv=>mk-on
                        responsetext = if_abap_behv=>mk-on
                        zcreatedby   = if_abap_behv=>mk-on

                      )
                    )
                  )
                )
              )
              REPORTED DATA(it_reported_log)
              FAILED DATA(it_failed_log)
              MAPPED DATA(it_mapped_log).

          CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error INTO DATA(error2).
            " Exception Handling
            APPEND VALUE #( %tky = <fs_opd_header>-%tky ) TO failed-zhims_i_opd_bill.
            APPEND VALUE #(
              %tky = <fs_opd_header>-%tky
              %msg = new_message_with_text(
                       severity = if_abap_behv_message=>severity-error
                       text     = 'API Connection Error.'
                     )
            ) TO reported-zhims_i_opd_bill.
        ENDTRY.

      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD postsavemessage.

    " 1. Read Header and Child Services
    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
      ENTITY zhims_i_opd_bill
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_headers)
      ENTITY zhims_i_opd_bill BY \_lab
        ALL FIELDS WITH CORRESPONDING #( keys )
        RESULT DATA(lt_services).

    LOOP AT lt_headers INTO DATA(ls_header).

      DATA(lv_already_sent) = abap_false.
      DATA(lv_has_items)    = abap_false.

      " 2. Check status of child items
      LOOP AT lt_services INTO DATA(ls_service).

        IF ls_service-flag = 'X'.
          lv_already_sent = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.

      IF lv_already_sent = abap_false AND ls_header-either = 'OPD SERVIC'.
        APPEND VALUE #(
          %tky = ls_header-%tky
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-information
                   text     = 'Please click "POST" to proceed.'
                 )
        ) TO reported-zhims_i_opd_bill.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD precheck_create.
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<ls_parent_entity>).
      SELECT SINGLE * FROM zpatient_reg WHERE customerid = @<ls_parent_entity>-patient_id INTO @DATA(ls_patdtl).
      IF ls_patdtl-zvalid_to LT sys_date.
        APPEND VALUE #(
                %key = <ls_parent_entity>-%key  " The Parent Key
                   " The Content ID of the specific new child line
              ) TO failed-zhims_i_opd_bill.

        APPEND VALUE #(
          %key = <ls_parent_entity>-%key
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = | Registration Validity Date { ls_patdtl-zvalid_to DATE = USER } is Expired.|
                 )
        ) TO reported-zhims_i_opd_bill.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD default_values.

*    read ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
*  ENTITY zhims_i_opd_rcpt
*  ALL FIELDS WITH CORRESPONDING #( keys )
*  RESULT data(it_data).

    READ ENTITIES OF zhims_i_opd_bill IN LOCAL MODE
          ENTITY zhims_i_opd_bill
            ALL FIELDS WITH CORRESPONDING #( keys )
            RESULT DATA(lt_headers)
          ENTITY zhims_i_opd_bill BY \_rcpt
            ALL FIELDS WITH CORRESPONDING #( keys )
            RESULT DATA(lt_rcpt).
    LOOP AT lt_rcpt ASSIGNING FIELD-SYMBOL(<ls_rcpt>).
      IF <ls_rcpt>-cuky IS INITIAL.
        <ls_rcpt>-cuky = 'INR'.
        MODIFY ENTITY IN LOCAL MODE
              zhims_i_opd_rcpt
              UPDATE FIELDS ( cuky )
              WITH VALUE #(  (
                      %key = <ls_rcpt>-%key
                      %is_draft = <ls_rcpt>-%is_draft
                      cuky       = 'INR'
                     ) ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.



CLASS lsc_zhims_i_opd_bill DEFINITION INHERITING FROM cl_abap_behavior_saver.

  PROTECTED SECTION.

    METHODS save_modified REDEFINITION.

ENDCLASS.


CLASS lsc_zhims_i_opd_bill IMPLEMENTATION.

  METHOD save_modified.
*    DATA: lt_zopd_bill            TYPE STANDARD TABLE OF zopd_bill,
*          lt_zopd_bill_log    TYPE STANDARD TABLE OF zopd_bill_log,
*          ls_zopd_bill_log_update TYPE zopd_bill_log.
*
*    DATA: zclinic_book               TYPE STANDARD TABLE OF zclinic_book,
*          zclinic_book_log_create    TYPE STANDARD TABLE OF zclinic_book_log,
*          zclinic_book_log_update    TYPE STANDARD TABLE OF zclinic_book_log,
*          zclinic_book_log_delete    TYPE STANDARD TABLE OF zclinic_book_log,
*          ls_zclinic_book_log_update TYPE zclinic_book_log.
*
*    DATA: zopd_rcpt_bill             TYPE STANDARD TABLE OF zopd_rcpt_bill,
*          zopd_rct_bil_log_create    TYPE STANDARD TABLE OF zopd_rct_bil_log,
*          zopd_rpt_bil_log_update    TYPE STANDARD TABLE OF zopd_rct_bil_log,
*          zopd_rpt_bil_log_delete    TYPE STANDARD TABLE OF zopd_rct_bil_log,
*          ls_zopd_rct_bil_log_update TYPE zopd_rct_bil_log.
*
*
*    DATA: zservices               TYPE STANDARD TABLE OF zservices,
*          zservices_log_create    TYPE STANDARD TABLE OF zservices_log,
*          zservices_log_update    TYPE STANDARD TABLE OF zservices_log,
*          zservices_log_delete    TYPE STANDARD TABLE OF zservices_log,
*          ls_zservices_log_update TYPE zservices_log.
*
*
*
*    DATA: ztime TYPE tzntstmps.
*    DATA: lv_object TYPE c LENGTH 10  VALUE  'ZOPD_BILL'.
*    DATA: lv_interval TYPE c LENGTH 2 VALUE '1'.
*    DATA: lv_quantity TYPE n LENGTH 20  VALUE '1',
*          lv_year     TYPE n LENGTH 4 VALUE 2025.
*
*
*    DATA: lv_number            TYPE n LENGTH 20,
*          lv_returned_quantity TYPE n LENGTH 20,
*          l_operation          TYPE c LENGTH 10.
*
*    IF create-zhims_i_opd_bill IS NOT INITIAL.
*      lt_zopd_bill = CORRESPONDING #( create-zhims_i_opd_bill ).
*      l_operation = 'CREATE'.
*    ELSEIF update-zhims_i_opd_bill IS NOT INITIAL.
*      lt_zopd_bill = CORRESPONDING #( update-zhims_i_opd_bill ).
*      l_operation = 'UPDATE'.
*    ELSEIF delete-zhims_i_opd_bill IS NOT INITIAL.
*      lt_zopd_bill = CORRESPONDING #( delete-zhims_i_opd_bill ).
*      l_operation = 'DELETE'.
*      DATA(l_del) = 'X'.
*    ENDIF.
*    IF lt_zopd_bill IS NOT INITIAL.
*      TRY.
*          DATA(time_zone1) = cl_abap_context_info=>get_user_time_zone( ).
*        CATCH cx_abap_context_info_error.
*          "handle exception
*      ENDTRY.
*      GET TIME STAMP FIELD DATA(systime1).
*      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO TIME DATA(systime_local).
*      CONVERT TIME STAMP systime1 TIME ZONE time_zone1 INTO DATE DATA(sys_date).
*      IF  create-zhims_i_opd_bill IS NOT INITIAL.
*
*        lt_zopd_bill = CORRESPONDING #( create-zhims_i_opd_bill ).
*        TRY.
*            DATA(lo_get_number) = cl_numberrange_buffer=>get_instance(  ).
*
*            lo_get_number->if_numberrange_buffer~number_get_main_memory( EXPORTING iv_object            = lv_object
*                                                                                   iv_interval          = lv_interval
*                                                                                   iv_quantity          = lv_quantity
**                                                                                iv_ignore_buffer     = abap_true
**                                                                                iv_toyear   = lv_year
*                                                                         IMPORTING ev_number            = lv_number
*                                                                                   ev_returned_quantity = lv_returned_quantity
*                                                                                  ).
*            SHIFT  lv_number LEFT DELETING LEADING '0'.
*          CATCH cx_number_ranges INTO DATA(lr_error).
*        ENDTRY.
*        .
*        LOOP AT lt_zopd_bill ASSIGNING FIELD-SYMBOL(<zhims_i_opd_bill_log_create>).
**        GET TIME STAMP FIELD systime_local.
*
*          ls_zopd_bill_log_update-logid             = lv_number.
*          ls_zopd_bill_log_update-opd_bill          = <zhims_i_opd_bill_log_create>-opd_bill.
*          ls_zopd_bill_log_update-payer             = <zhims_i_opd_bill_log_create>-payer.
*          ls_zopd_bill_log_update-payeruhid         = <zhims_i_opd_bill_log_create>-payeruhid.
*          ls_zopd_bill_log_update-opd_bill_no       = <zhims_i_opd_bill_log_create>-opd_bill_no.
*          ls_zopd_bill_log_update-payername         = <zhims_i_opd_bill_log_create>-payername.
*          ls_zopd_bill_log_update-so                = <zhims_i_opd_bill_log_create>-so.
*          ls_zopd_bill_log_update-patient_id        = <zhims_i_opd_bill_log_create>-patient_id.
*          ls_zopd_bill_log_update-pat_name          = <zhims_i_opd_bill_log_create>-pat_name.
*          ls_zopd_bill_log_update-scheme            = <zhims_i_opd_bill_log_create>-scheme.
*          ls_zopd_bill_log_update-ref               = <zhims_i_opd_bill_log_create>-ref.
*          ls_zopd_bill_log_update-vdate             = <zhims_i_opd_bill_log_create>-vdate.
*          ls_zopd_bill_log_update-ztime             = <zhims_i_opd_bill_log_create>-ztime.
*          ls_zopd_bill_log_update-tpa_cor           = <zhims_i_opd_bill_log_create>-tpa_cor.
*          ls_zopd_bill_log_update-pat_src           = <zhims_i_opd_bill_log_create>-pat_src.
*          ls_zopd_bill_log_update-ext_doctor        = <zhims_i_opd_bill_log_create>-ext_doctor.
*          ls_zopd_bill_log_update-int_doctor        = <zhims_i_opd_bill_log_create>-int_doctor.
*          ls_zopd_bill_log_update-either            = <zhims_i_opd_bill_log_create>-either.
*          ls_zopd_bill_log_update-bill_settle       = <zhims_i_opd_bill_log_create>-bill_settle.
*          ls_zopd_bill_log_update-typeofcase        = <zhims_i_opd_bill_log_create>-typeofcase.
*          ls_zopd_bill_log_update-cuky_field        = <zhims_i_opd_bill_log_create>-cuky_field.
*          ls_zopd_bill_log_update-rcpt_flag         = <zhims_i_opd_bill_log_create>-rcpt_flag.
*          ls_zopd_bill_log_update-srdiscount        = <zhims_i_opd_bill_log_create>-srdiscount.
*          ls_zopd_bill_log_update-gross_amount      = <zhims_i_opd_bill_log_create>-gross_amount.
*          ls_zopd_bill_log_update-discount          = <zhims_i_opd_bill_log_create>-discount.
*          ls_zopd_bill_log_update-amount            = <zhims_i_opd_bill_log_create>-amount.
*          ls_zopd_bill_log_update-other_amount      = <zhims_i_opd_bill_log_create>-other_amount.
*          ls_zopd_bill_log_update-oref              = <zhims_i_opd_bill_log_create>-oref.
*          ls_zopd_bill_log_update-net_amount        = <zhims_i_opd_bill_log_create>-net_amount.
*          ls_zopd_bill_log_update-refund_amount     = <zhims_i_opd_bill_log_create>-refund_amount.
*          ls_zopd_bill_log_update-refundedby        = <zhims_i_opd_bill_log_create>-refundedby.
*          ls_zopd_bill_log_update-refunddate        = <zhims_i_opd_bill_log_create>-refunddate.
*          ls_zopd_bill_log_update-cancel_amount     = <zhims_i_opd_bill_log_create>-cancel_amount.
*          ls_zopd_bill_log_update-due_amount        = <zhims_i_opd_bill_log_create>-due_amount.
*          ls_zopd_bill_log_update-rcpt_amount       = <zhims_i_opd_bill_log_create>-rcpt_amount.
*          ls_zopd_bill_log_update-attachment        = <zhims_i_opd_bill_log_create>-attachment.
*          ls_zopd_bill_log_update-mimetype          = <zhims_i_opd_bill_log_create>-mimetype.
*          ls_zopd_bill_log_update-filename          = <zhims_i_opd_bill_log_create>-filename.
*          ls_zopd_bill_log_update-pres_attachment   = <zhims_i_opd_bill_log_create>-pres_attachment.
*          ls_zopd_bill_log_update-pres_mimetype     = <zhims_i_opd_bill_log_create>-pres_mimetype.
*          ls_zopd_bill_log_update-pres_filename     = <zhims_i_opd_bill_log_create>-pres_filename.
*          ls_zopd_bill_log_update-rcpt_attachment   = <zhims_i_opd_bill_log_create>-rcpt_attachment.
*          ls_zopd_bill_log_update-rcpt_mimetype     = <zhims_i_opd_bill_log_create>-rcpt_mimetype.
*          ls_zopd_bill_log_update-rcpt_filename     = <zhims_i_opd_bill_log_create>-rcpt_filename.
*          ls_zopd_bill_log_update-zcreatedby        = sy-uname. ""EDIT
*          ls_zopd_bill_log_update-zcreatedat        = systime_local.
*          ls_zopd_bill_log_update-zchngdby          = <zhims_i_opd_bill_log_create>-zchngdby.
*          ls_zopd_bill_log_update-changing_operation = l_operation.
*          ls_zopd_bill_log_update-zlcllastchanged   = <zhims_i_opd_bill_log_create>-zlcllastchanged.
*          ls_zopd_bill_log_update-zlastchanged      = <zhims_i_opd_bill_log_create>-zlastchanged.
*          APPEND ls_zopd_bill_log_update TO lt_zopd_bill_log.
*        ENDLOOP.
*        IF lt_zopd_bill_log IS NOT INITIAL.
*          INSERT zopd_bill_log FROM TABLE @lt_zopd_bill_log.
*        ENDIF.
*
*
**OPD_BIIL_END
*
*
*
*
*
*
*        IF  create-zhims_i_clinicz_book IS NOT INITIAL.
*          zclinic_book = CORRESPONDING #( create-zhims_i_clinicz_book ).
*          LOOP AT zclinic_book ASSIGNING FIELD-SYMBOL(<zhims_i_opdzcliniclog_create>).
*
*            ls_zclinic_book_log_update-logid            = lv_number.
*            ls_zclinic_book_log_update-opd_id           = <zhims_i_opdzcliniclog_create>-opd_id.
*            ls_zclinic_book_log_update-slno             = <zhims_i_opdzcliniclog_create>-slno.
*            ls_zclinic_book_log_update-payer            = <zhims_i_opdzcliniclog_create>-payer.
*            ls_zclinic_book_log_update-payeruhid        = <zhims_i_opdzcliniclog_create>-payeruhid.
*            ls_zclinic_book_log_update-docmatnr         = <zhims_i_opdzcliniclog_create>-docmatnr.
*            ls_zclinic_book_log_update-so               = <zhims_i_opdzcliniclog_create>-so.
*            ls_zclinic_book_log_update-soitem           = <zhims_i_opdzcliniclog_create>-soitem.
*            ls_zclinic_book_log_update-patient_id       = <zhims_i_opdzcliniclog_create>-patient_id.
*            ls_zclinic_book_log_update-booking_type     = <zhims_i_opdzcliniclog_create>-booking_type.
*            ls_zclinic_book_log_update-book_cat         = <zhims_i_opdzcliniclog_create>-book_cat.
*            ls_zclinic_book_log_update-book_date        = <zhims_i_opdzcliniclog_create>-book_date.
*            ls_zclinic_book_log_update-week_days        = <zhims_i_opdzcliniclog_create>-week_days.
*            ls_zclinic_book_log_update-spec             = <zhims_i_opdzcliniclog_create>-spec.
*            ls_zclinic_book_log_update-doctype          = <zhims_i_opdzcliniclog_create>-doctype.
*            ls_zclinic_book_log_update-docname          = <zhims_i_opdzcliniclog_create>-docname.
*            ls_zclinic_book_log_update-doctorid         = <zhims_i_opdzcliniclog_create>-doctorid.
*            ls_zclinic_book_log_update-clinic_type      = <zhims_i_opdzcliniclog_create>-clinic_type.
*            ls_zclinic_book_log_update-doctor_slot      = <zhims_i_opdzcliniclog_create>-doctor_slot.
*            ls_zclinic_book_log_update-tele_book_id     = <zhims_i_opdzcliniclog_create>-tele_book_id.
*            ls_zclinic_book_log_update-cuky_field       = <zhims_i_opdzcliniclog_create>-cuky_field.
*            ls_zclinic_book_log_update-amount           = <zhims_i_opdzcliniclog_create>-amount.
*            ls_zclinic_book_log_update-charge           = <zhims_i_opdzcliniclog_create>-charge.
*            ls_zclinic_book_log_update-disc             = <zhims_i_opdzcliniclog_create>-disc.
*            ls_zclinic_book_log_update-doctor_pymt      = <zhims_i_opdzcliniclog_create>-doctor_pymt.
*            ls_zclinic_book_log_update-remarks          = <zhims_i_opdzcliniclog_create>-remarks.
*            ls_zclinic_book_log_update-cancel_rsn       = <zhims_i_opdzcliniclog_create>-cancel_rsn.
*            ls_zclinic_book_log_update-refundstatus     = <zhims_i_opdzcliniclog_create>-refundstatus.
*            ls_zclinic_book_log_update-refundedby       = <zhims_i_opdzcliniclog_create>-refundedby.
*            ls_zclinic_book_log_update-refunddate       = <zhims_i_opdzcliniclog_create>-refunddate.
*            ls_zclinic_book_log_update-zchangedby       = sy-uname.
*            ls_zclinic_book_log_update-zchangeat        = systime_local.
*            ls_zclinic_book_log_update-changing_operation = 'CREATE'.
*            ls_zclinic_book_log_update-llastchanged     = <zhims_i_opdzcliniclog_create>-llastchanged.
*            ls_zclinic_book_log_update-zlastchanged     = <zhims_i_opdzcliniclog_create>-zlastchanged.
*
*            APPEND ls_zclinic_book_log_update TO zclinic_book_log_create.
*          ENDLOOP.
*          IF zclinic_book_log_create IS NOT INITIAL.
*            INSERT zclinic_book_log FROM TABLE @zclinic_book_log_create.
*          ENDIF.
*        ENDIF.
*
*
*        IF  create-zhims_i_opd_rcpt IS NOT INITIAL.
*          zopd_rcpt_bill = CORRESPONDING #( create-zhims_i_opd_rcpt ).
*          LOOP AT zopd_rcpt_bill ASSIGNING FIELD-SYMBOL(<zhims_i_opd_rcpt_create>).
*
*            ls_zopd_rct_bil_log_update-logid            = lv_number.
*            ls_zopd_rct_bil_log_update-opd_bill         = <zhims_i_opd_rcpt_create>-opd_bill.
*            ls_zopd_rct_bil_log_update-slno             = <zhims_i_opd_rcpt_create>-slno.
*            ls_zopd_rct_bil_log_update-payer            = <zhims_i_opd_rcpt_create>-payer.
*            ls_zopd_rct_bil_log_update-payeruhid        = <zhims_i_opd_rcpt_create>-payeruhid.
*            ls_zopd_rct_bil_log_update-paymentmode      = <zhims_i_opd_rcpt_create>-paymentmode.
*            ls_zopd_rct_bil_log_update-opdamount        = <zhims_i_opd_rcpt_create>-opdamount.
*            ls_zopd_rct_bil_log_update-marchantbank     = <zhims_i_opd_rcpt_create>-marchantbank.
*            ls_zopd_rct_bil_log_update-traceno          = <zhims_i_opd_rcpt_create>-traceno.
*            ls_zopd_rct_bil_log_update-approvalcode     = <zhims_i_opd_rcpt_create>-approvalcode.
*            ls_zopd_rct_bil_log_update-ecsno            = <zhims_i_opd_rcpt_create>-ecsno.
*            ls_zopd_rct_bil_log_update-chequeno         = <zhims_i_opd_rcpt_create>-chequeno.
*            ls_zopd_rct_bil_log_update-documentsno      = <zhims_i_opd_rcpt_create>-documentsno.
*            ls_zopd_rct_bil_log_update-opddate          = <zhims_i_opd_rcpt_create>-opddate.
*            ls_zopd_rct_bil_log_update-bank             = <zhims_i_opd_rcpt_create>-bank.
*            ls_zopd_rct_bil_log_update-cuky             = <zhims_i_opd_rcpt_create>-cuky.
*            ls_zopd_rct_bil_log_update-zcreatedby       = <zhims_i_opd_rcpt_create>-zcreatedby.
*            ls_zopd_rct_bil_log_update-zcreatedat       = <zhims_i_opd_rcpt_create>-zcreatedat.
*            ls_zopd_rct_bil_log_update-zchngdby         = sy-uname.
*            ls_zopd_rct_bil_log_update-changing_operation = 'CREATE'.
*            ls_zopd_rct_bil_log_update-zchangeat        = systime_local.
*            ls_zopd_rct_bil_log_update-zllastchanged    = <zhims_i_opd_rcpt_create>-zllastchanged.
*            ls_zopd_rct_bil_log_update-zlastchanged     = <zhims_i_opd_rcpt_create>-zlastchanged.
*
*            APPEND ls_zopd_rct_bil_log_update TO zopd_rct_bil_log_create.
*          ENDLOOP.
*          IF zopd_rct_bil_log_create IS NOT INITIAL.
*            INSERT zopd_rct_bil_log FROM TABLE @zopd_rct_bil_log_create.
*          ENDIF.
*        ENDIF.
*
*        IF  create-zhim_i_services IS NOT INITIAL.
*          zservices = CORRESPONDING #( create-zhim_i_services ).
*          LOOP AT zservices ASSIGNING FIELD-SYMBOL(<zhim_i_services_create>).
*
*            ls_zservices_log_update-logid             = lv_number.
*            ls_zservices_log_update-opd_id            = <zhim_i_services_create>-opd_id.
*            ls_zservices_log_update-slno              = <zhim_i_services_create>-slno.
*            ls_zservices_log_update-payer             = <zhim_i_services_create>-payer.
*            ls_zservices_log_update-payeruhid         = <zhim_i_services_create>-payeruhid.
*            ls_zservices_log_update-so                = <zhim_i_services_create>-so.
*            ls_zservices_log_update-soitem            = <zhim_i_services_create>-soitem.
*            ls_zservices_log_update-patient_id        = <zhim_i_services_create>-patient_id.
*            ls_zservices_log_update-ser_pack          = <zhim_i_services_create>-ser_pack.
*            ls_zservices_log_update-sermatnr          = <zhim_i_services_create>-sermatnr.
*            ls_zservices_log_update-sermtart          = <zhim_i_services_create>-sermtart.
*            ls_zservices_log_update-book_dt           = <zhim_i_services_create>-book_dt.
*            ls_zservices_log_update-cuky_field        = <zhim_i_services_create>-cuky_field.
*            ls_zservices_log_update-quanty            = <zhim_i_services_create>-quanty.
*            ls_zservices_log_update-quan              = <zhim_i_services_create>-quan.
*            ls_zservices_log_update-charge            = <zhim_i_services_create>-charge.
*            ls_zservices_log_update-disc              = <zhim_i_services_create>-disc.
*            ls_zservices_log_update-amount            = <zhim_i_services_create>-amount.
*            ls_zservices_log_update-doctor_pymt       = <zhim_i_services_create>-doctor_pymt.
*            ls_zservices_log_update-totaldoc_pymt     = <zhim_i_services_create>-totaldoc_pymt.
*            ls_zservices_log_update-doctorname        = <zhim_i_services_create>-doctorname.
*            ls_zservices_log_update-doctorid          = <zhim_i_services_create>-doctorid.
*            ls_zservices_log_update-remarks           = <zhim_i_services_create>-remarks.
*            ls_zservices_log_update-cancel_rsn        = <zhim_i_services_create>-cancel_rsn.
*            ls_zservices_log_update-refundstatus      = <zhim_i_services_create>-refundstatus.
*            ls_zservices_log_update-refundedby        = <zhim_i_services_create>-refundedby.
*            ls_zservices_log_update-refunddate        = <zhim_i_services_create>-refunddate.
*            ls_zservices_log_update-changing_operation = 'CREATE'.
*            ls_zservices_log_update-zlcllastchanged   = <zhim_i_services_create>-zllastchanged.
*            ls_zservices_log_update-zlastchanged      = <zhim_i_services_create>-zlastchanged.
*            ls_zservices_log_update-zlastchangedat    = systime_local.
*
*            APPEND ls_zservices_log_update TO zservices_log_create.
*          ENDLOOP.
*          IF zservices_log_create IS NOT INITIAL.
*            INSERT zservices_log FROM TABLE @zservices_log_create.
*          ENDIF.
*        ENDIF.
*
*
*
*      ENDIF.
*
*
*      """""""""""UPDATE""""""""""""""""""""""""""
*
*      IF  update-zhims_i_opd_bill IS NOT INITIAL.
*
*
*
*
*        """""""""""""""""""""Zclinic""""""""""""""""""""
*
*        IF  create-zhims_i_clinicz_book IS NOT INITIAL.
*          zclinic_book = CORRESPONDING #( create-zhims_i_clinicz_book ).
*          LOOP AT zclinic_book ASSIGNING FIELD-SYMBOL(<zhims_i_opdzclinic_create>).
*
*            ls_zclinic_book_log_update-logid            = lv_number.
*            ls_zclinic_book_log_update-opd_id           = <zhims_i_opdzclinic_create>-opd_id.
*            ls_zclinic_book_log_update-slno             = <zhims_i_opdzclinic_create>-slno.
*            ls_zclinic_book_log_update-payer            = <zhims_i_opdzclinic_create>-payer.
*            ls_zclinic_book_log_update-payeruhid        = <zhims_i_opdzclinic_create>-payeruhid.
*            ls_zclinic_book_log_update-docmatnr         = <zhims_i_opdzclinic_create>-docmatnr.
*            ls_zclinic_book_log_update-so               = <zhims_i_opdzclinic_create>-so.
*            ls_zclinic_book_log_update-soitem           = <zhims_i_opdzclinic_create>-soitem.
*            ls_zclinic_book_log_update-patient_id       = <zhims_i_opdzclinic_create>-patient_id.
*            ls_zclinic_book_log_update-booking_type     = <zhims_i_opdzclinic_create>-booking_type.
*            ls_zclinic_book_log_update-book_cat         = <zhims_i_opdzclinic_create>-book_cat.
*            ls_zclinic_book_log_update-book_date        = <zhims_i_opdzclinic_create>-book_date.
*            ls_zclinic_book_log_update-week_days        = <zhims_i_opdzclinic_create>-week_days.
*            ls_zclinic_book_log_update-spec             = <zhims_i_opdzclinic_create>-spec.
*            ls_zclinic_book_log_update-doctype          = <zhims_i_opdzclinic_create>-doctype.
*            ls_zclinic_book_log_update-docname          = <zhims_i_opdzclinic_create>-docname.
*            ls_zclinic_book_log_update-doctorid         = <zhims_i_opdzclinic_create>-doctorid.
*            ls_zclinic_book_log_update-clinic_type      = <zhims_i_opdzclinic_create>-clinic_type.
*            ls_zclinic_book_log_update-doctor_slot      = <zhims_i_opdzclinic_create>-doctor_slot.
*            ls_zclinic_book_log_update-tele_book_id     = <zhims_i_opdzclinic_create>-tele_book_id.
*            ls_zclinic_book_log_update-cuky_field       = <zhims_i_opdzclinic_create>-cuky_field.
*            ls_zclinic_book_log_update-amount           = <zhims_i_opdzclinic_create>-amount.
*            ls_zclinic_book_log_update-charge           = <zhims_i_opdzclinic_create>-charge.
*            ls_zclinic_book_log_update-disc             = <zhims_i_opdzclinic_create>-disc.
*            ls_zclinic_book_log_update-doctor_pymt      = <zhims_i_opdzclinic_create>-doctor_pymt.
*            ls_zclinic_book_log_update-remarks          = <zhims_i_opdzclinic_create>-remarks.
*            ls_zclinic_book_log_update-cancel_rsn       = <zhims_i_opdzclinic_create>-cancel_rsn.
*            ls_zclinic_book_log_update-refundstatus     = <zhims_i_opdzclinic_create>-refundstatus.
*            ls_zclinic_book_log_update-refundedby       = <zhims_i_opdzclinic_create>-refundedby.
*            ls_zclinic_book_log_update-refunddate       = <zhims_i_opdzclinic_create>-refunddate.
*            ls_zclinic_book_log_update-zchangedby       = sy-uname.
*            ls_zclinic_book_log_update-zchangeat        = systime_local.
*            ls_zclinic_book_log_update-changing_operation = 'CREATE'.
*            ls_zclinic_book_log_update-llastchanged     = <zhims_i_opdzclinic_create>-llastchanged.
*            ls_zclinic_book_log_update-zlastchanged     = <zhims_i_opdzclinic_create>-zlastchanged.
*
*            APPEND ls_zclinic_book_log_update TO zclinic_book_log_create.
*          ENDLOOP.
*          IF zclinic_book_log_create IS NOT INITIAL.
*            INSERT zclinic_book_log FROM TABLE @zclinic_book_log_create.
*          ENDIF.
*
*
*        ELSEIF  update-zhims_i_clinicz_book IS NOT INITIAL.
*          zclinic_book = CORRESPONDING #( update-zhims_i_clinicz_book ).
*          LOOP AT zclinic_book ASSIGNING FIELD-SYMBOL(<zhims_i_opdzcliniclog_update>).
*
*            ls_zclinic_book_log_update-logid            = lv_number.
*            ls_zclinic_book_log_update-opd_id           = <zhims_i_opdzcliniclog_update>-opd_id.
*            ls_zclinic_book_log_update-slno             = <zhims_i_opdzcliniclog_update>-slno.
*            ls_zclinic_book_log_update-payer            = <zhims_i_opdzcliniclog_update>-payer.
*            ls_zclinic_book_log_update-payeruhid        = <zhims_i_opdzcliniclog_update>-payeruhid.
*            ls_zclinic_book_log_update-docmatnr         = <zhims_i_opdzcliniclog_update>-docmatnr.
*            ls_zclinic_book_log_update-so               = <zhims_i_opdzcliniclog_update>-so.
*            ls_zclinic_book_log_update-soitem           = <zhims_i_opdzcliniclog_update>-soitem.
*            ls_zclinic_book_log_update-patient_id       = <zhims_i_opdzcliniclog_update>-patient_id.
*            ls_zclinic_book_log_update-booking_type     = <zhims_i_opdzcliniclog_update>-booking_type.
*            ls_zclinic_book_log_update-book_cat         = <zhims_i_opdzcliniclog_update>-book_cat.
*            ls_zclinic_book_log_update-book_date        = <zhims_i_opdzcliniclog_update>-book_date.
*            ls_zclinic_book_log_update-week_days        = <zhims_i_opdzcliniclog_update>-week_days.
*            ls_zclinic_book_log_update-spec             = <zhims_i_opdzcliniclog_update>-spec.
*            ls_zclinic_book_log_update-doctype          = <zhims_i_opdzcliniclog_update>-doctype.
*            ls_zclinic_book_log_update-docname          = <zhims_i_opdzcliniclog_update>-docname.
*            ls_zclinic_book_log_update-doctorid         = <zhims_i_opdzcliniclog_update>-doctorid.
*            ls_zclinic_book_log_update-clinic_type      = <zhims_i_opdzcliniclog_update>-clinic_type.
*            ls_zclinic_book_log_update-doctor_slot      = <zhims_i_opdzcliniclog_update>-doctor_slot.
*            ls_zclinic_book_log_update-tele_book_id     = <zhims_i_opdzcliniclog_update>-tele_book_id.
*            ls_zclinic_book_log_update-cuky_field       = <zhims_i_opdzcliniclog_update>-cuky_field.
*            ls_zclinic_book_log_update-amount           = <zhims_i_opdzcliniclog_update>-amount.
*            ls_zclinic_book_log_update-charge           = <zhims_i_opdzcliniclog_update>-charge.
*            ls_zclinic_book_log_update-disc             = <zhims_i_opdzcliniclog_update>-disc.
*            ls_zclinic_book_log_update-doctor_pymt      = <zhims_i_opdzcliniclog_update>-doctor_pymt.
*            ls_zclinic_book_log_update-remarks          = <zhims_i_opdzcliniclog_update>-remarks.
*            ls_zclinic_book_log_update-cancel_rsn       = <zhims_i_opdzcliniclog_update>-cancel_rsn.
*            ls_zclinic_book_log_update-refundstatus     = <zhims_i_opdzcliniclog_update>-refundstatus.
*            ls_zclinic_book_log_update-refundedby       = <zhims_i_opdzcliniclog_update>-refundedby.
*            ls_zclinic_book_log_update-refunddate       = <zhims_i_opdzcliniclog_update>-refunddate.
*            ls_zclinic_book_log_update-zchangedby       = sy-uname.
*            ls_zclinic_book_log_update-zchangeat        = systime_local.
*            ls_zclinic_book_log_update-changing_operation = 'UPDATE'.
**          ls_zclinic_book_log_update-llastchanged     = systime_local.
*            ls_zclinic_book_log_update-llastchanged     = <zhims_i_opdzcliniclog_update>-llastchanged.
*            ls_zclinic_book_log_update-zlastchanged     = <zhims_i_opdzcliniclog_update>-zlastchanged.
*
*            APPEND ls_zclinic_book_log_update TO zclinic_book_log_update.
*          ENDLOOP.
*          IF zclinic_book_log_update IS NOT INITIAL.
*            INSERT zclinic_book_log FROM TABLE @zclinic_book_log_update.
*          ENDIF.
*
*        ELSEIF  delete-zhims_i_clinicz_book IS NOT INITIAL.
*          CLEAR: ls_zclinic_book_log_update.
*          zclinic_book = CORRESPONDING #( delete-zhims_i_clinicz_book ).
*          LOOP AT zclinic_book ASSIGNING FIELD-SYMBOL(<zhims_i_opdzcliniclog_delete>).
*
*            ls_zclinic_book_log_update-logid            = lv_number.
*            ls_zclinic_book_log_update-opd_id           = <zhims_i_opdzcliniclog_delete>-opd_id.
*            ls_zclinic_book_log_update-slno             = <zhims_i_opdzcliniclog_delete>-slno.
*            ls_zclinic_book_log_update-payer            = <zhims_i_opdzcliniclog_delete>-payer.
*            ls_zclinic_book_log_update-payeruhid        = <zhims_i_opdzcliniclog_delete>-payeruhid.
*            ls_zclinic_book_log_update-docmatnr         = <zhims_i_opdzcliniclog_delete>-docmatnr.
*            ls_zclinic_book_log_update-so               = <zhims_i_opdzcliniclog_delete>-so.
*            ls_zclinic_book_log_update-soitem           = <zhims_i_opdzcliniclog_delete>-soitem.
*            ls_zclinic_book_log_update-patient_id       = <zhims_i_opdzcliniclog_delete>-patient_id.
*            ls_zclinic_book_log_update-booking_type     = <zhims_i_opdzcliniclog_delete>-booking_type.
*            ls_zclinic_book_log_update-book_cat         = <zhims_i_opdzcliniclog_delete>-book_cat.
*            ls_zclinic_book_log_update-book_date        = <zhims_i_opdzcliniclog_delete>-book_date.
*            ls_zclinic_book_log_update-week_days        = <zhims_i_opdzcliniclog_delete>-week_days.
*            ls_zclinic_book_log_update-spec             = <zhims_i_opdzcliniclog_delete>-spec.
*            ls_zclinic_book_log_update-doctype          = <zhims_i_opdzcliniclog_delete>-doctype.
*            ls_zclinic_book_log_update-docname          = <zhims_i_opdzcliniclog_delete>-docname.
*            ls_zclinic_book_log_update-doctorid         = <zhims_i_opdzcliniclog_delete>-doctorid.
*            ls_zclinic_book_log_update-clinic_type      = <zhims_i_opdzcliniclog_delete>-clinic_type.
*            ls_zclinic_book_log_update-doctor_slot      = <zhims_i_opdzcliniclog_delete>-doctor_slot.
*            ls_zclinic_book_log_update-tele_book_id     = <zhims_i_opdzcliniclog_delete>-tele_book_id.
*            ls_zclinic_book_log_update-cuky_field       = <zhims_i_opdzcliniclog_delete>-cuky_field.
*            ls_zclinic_book_log_update-amount           = <zhims_i_opdzcliniclog_delete>-amount.
*            ls_zclinic_book_log_update-charge           = <zhims_i_opdzcliniclog_delete>-charge.
*            ls_zclinic_book_log_update-disc             = <zhims_i_opdzcliniclog_delete>-disc.
*            ls_zclinic_book_log_update-doctor_pymt      = <zhims_i_opdzcliniclog_delete>-doctor_pymt.
*            ls_zclinic_book_log_update-remarks          = <zhims_i_opdzcliniclog_delete>-remarks.
*            ls_zclinic_book_log_update-cancel_rsn       = <zhims_i_opdzcliniclog_delete>-cancel_rsn.
*            ls_zclinic_book_log_update-refundstatus     = <zhims_i_opdzcliniclog_delete>-refundstatus.
*            ls_zclinic_book_log_update-refundedby       = <zhims_i_opdzcliniclog_delete>-refundedby.
*            ls_zclinic_book_log_update-refunddate       = <zhims_i_opdzcliniclog_delete>-refunddate.
*            ls_zclinic_book_log_update-zchangedby       = sy-uname.
*            ls_zclinic_book_log_update-zchangeat        = systime_local.
*            ls_zclinic_book_log_update-changing_operation = 'DELETE'.
**          ls_zclinic_book_log_update-llastchanged     = <zhims_i_opdzcliniclog_delete>-llastchanged.
*
*            ls_zclinic_book_log_update-llastchanged     = systime_local.
*            ls_zclinic_book_log_update-zlastchanged     = <zhims_i_opdzcliniclog_delete>-zlastchanged.
*
*            APPEND ls_zclinic_book_log_update TO zclinic_book_log_delete.
*          ENDLOOP.
*          IF zclinic_book_log_delete IS NOT INITIAL.
*            INSERT zclinic_book_log FROM TABLE @zclinic_book_log_delete.
*          ENDIF.
*        ENDIF.
*
*        """""""""""""""""""""""""""""""opd_rcpt""""""""""""""""""""""""""""""""""""""""""""""
*
*        IF  create-zhims_i_opd_rcpt IS NOT INITIAL.
*          zopd_rcpt_bill = CORRESPONDING #( create-zhims_i_opd_rcpt ).
*          LOOP AT zopd_rcpt_bill ASSIGNING FIELD-SYMBOL(<zhims_i_opd_rpt_create>).
*
*            ls_zopd_rct_bil_log_update-logid            = lv_number.
*            ls_zopd_rct_bil_log_update-opd_bill         = <zhims_i_opd_rpt_create>-opd_bill.
*            ls_zopd_rct_bil_log_update-slno             = <zhims_i_opd_rpt_create>-slno.
*            ls_zopd_rct_bil_log_update-payer            = <zhims_i_opd_rpt_create>-payer.
*            ls_zopd_rct_bil_log_update-payeruhid        = <zhims_i_opd_rpt_create>-payeruhid.
*            ls_zopd_rct_bil_log_update-paymentmode      = <zhims_i_opd_rpt_create>-paymentmode.
*            ls_zopd_rct_bil_log_update-opdamount        = <zhims_i_opd_rpt_create>-opdamount.
*            ls_zopd_rct_bil_log_update-marchantbank     = <zhims_i_opd_rpt_create>-marchantbank.
*            ls_zopd_rct_bil_log_update-traceno          = <zhims_i_opd_rpt_create>-traceno.
*            ls_zopd_rct_bil_log_update-approvalcode     = <zhims_i_opd_rpt_create>-approvalcode.
*            ls_zopd_rct_bil_log_update-ecsno            = <zhims_i_opd_rpt_create>-ecsno.
*            ls_zopd_rct_bil_log_update-chequeno         = <zhims_i_opd_rpt_create>-chequeno.
*            ls_zopd_rct_bil_log_update-documentsno      = <zhims_i_opd_rpt_create>-documentsno.
*            ls_zopd_rct_bil_log_update-opddate          = <zhims_i_opd_rpt_create>-opddate.
*            ls_zopd_rct_bil_log_update-bank             = <zhims_i_opd_rpt_create>-bank.
*            ls_zopd_rct_bil_log_update-cuky             = <zhims_i_opd_rpt_create>-cuky.
*            ls_zopd_rct_bil_log_update-zcreatedby       = <zhims_i_opd_rpt_create>-zcreatedby.
*            ls_zopd_rct_bil_log_update-zcreatedat       = <zhims_i_opd_rpt_create>-zcreatedat.
*            ls_zopd_rct_bil_log_update-zchngdby         = sy-uname.
*            ls_zopd_rct_bil_log_update-changing_operation = 'CREATE'.
*            ls_zopd_rct_bil_log_update-zchangeat        = systime_local.
*            ls_zopd_rct_bil_log_update-zllastchanged    = <zhims_i_opd_rpt_create>-zllastchanged.
*            ls_zopd_rct_bil_log_update-zlastchanged     = <zhims_i_opd_rpt_create>-zlastchanged.
*
*            APPEND ls_zopd_rct_bil_log_update TO zopd_rct_bil_log_create.
*          ENDLOOP.
*          IF zopd_rct_bil_log_create IS NOT INITIAL.
*            INSERT zopd_rct_bil_log FROM TABLE @zopd_rct_bil_log_create.
*          ENDIF.
*
*        ELSEIF  update-zhims_i_opd_rcpt IS NOT INITIAL.
*          zopd_rcpt_bill = CORRESPONDING #( update-zhims_i_opd_rcpt ).
*          LOOP AT zopd_rcpt_bill ASSIGNING FIELD-SYMBOL(<zhims_i_opd_rcpt_update>).
*
*            ls_zopd_rct_bil_log_update-logid            = lv_number.
*            ls_zopd_rct_bil_log_update-opd_bill         = <zhims_i_opd_rcpt_update>-opd_bill.
*            ls_zopd_rct_bil_log_update-slno             = <zhims_i_opd_rcpt_update>-slno.
*            ls_zopd_rct_bil_log_update-payer            = <zhims_i_opd_rcpt_update>-payer.
*            ls_zopd_rct_bil_log_update-payeruhid        = <zhims_i_opd_rcpt_update>-payeruhid.
*            ls_zopd_rct_bil_log_update-paymentmode      = <zhims_i_opd_rcpt_update>-paymentmode.
*            ls_zopd_rct_bil_log_update-opdamount        = <zhims_i_opd_rcpt_update>-opdamount.
*            ls_zopd_rct_bil_log_update-marchantbank     = <zhims_i_opd_rcpt_update>-marchantbank.
*            ls_zopd_rct_bil_log_update-traceno          = <zhims_i_opd_rcpt_update>-traceno.
*            ls_zopd_rct_bil_log_update-approvalcode     = <zhims_i_opd_rcpt_update>-approvalcode.
*            ls_zopd_rct_bil_log_update-ecsno            = <zhims_i_opd_rcpt_update>-ecsno.
*            ls_zopd_rct_bil_log_update-chequeno         = <zhims_i_opd_rcpt_update>-chequeno.
*            ls_zopd_rct_bil_log_update-documentsno      = <zhims_i_opd_rcpt_update>-documentsno.
*            ls_zopd_rct_bil_log_update-opddate          = <zhims_i_opd_rcpt_update>-opddate.
*            ls_zopd_rct_bil_log_update-bank             = <zhims_i_opd_rcpt_update>-bank.
*            ls_zopd_rct_bil_log_update-cuky             = <zhims_i_opd_rcpt_update>-cuky.
*            ls_zopd_rct_bil_log_update-zcreatedby       = <zhims_i_opd_rcpt_update>-zcreatedby.
*            ls_zopd_rct_bil_log_update-zcreatedat       = <zhims_i_opd_rcpt_update>-zcreatedat.
*            ls_zopd_rct_bil_log_update-zchngdby         = sy-uname.
*            ls_zopd_rct_bil_log_update-changing_operation = 'UPDATE'.
*            ls_zopd_rct_bil_log_update-zchangeat        = systime_local.
*            ls_zopd_rct_bil_log_update-zllastchanged    = <zhims_i_opd_rcpt_update>-zllastchanged.
*            ls_zopd_rct_bil_log_update-zlastchanged     = <zhims_i_opd_rcpt_update>-zlastchanged.
*
*            APPEND ls_zopd_rct_bil_log_update TO zopd_rpt_bil_log_update.
*          ENDLOOP.
*          IF zopd_rpt_bil_log_update IS NOT INITIAL.
*            INSERT zopd_rct_bil_log FROM TABLE @zopd_rpt_bil_log_update.
*          ENDIF.
*        ELSEIF  delete-zhims_i_opd_rcpt IS NOT INITIAL.
*          CLEAR: ls_zopd_rct_bil_log_update.
*          zopd_rcpt_bill = CORRESPONDING #( delete-zhims_i_opd_rcpt ).
*          LOOP AT zopd_rcpt_bill ASSIGNING FIELD-SYMBOL(<zhims_i_opd_rcpt_delete>).
*
*            ls_zopd_rct_bil_log_update-logid            = lv_number.
*            ls_zopd_rct_bil_log_update-opd_bill         = <zhims_i_opd_rcpt_delete>-opd_bill.
*            ls_zopd_rct_bil_log_update-slno             = <zhims_i_opd_rcpt_delete>-slno.
*            ls_zopd_rct_bil_log_update-payer            = <zhims_i_opd_rcpt_delete>-payer.
*            ls_zopd_rct_bil_log_update-payeruhid        = <zhims_i_opd_rcpt_delete>-payeruhid.
*            ls_zopd_rct_bil_log_update-paymentmode      = <zhims_i_opd_rcpt_delete>-paymentmode.
*            ls_zopd_rct_bil_log_update-opdamount        = <zhims_i_opd_rcpt_delete>-opdamount.
*            ls_zopd_rct_bil_log_update-marchantbank     = <zhims_i_opd_rcpt_delete>-marchantbank.
*            ls_zopd_rct_bil_log_update-traceno          = <zhims_i_opd_rcpt_delete>-traceno.
*            ls_zopd_rct_bil_log_update-approvalcode     = <zhims_i_opd_rcpt_delete>-approvalcode.
*            ls_zopd_rct_bil_log_update-ecsno            = <zhims_i_opd_rcpt_delete>-ecsno.
*            ls_zopd_rct_bil_log_update-chequeno         = <zhims_i_opd_rcpt_delete>-chequeno.
*            ls_zopd_rct_bil_log_update-documentsno      = <zhims_i_opd_rcpt_delete>-documentsno.
*            ls_zopd_rct_bil_log_update-opddate          = <zhims_i_opd_rcpt_delete>-opddate.
*            ls_zopd_rct_bil_log_update-bank             = <zhims_i_opd_rcpt_delete>-bank.
*            ls_zopd_rct_bil_log_update-cuky             = <zhims_i_opd_rcpt_delete>-cuky.
*            ls_zopd_rct_bil_log_update-zcreatedby       = <zhims_i_opd_rcpt_delete>-zcreatedby.
*            ls_zopd_rct_bil_log_update-zcreatedat       = <zhims_i_opd_rcpt_delete>-zcreatedat.
*            ls_zopd_rct_bil_log_update-zchngdby         = sy-uname.
*            ls_zopd_rct_bil_log_update-changing_operation = 'DELETE'.
*            ls_zopd_rct_bil_log_update-zchangeat        = systime_local.
*            ls_zopd_rct_bil_log_update-zllastchanged    = <zhims_i_opd_rcpt_delete>-zllastchanged.
*            ls_zopd_rct_bil_log_update-zlastchanged     = <zhims_i_opd_rcpt_delete>-zlastchanged.
*
*            APPEND ls_zopd_rct_bil_log_update TO zopd_rpt_bil_log_delete.
*          ENDLOOP.
*          IF zopd_rpt_bil_log_delete IS NOT INITIAL.
*            INSERT zopd_rct_bil_log FROM TABLE @zopd_rpt_bil_log_delete.
*          ENDIF.
*        ENDIF.
*
*        """""""""""""""""""""""""""""""""""""""Z_service"""""""""""""""""""""""""""""""""""""""
*        IF  create-zhim_i_services IS NOT INITIAL.
*          zservices = CORRESPONDING #( create-zhim_i_services ).
*          LOOP AT zservices ASSIGNING FIELD-SYMBOL(<zhim_i_service_create>).
*
*            ls_zservices_log_update-logid             = lv_number.
*            ls_zservices_log_update-opd_id            = <zhim_i_service_create>-opd_id.
*            ls_zservices_log_update-slno              = <zhim_i_service_create>-slno.
*            ls_zservices_log_update-payer             = <zhim_i_service_create>-payer.
*            ls_zservices_log_update-payeruhid         = <zhim_i_service_create>-payeruhid.
*            ls_zservices_log_update-so                = <zhim_i_service_create>-so.
*            ls_zservices_log_update-soitem            = <zhim_i_service_create>-soitem.
*            ls_zservices_log_update-patient_id        = <zhim_i_service_create>-patient_id.
*            ls_zservices_log_update-ser_pack          = <zhim_i_service_create>-ser_pack.
*            ls_zservices_log_update-sermatnr          = <zhim_i_service_create>-sermatnr.
*            ls_zservices_log_update-sermtart          = <zhim_i_service_create>-sermtart.
*            ls_zservices_log_update-book_dt           = <zhim_i_service_create>-book_dt.
*            ls_zservices_log_update-cuky_field        = <zhim_i_service_create>-cuky_field.
*            ls_zservices_log_update-quanty            = <zhim_i_service_create>-quanty.
*            ls_zservices_log_update-quan              = <zhim_i_service_create>-quan.
*            ls_zservices_log_update-charge            = <zhim_i_service_create>-charge.
*            ls_zservices_log_update-disc              = <zhim_i_service_create>-disc.
*            ls_zservices_log_update-amount            = <zhim_i_service_create>-amount.
*            ls_zservices_log_update-doctor_pymt       = <zhim_i_service_create>-doctor_pymt.
*            ls_zservices_log_update-totaldoc_pymt     = <zhim_i_service_create>-totaldoc_pymt.
*            ls_zservices_log_update-doctorname        = <zhim_i_service_create>-doctorname.
*            ls_zservices_log_update-doctorid          = <zhim_i_service_create>-doctorid.
*            ls_zservices_log_update-remarks           = <zhim_i_service_create>-remarks.
*            ls_zservices_log_update-cancel_rsn        = <zhim_i_service_create>-cancel_rsn.
*            ls_zservices_log_update-refundstatus      = <zhim_i_service_create>-refundstatus.
*            ls_zservices_log_update-refundedby        = <zhim_i_service_create>-refundedby.
*            ls_zservices_log_update-refunddate        = <zhim_i_service_create>-refunddate.
*            ls_zservices_log_update-zllastchanged     = <zhim_i_service_create>-zllastchanged.
*            ls_zservices_log_update-changing_operation = 'CREATE'.
*            ls_zservices_log_update-zlastchanged      = <zhim_i_services_create>-zlastchanged.
*            ls_zservices_log_update-zlastchangedat    = systime_local.
*
*            APPEND ls_zservices_log_update TO zservices_log_create.
*          ENDLOOP.
*          IF zservices_log_create IS NOT INITIAL.
*            INSERT zservices_log FROM TABLE @zservices_log_create.
*          ENDIF.
*
*        ELSEIF  update-zhim_i_services IS NOT INITIAL.
*          zservices = CORRESPONDING #( update-zhim_i_services ).
*          LOOP AT zservices ASSIGNING FIELD-SYMBOL(<zservices_log_update>).
*
*            ls_zservices_log_update-logid             = lv_number.
*            ls_zservices_log_update-opd_id            = <zservices_log_update>-opd_id.
*            ls_zservices_log_update-slno              = <zservices_log_update>-slno.
*            ls_zservices_log_update-payer             = <zservices_log_update>-payer.
*            ls_zservices_log_update-payeruhid         = <zservices_log_update>-payeruhid.
*            ls_zservices_log_update-so                = <zservices_log_update>-so.
*            ls_zservices_log_update-soitem            = <zservices_log_update>-soitem.
*            ls_zservices_log_update-patient_id        = <zservices_log_update>-patient_id.
*            ls_zservices_log_update-ser_pack          = <zservices_log_update>-ser_pack.
*            ls_zservices_log_update-sermatnr          = <zservices_log_update>-sermatnr.
*            ls_zservices_log_update-sermtart          = <zservices_log_update>-sermtart.
*            ls_zservices_log_update-book_dt           = <zservices_log_update>-book_dt.
*            ls_zservices_log_update-cuky_field        = <zservices_log_update>-cuky_field.
*            ls_zservices_log_update-quanty            = <zservices_log_update>-quanty.
*            ls_zservices_log_update-quan              = <zservices_log_update>-quan.
*            ls_zservices_log_update-charge            = <zservices_log_update>-charge.
*            ls_zservices_log_update-disc              = <zservices_log_update>-disc.
*            ls_zservices_log_update-amount            = <zservices_log_update>-amount.
*            ls_zservices_log_update-doctor_pymt       = <zservices_log_update>-doctor_pymt.
*            ls_zservices_log_update-totaldoc_pymt     = <zservices_log_update>-totaldoc_pymt.
*            ls_zservices_log_update-doctorname        = <zservices_log_update>-doctorname.
*            ls_zservices_log_update-doctorid          = <zservices_log_update>-doctorid.
*            ls_zservices_log_update-remarks           = <zservices_log_update>-remarks.
*            ls_zservices_log_update-cancel_rsn        = <zservices_log_update>-cancel_rsn.
*            ls_zservices_log_update-refundstatus      = <zservices_log_update>-refundstatus.
*            ls_zservices_log_update-refundedby        = <zservices_log_update>-refundedby.
*            ls_zservices_log_update-refunddate        = <zservices_log_update>-refunddate.
*            ls_zservices_log_update-zllastchanged     = <zservices_log_update>-zllastchanged.
*            ls_zservices_log_update-changing_operation = 'UPDATE'.
*            ls_zservices_log_update-zlastchanged      = <zservices_log_update>-zlastchanged.
*            ls_zservices_log_update-zlastchangedat    = systime_local.
*
*
*
*            APPEND ls_zservices_log_update TO zservices_log_update.
*          ENDLOOP.
*          IF zservices_log_update IS NOT INITIAL.
*            INSERT zservices_log FROM TABLE @zservices_log_update.
*          ENDIF.
*
*
*
*        ELSEIF  delete-zhim_i_services IS NOT INITIAL.
*          CLEAR: ls_zservices_log_update.
*          zservices = CORRESPONDING #( delete-zhim_i_services ).
*          LOOP AT zservices ASSIGNING FIELD-SYMBOL(<zservices_log_delete>).
*
*
*
*            ls_zservices_log_update-logid             = lv_number.
*            ls_zservices_log_update-opd_id            = <zservices_log_delete>-opd_id.
*            ls_zservices_log_update-slno              = <zservices_log_delete>-slno.
*            ls_zservices_log_update-payer             = <zservices_log_delete>-payer.
*            ls_zservices_log_update-payeruhid         = <zservices_log_delete>-payeruhid.
*            ls_zservices_log_update-so                = <zservices_log_delete>-so.
*            ls_zservices_log_update-soitem            = <zservices_log_delete>-soitem.
*            ls_zservices_log_update-patient_id        = <zservices_log_delete>-patient_id.
*            ls_zservices_log_update-ser_pack          = <zservices_log_delete>-ser_pack.
*            ls_zservices_log_update-sermatnr          = <zservices_log_delete>-sermatnr.
*            ls_zservices_log_update-sermtart          = <zservices_log_delete>-sermtart.
*            ls_zservices_log_update-book_dt           = <zservices_log_delete>-book_dt.
*            ls_zservices_log_update-cuky_field        = <zservices_log_delete>-cuky_field.
*            ls_zservices_log_update-quanty            = <zservices_log_delete>-quanty.
*            ls_zservices_log_update-quan              = <zservices_log_delete>-quan.
*            ls_zservices_log_update-charge            = <zservices_log_delete>-charge.
*            ls_zservices_log_update-disc              = <zservices_log_delete>-disc.
*            ls_zservices_log_update-amount            = <zservices_log_delete>-amount.
*            ls_zservices_log_update-doctor_pymt       = <zservices_log_delete>-doctor_pymt.
*            ls_zservices_log_update-totaldoc_pymt     = <zservices_log_delete>-totaldoc_pymt.
*            ls_zservices_log_update-doctorname        = <zservices_log_delete>-doctorname.
*            ls_zservices_log_update-doctorid          = <zservices_log_delete>-doctorid.
*            ls_zservices_log_update-remarks           = <zservices_log_delete>-remarks.
*            ls_zservices_log_update-cancel_rsn        = <zservices_log_delete>-cancel_rsn.
*            ls_zservices_log_update-refundstatus      = <zservices_log_delete>-refundstatus.
*            ls_zservices_log_update-refundedby        = <zservices_log_delete>-refundedby.
*            ls_zservices_log_update-refunddate        = <zservices_log_delete>-refunddate.
*            ls_zservices_log_update-zllastchanged     = <zservices_log_delete>-zllastchanged.
*            ls_zservices_log_update-changing_operation = 'DELETE'.
*            ls_zservices_log_update-zlastchanged      = <zservices_log_delete>-zlastchanged.
*            ls_zservices_log_update-zlastchangedat    = systime_local.
*
*
*
*            APPEND ls_zservices_log_update TO zservices_log_delete.
*          ENDLOOP.
*          IF zclinic_book_log_delete IS NOT INITIAL.
*            INSERT zservices_log FROM TABLE @zservices_log_delete.
*          ENDIF.
*        ENDIF.
*
*      ENDIF.
*
**********************************************
*
*      IF  delete-zhims_i_opd_bill IS NOT INITIAL.
*
*
*
*
*
*        """"""""""""""""""""ZCLINIC""""""""""""""""""""""
*        IF delete-zhims_i_clinicz_book IS NOT INITIAL.
*          CLEAR: ls_zclinic_book_log_update.
*          zclinic_book = CORRESPONDING #( delete-zhims_i_clinicz_book ).
*          LOOP AT zclinic_book ASSIGNING FIELD-SYMBOL(<zhims_i_opdzclinic_delete>).
*
*            ls_zclinic_book_log_update-logid              = lv_number.
*            ls_zclinic_book_log_update-opd_id             = <zhims_i_opdzclinic_delete>-opd_id.
*            ls_zclinic_book_log_update-slno               = <zhims_i_opdzclinic_delete>-slno.
*            ls_zclinic_book_log_update-payer              = <zhims_i_opdzclinic_delete>-payer.
*            ls_zclinic_book_log_update-payeruhid          = <zhims_i_opdzclinic_delete>-payeruhid.
*            ls_zclinic_book_log_update-docmatnr           = <zhims_i_opdzclinic_delete>-docmatnr.
*            ls_zclinic_book_log_update-so                 = <zhims_i_opdzclinic_delete>-so.
*            ls_zclinic_book_log_update-soitem             = <zhims_i_opdzclinic_delete>-soitem.
*            ls_zclinic_book_log_update-patient_id         = <zhims_i_opdzclinic_delete>-patient_id.
*            ls_zclinic_book_log_update-booking_type       = <zhims_i_opdzclinic_delete>-booking_type.
*            ls_zclinic_book_log_update-book_cat           = <zhims_i_opdzclinic_delete>-book_cat.
*            ls_zclinic_book_log_update-book_date          = <zhims_i_opdzclinic_delete>-book_date.
*            ls_zclinic_book_log_update-week_days          = <zhims_i_opdzclinic_delete>-week_days.
*            ls_zclinic_book_log_update-spec               = <zhims_i_opdzclinic_delete>-spec.
*            ls_zclinic_book_log_update-doctype            = <zhims_i_opdzclinic_delete>-doctype.
*            ls_zclinic_book_log_update-docname            = <zhims_i_opdzclinic_delete>-docname.
*            ls_zclinic_book_log_update-doctorid           = <zhims_i_opdzclinic_delete>-doctorid.
*            ls_zclinic_book_log_update-clinic_type        = <zhims_i_opdzclinic_delete>-clinic_type.
*            ls_zclinic_book_log_update-doctor_slot        = <zhims_i_opdzclinic_delete>-doctor_slot.
*            ls_zclinic_book_log_update-tele_book_id       = <zhims_i_opdzclinic_delete>-tele_book_id.
*            ls_zclinic_book_log_update-cuky_field         = <zhims_i_opdzclinic_delete>-cuky_field.
*            ls_zclinic_book_log_update-amount             = <zhims_i_opdzclinic_delete>-amount.
*            ls_zclinic_book_log_update-charge             = <zhims_i_opdzclinic_delete>-charge.
*            ls_zclinic_book_log_update-disc               = <zhims_i_opdzclinic_delete>-disc.
*            ls_zclinic_book_log_update-doctor_pymt        = <zhims_i_opdzclinic_delete>-doctor_pymt.
*            ls_zclinic_book_log_update-remarks            = <zhims_i_opdzclinic_delete>-remarks.
*            ls_zclinic_book_log_update-cancel_rsn         = <zhims_i_opdzclinic_delete>-cancel_rsn.
*            ls_zclinic_book_log_update-refundstatus       = <zhims_i_opdzclinic_delete>-refundstatus.
*            ls_zclinic_book_log_update-refundedby         = <zhims_i_opdzclinic_delete>-refundedby.
*            ls_zclinic_book_log_update-refunddate         = <zhims_i_opdzclinic_delete>-refunddate.
*            ls_zclinic_book_log_update-zchangedby         = sy-uname.
*            ls_zclinic_book_log_update-zchangeat          = systime_local.
*            ls_zclinic_book_log_update-changing_operation = 'DELETE'.
*            ls_zclinic_book_log_update-llastchanged      = <zhims_i_opdzclinic_delete>-llastchanged.
*            ls_zclinic_book_log_update-zlastchanged      = <zhims_i_opdzclinic_delete>-zlastchanged.
*
*
*            APPEND ls_zclinic_book_log_update TO zclinic_book_log_delete.
*          ENDLOOP.
*          IF zclinic_book_log_delete IS NOT INITIAL.
*            INSERT zclinic_book_log FROM TABLE @zclinic_book_log_delete.
*          ENDIF.
*        ENDIF.
*
*        """""""""""""""""""""""OPD RCPT""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
*        IF  delete-zhims_i_opd_rcpt IS NOT INITIAL.
*          CLEAR: ls_zopd_rct_bil_log_update.
*          zopd_rcpt_bill = CORRESPONDING #( delete-zhims_i_opd_rcpt ).
*          LOOP AT zopd_rcpt_bill ASSIGNING FIELD-SYMBOL(<zhims_i_opd_rcp_delete>).
*
*            ls_zopd_rct_bil_log_update-logid            = lv_number.
*            ls_zopd_rct_bil_log_update-opd_bill         = <zhims_i_opd_rcp_delete>-opd_bill.
*            ls_zopd_rct_bil_log_update-slno             = <zhims_i_opd_rcp_delete>-slno.
*            ls_zopd_rct_bil_log_update-payer            = <zhims_i_opd_rcp_delete>-payer.
*            ls_zopd_rct_bil_log_update-payeruhid        = <zhims_i_opd_rcp_delete>-payeruhid.
*            ls_zopd_rct_bil_log_update-paymentmode      = <zhims_i_opd_rcp_delete>-paymentmode.
*            ls_zopd_rct_bil_log_update-opdamount        = <zhims_i_opd_rcp_delete>-opdamount.
*            ls_zopd_rct_bil_log_update-marchantbank     = <zhims_i_opd_rcp_delete>-marchantbank.
*            ls_zopd_rct_bil_log_update-traceno          = <zhims_i_opd_rcp_delete>-traceno.
*            ls_zopd_rct_bil_log_update-approvalcode     = <zhims_i_opd_rcp_delete>-approvalcode.
*            ls_zopd_rct_bil_log_update-ecsno            = <zhims_i_opd_rcp_delete>-ecsno.
*            ls_zopd_rct_bil_log_update-chequeno         = <zhims_i_opd_rcp_delete>-chequeno.
*            ls_zopd_rct_bil_log_update-documentsno      = <zhims_i_opd_rcp_delete>-documentsno.
*            ls_zopd_rct_bil_log_update-opddate          = <zhims_i_opd_rcp_delete>-opddate.
*            ls_zopd_rct_bil_log_update-bank             = <zhims_i_opd_rcp_delete>-bank.
*            ls_zopd_rct_bil_log_update-cuky             = <zhims_i_opd_rcp_delete>-cuky.
*            ls_zopd_rct_bil_log_update-zcreatedby       = <zhims_i_opd_rcp_delete>-zcreatedby.
*            ls_zopd_rct_bil_log_update-zcreatedat       = <zhims_i_opd_rcp_delete>-zcreatedat.
*            ls_zopd_rct_bil_log_update-zchngdby         = sy-uname.
*            ls_zopd_rct_bil_log_update-changing_operation = 'DELETE'.
*            ls_zopd_rct_bil_log_update-zchangeat        = systime_local.
*            ls_zopd_rct_bil_log_update-zllastchanged    = <zhims_i_opd_rcp_delete>-zllastchanged.
*            ls_zopd_rct_bil_log_update-zlastchanged     = <zhims_i_opd_rcp_delete>-zlastchanged.
*
*
*            APPEND ls_zopd_rct_bil_log_update TO zopd_rpt_bil_log_delete.
*          ENDLOOP.
*          IF zopd_rpt_bil_log_delete IS NOT INITIAL.
*            INSERT zopd_rct_bil_log FROM TABLE @zopd_rpt_bil_log_delete.
*          ENDIF.
*        ENDIF.
*
*        """"""""""""""""""""""""Zservice"""""""""""""""""""""""""""""""""""""""""""
*        IF  delete-zhim_i_services IS NOT INITIAL.
*          CLEAR: ls_zservices_log_update.
*          zservices = CORRESPONDING #( delete-zhim_i_services ).
*          LOOP AT zservices ASSIGNING FIELD-SYMBOL(<zservice_log_delete>).
*
*
*            ls_zservices_log_update-logid             = lv_number.
*            ls_zservices_log_update-opd_id            = <zservice_log_delete>-opd_id.
*            ls_zservices_log_update-slno              = <zservice_log_delete>-slno.
*            ls_zservices_log_update-payer             = <zservice_log_delete>-payer.
*            ls_zservices_log_update-payeruhid         = <zservice_log_delete>-payeruhid.
*            ls_zservices_log_update-so                = <zservice_log_delete>-so.
*            ls_zservices_log_update-soitem            = <zservice_log_delete>-soitem.
*            ls_zservices_log_update-patient_id        = <zservice_log_delete>-patient_id.
*            ls_zservices_log_update-ser_pack          = <zservice_log_delete>-ser_pack.
*            ls_zservices_log_update-sermatnr          = <zservice_log_delete>-sermatnr.
*            ls_zservices_log_update-sermtart          = <zservice_log_delete>-sermtart.
*            ls_zservices_log_update-book_dt           = <zservice_log_delete>-book_dt.
*            ls_zservices_log_update-cuky_field        = <zservice_log_delete>-cuky_field.
*            ls_zservices_log_update-quanty            = <zservice_log_delete>-quanty.
*            ls_zservices_log_update-quan              = <zservice_log_delete>-quan.
*            ls_zservices_log_update-charge            = <zservice_log_delete>-charge.
*            ls_zservices_log_update-disc              = <zservice_log_delete>-disc.
*            ls_zservices_log_update-amount            = <zservice_log_delete>-amount.
*            ls_zservices_log_update-doctor_pymt       = <zservice_log_delete>-doctor_pymt.
*            ls_zservices_log_update-totaldoc_pymt     = <zservice_log_delete>-totaldoc_pymt.
*            ls_zservices_log_update-doctorname        = <zservice_log_delete>-doctorname.
*            ls_zservices_log_update-doctorid          = <zservice_log_delete>-doctorid.
*            ls_zservices_log_update-remarks           = <zservice_log_delete>-remarks.
*            ls_zservices_log_update-cancel_rsn        = <zservice_log_delete>-cancel_rsn.
*            ls_zservices_log_update-refundstatus      = <zservice_log_delete>-refundstatus.
*            ls_zservices_log_update-refundedby        = <zservice_log_delete>-refundedby.
*            ls_zservices_log_update-refunddate        = <zservice_log_delete>-refunddate.
*            ls_zservices_log_update-zllastchanged     = <zservice_log_delete>-zllastchanged.
*            ls_zservices_log_update-changing_operation = 'DELETE'.
*            ls_zservices_log_update-zlastchanged      = <zservice_log_delete>-zlastchanged.
*            ls_zservices_log_update-zlastchangedat    = systime_local.
*
*
*            APPEND ls_zservices_log_update TO zservices_log_delete.
*          ENDLOOP.
*          IF zclinic_book_log_delete IS NOT INITIAL.
*            INSERT zservices_log FROM TABLE @zservices_log_delete.
*          ENDIF.
*        ENDIF.
*      ENDIF.
*    ENDIF.
  ENDMETHOD.

ENDCLASS.
