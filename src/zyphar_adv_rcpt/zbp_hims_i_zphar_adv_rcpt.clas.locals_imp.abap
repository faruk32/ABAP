CLASS lhc_zhims_i_zphar_adv_rcpt_ite DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS sysdatechild FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_adv_rcpt_item~sysdatechild.
    METHODS phar_adv_receipt FOR DETERMINE ON SAVE
      IMPORTING keys FOR zhims_i_zphar_adv_rcpt_item~phar_adv_receipt.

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

CLASS lhc_zhims_i_zphar_adv_rcpt_ite IMPLEMENTATION.

  METHOD sysdatechild.
    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
    READ ENTITY IN LOCAL MODE
     zhims_i_zphar_adv_rcpt_item
     ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(items).

*  LOOP AT items into data(item).
    MODIFY ENTITY IN LOCAL MODE
        zhims_i_zphar_adv_rcpt_item
        UPDATE FIELDS ( zdate )
        WITH VALUE #( FOR item IN items  (
                %key = item-%key
                %is_draft = item-%is_draft
                billno = item-billno
                zpatientid = item-zpatientid
                itemno = item-itemno
                advrcptno = item-advrcptno
                zdate = valid_date

             %control = VALUE #(
                zdate    = if_abap_behv=>mk-on

               ) ) ).

*   ENDLOOP.

  ENDMETHOD.

  METHOD phar_adv_receipt.
**********************************************************************

    TYPES: BEGIN OF ty_phar_rfnd,
             ref_no    TYPE zdoc_no,
             pat_name  TYPE zpatient_name,
             pat_code  TYPE zpatient_id,
             bill_no   TYPE zadm_id,
             ref_date  TYPE zvdate,
             ref_time  TYPE ztime,
             rec_amt   TYPE zamount,
             pay_ty    TYPE zpaymnt_mode,
             mer_bank  TYPE zmerchant_bank,
             tid       TYPE c LENGTH 10,
             auth_code TYPE c LENGTH 10,
             Amount_word TYPE c LENGTH 100,
           END OF ty_phar_rfnd.


    DATA: wa_phar_rfnd TYPE ty_phar_rfnd.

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

    READ ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_adv_rcpt
    ALL FIELDS
    WITH CORRESPONDING #(  keys )
    RESULT DATA(it_phar_adv_pdf).
    READ ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
    ENTITY zhims_i_zphar_adv_rcpt BY \_ph_adv_rcpt_itm
    ALL FIELDS
    WITH CORRESPONDING #( it_phar_adv_pdf )
    RESULT DATA(it_bill_pdf).
    .

    LOOP AT it_phar_adv_pdf ASSIGNING FIELD-SYMBOL(<fs_phar_adv_pdf>).
      SELECT SINGLE zfname, zmname, zlname FROM zpatient_reg
        WHERE customerid EQ @<fs_phar_adv_pdf>-zpatientid INTO ( @DATA(lv_fname), @DATA(lv_mname), @DATA(lv_lname)  ).

      CONCATENATE lv_fname lv_mname lv_lname INTO wa_phar_rfnd-pat_name SEPARATED BY space.

      wa_phar_rfnd-ref_no = <fs_phar_adv_pdf>-billno.
      wa_phar_rfnd-pat_code = <fs_phar_adv_pdf>-zpatientid.
      wa_phar_rfnd-ref_date = <fs_phar_adv_pdf>-zdate.
      wa_phar_rfnd-ref_time = <fs_phar_adv_pdf>-ztime.



    ENDLOOP.

    IF it_bill_pdf IS NOT INITIAL.


      LOOP AT it_bill_pdf ASSIGNING FIELD-SYMBOL(<fs_bill_pdf>).

        wa_phar_rfnd-pay_ty = <fs_bill_pdf>-zpaymntmode.
        wa_phar_rfnd-auth_code = <fs_bill_pdf>-apprvlcode.
        wa_phar_rfnd-mer_bank = <fs_bill_pdf>-zbank.
        wa_phar_rfnd-tid = <fs_bill_pdf>-traceno.
        wa_phar_rfnd-rec_amt = <fs_bill_pdf>-Zamt.


      ENDLOOP.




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
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_ADV_RECEIPT' ).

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
          DATA(lo_http_destination3_rcpt) =
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZPHARMACY_ADV_RECEIPT/templates/ZPHARMACY_ADV_RECEIPT' ).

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

      CALL TRANSFORMATION zpharmacy_adv_receipt SOURCE root = wa_phar_rfnd  RESULT XML lo_xml_conv2.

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

      <fs_phar_adv_pdf>-attachment = lv_pdf_rcpt.
      <fs_phar_adv_pdf>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE <fs_phar_adv_pdf>-BillNo '.PDF' INTO <fs_phar_adv_pdf>-filename.

      MODIFY ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
      ENTITY zhims_i_zphar_adv_rcpt
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_phar_adv_pdf )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).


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

ENDCLASS.

CLASS lhc_zhims_i_zphar_adv_rcpt DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zphar_adv_rcpt RESULT result.
    METHODS setsysdateheader FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zphar_adv_rcpt~setsysdateheader.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zphar_adv_rcpt RESULT result.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zphar_adv_rcpt~print RESULT result.

*      METHODS EARLYNUMBERING FOR DETERMINE ON SAVE
*      IMPORTING KEYS FOR ZHIMS_I_ZPHAR_ADV_RCPT~EARLYNUMBERING.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_adv_rcpt.

    METHODS earlynumbering_cba_child FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zphar_adv_rcpt\_ph_adv_rcpt_itm.

ENDCLASS.

CLASS lhc_zhims_i_zphar_adv_rcpt IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_cba_child.
    SELECT itemno AS itemno, zpatientid AS patientid , billno AS billno , advrcptno AS advrcptno FROM zphar_adv_rcptid
     FOR ALL ENTRIES IN @entities
     WHERE billno = @entities-billno
     AND zpatientid = @entities-zpatientid
     AND advrcptno = @entities-advrcptno
      INTO TABLE @DATA(lt_tab).

    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .

      SELECT MAX( itemno ) FROM @lt_tab AS itemkeys
       WHERE billno = @ls_final_key-billno
       AND patientid = @ls_final_key-zpatientid
       AND advrcptno = @ls_final_key-advrcptno
       INTO @DATA(lv_itemno).

      LOOP AT ls_final_key-%target INTO DATA(ls_item).

        lv_itemno += 1.

        ls_item-itemno = lv_itemno.
        ls_item-billno = ls_final_key-billno.
        ls_item-zpatientid = ls_final_key-zpatientid.
        ls_item-advrcptno = ls_final_key-advrcptno.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_zphar_adv_rcpt_item.

      ENDLOOP.


    ENDLOOP.
  ENDMETHOD.



  METHOD setsysdateheader.
    DATA :mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zphar_adv_rcpt, "response parameters
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zphar_adv_rcpt,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zphar_adv_rcpt.

    DATA(valid_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(valid_time).

    READ ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
ENTITY zhims_i_zphar_adv_rcpt  ALL FIELDS
WITH CORRESPONDING #( keys )
RESULT DATA(rcpts)
FAILED DATA(read_failed).


    MODIFY ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
   ENTITY zhims_i_zphar_adv_rcpt

 UPDATE
 FIELDS ( zdate ztime ) WITH
   VALUE #(  FOR rcpt  IN rcpts (
                 %key     = rcpt-%key
                 %is_draft = rcpt-%is_draft

                 billno = rcpt-billno
                 zpatientid = rcpt-zpatientid
                 advrcptno = rcpt-advrcptno
                 zdate = valid_date
                 ztime = valid_time
              %control = VALUE #(
                 zdate    = if_abap_behv=>mk-on
                 ztime    = if_abap_behv=>mk-on
                ) ) )
   MAPPED mapped_resp
   FAILED failed_resp
   REPORTED  reported_resp.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zphar_adv_rcpt FIELDS MAX( advrcptno ) INTO @DATA(id_max).
    SELECT SINGLE FROM zphar_adv_rcptdt FIELDS MAX( advrcptno ) INTO @DATA(id_max1).

    LOOP AT entities INTO DATA(entity).



      IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
        id_max = id_max1.
        id_max += 1.
      ELSE.
        id_max += 1.
      ENDIF.

      entity-advrcptno =  id_max.
      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
      TO mapped-zhims_i_zphar_adv_rcpt.
    ENDLOOP.
  ENDMETHOD.

*  METHOD EARLYNUMBERING.
*     SELECT SINGLE FROM zphar_adv_rcpt FIELDS MAX( advrcptno ) INTO @DATA(id_max).
*    SELECT SINGLE FROM zphar_adv_rcptdt FIELDS MAX( advrcptno ) INTO @DATA(id_max1).
*    READ ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
*    ENTITY zhims_i_zphar_adv_rcpt  ALL FIELDS
*    WITH CORRESPONDING #( keys )
*    RESULT DATA(rcpts)
*    FAILED DATA(read_failed).
*    LOOP AT rcpts INTO DATA(rcpt).
*    IF id_max1 IS NOT INITIAL AND id_max1 GT id_max.
*          id_max = id_max1.
*          id_max += 1.
*        ELSE.
*          id_max += 1.
*        ENDIF.
*    MODIFY ENTITIES OF zhims_i_zphar_adv_rcpt IN LOCAL MODE
*   ENTITY zhims_i_zphar_adv_rcpt
*
* UPDATE
* FIELDS ( Zdate Ztime ) WITH
*   VALUE #( (
*                 %key     = rcpt-%key
*                 %is_draft = rcpt-%is_draft
*                 BillNo = rcpt-BillNo
*                 ZpatientId = rcpt-ZpatientId
*                 Advrcptno = id_max
*              %control = VALUE #(
*                 Advrcptno    = if_abap_behv=>mk-on
*
*                ) ) ).
*
*   ENDLOOP.
*
*    ENDMETHOD.

  METHOD get_instance_features.
  ENDMETHOD.

  METHOD print.

*    READ ENTITIES OF ZHIMS_I_ZPHAR_ADV_RCPT IN LOCAL MODE
*  ENTITY ZHIMS_I_ZPHAR_ADV_RCPT  ALL FIELDS
*  WITH CORRESPONDING #( KEYS )
*  RESULT DATA(RCPTS)
*  FAILED DATA(READ_FAILED).
*
***********************************************************************
**           "Generate XML Data || By Pritam [Started here ]
***********************************************************************
**    TYPES: BEGIN OF TY_XML,
***            "Header---
**             PATIENTID    TYPE ZPATIENT_ID,
**             BILLNO       TYPE ZADM_ID,
**             PAYDATE      TYPE ZADM_DATE,
**             PAYTIME      TYPE ZADM_TIME,
**             BILLAMOUNT   TYPE ZOPD_RCPT_HD-BILLAMOUNT,
**             DUEAMOUNT    TYPE ZOPD_RCPT_HD-DUEAMOUNT,
**             RECEAMOUNT   TYPE ZOPD_RCPT_HD-RECEAMOUNT,
**             CUKY         TYPE ZOPD_RCPT_HD-CUKY,
**             REASON       TYPE ZREVSL_RESN,
***             "Item---
**             RECEIPTNO    TYPE ZRECEIPT_NO,
**             SLNO         TYPE ZOPD_RCPT_ITEM-SLNO,
**             PAYMENTMODE  TYPE ZPAY_MODE,
**             OPDAMOUNT    TYPE ZAMOUNT,
**             MARCHANTBANK TYPE ZMAR_BANK,
**             TRACENO      TYPE ZTRACE_NO,
**             APPROVALCODE TYPE ZAPPROVAL_CODE,
**             ECSNO        TYPE ZECS_NO,
**             CHEQUENO     TYPE ZCHEQUE_NO,
**             DOCUMENTSNO  TYPE ZDOC_NO,
**             OPDDATE      TYPE ZADM_DATE,
**             BANK         TYPE ZBANK,
**           END OF TY_XML.
*
*    TYPES: BEGIN OF TY_INTERNAL_XML,
*             XML_DATA TYPE STRING,
*           END OF TY_INTERNAL_XML.
*
**    DATA: IT_XML TYPE STANDARD TABLE OF TY_XML,
**          WA_XML TYPE TY_XML.
*
*    DATA: LT_INTERNAL_XML TYPE STANDARD TABLE OF STRING,
*          LS_INTERNAL_XML TYPE STRING.
**          lv_bill TYPE ZHIMS_I_ZPHAR_ADV_RCPT-BillNo.
*
*    DATA(ADV_RCPT_BILL_NO) = RCPTS[ 1 ]-BILLNO.
*    DATA(PATIENT_ID) = RCPTS[ 1 ]-ZPATIENTID.
*    DATA(ADVRCPTNO) = RCPTS[ 1 ]-ADVRCPTNO.
*    DATA(HDR_TAB) = 'ZPHAR_ADV_RCPT'.
*    DATA(ITM_TAB) = 'ZPHAR_ADV_RCPT_I'.
*
*    DATA(SYS_DATE) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_DATE( ).
*    DATA(SYS_TIME) = CL_ABAP_CONTEXT_INFO=>GET_SYSTEM_TIME( ).
*    DATA(SYS_USRNAME) = CL_ABAP_CONTEXT_INFO=>GET_USER_FORMATTED_NAME( ).
*
*    CLEAR: LT_INTERNAL_XML, LS_INTERNAL_XML.
**    LS_INTERNAL_XML-XML_DATA = '<form1>'.
*    LS_INTERNAL_XML = '<form1>'.
*    APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*
*    SELECT * FROM ZPHAR_ADV_RCPT
*    WHERE BILL_NO = @ADV_RCPT_BILL_NO
*    AND ZPATIENT_ID = @PATIENT_ID
*    AND ADVRCPTNO = @ADVRCPTNO
*    INTO TABLE @DATA(LT_PHAR_ADV_RCPT) .
*
*    SELECT * FROM ZPHAR_ADV_RCPT_I
*    FOR ALL ENTRIES IN @LT_PHAR_ADV_RCPT
*    WHERE BILL_NO = @LT_PHAR_ADV_RCPT-BILL_NO
*    AND ZPATIENT_ID = @LT_PHAR_ADV_RCPT-ZPATIENT_ID
*    AND ADVRCPTNO = @LT_PHAR_ADV_RCPT-ADVRCPTNO
*    INTO TABLE @DATA(LT_PHAR_ADV_RCPT_ITM).
*
*    LOOP AT LT_PHAR_ADV_RCPT_ITM INTO DATA(LS_PHAR_ADV_RCPT_ITM).
*      READ TABLE LT_PHAR_ADV_RCPT INTO DATA(LS_PHAR_ADV_RCPT)
*      WITH KEY BILL_NO = LS_PHAR_ADV_RCPT_ITM-BILL_NO
*      ZPATIENT_ID = LS_PHAR_ADV_RCPT_ITM-ZPATIENT_ID
*      ADVRCPTNO = LS_PHAR_ADV_RCPT_ITM-ADVRCPTNO.
*
*      CONCATENATE '<' 'Receipt_No' '>' LS_PHAR_ADV_RCPT-ADVRCPTNO '</' 'Receipt_No' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Receipt_Date' '>' LS_PHAR_ADV_RCPT-ZDATE '</' 'Receipt_Date' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Receipt_Time' '>' LS_PHAR_ADV_RCPT-ZTIME  '</' 'Receipt_Time' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Patient_Name' '>' LS_PHAR_ADV_RCPT-ZPATIENT_NAME  '</' 'Patient_Name' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Patient_Code' '>' LS_PHAR_ADV_RCPT-ZPATIENT_ID '</' 'Patient_Code' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
**      CONCATENATE '<' 'Receipt_Amt' '>' LS_PHAR_ADV_RCPT-RECPT_AMT '</' 'Receipt_Amt' '>' INTO LS_INTERNAL_XML.
**      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
**      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Refunded_To' '>' LS_PHAR_ADV_RCPT-ZPATIENT_NAME '</' 'Refunded_To' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Refunded_By' '>' SYS_USRNAME '</' 'Refunded_By' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Merchant_Bank' '>' LS_PHAR_ADV_RCPT_ITM-ZMERCHANT_BANK '</' 'Merchant_Bank' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Trace_No' '>' LS_PHAR_ADV_RCPT_ITM-TRACE_NO '</' 'Trace_No' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Auth_Code' '>' '</' 'Auth_Code' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
*      CONCATENATE '<' 'Date' '>' SYS_DATE '</' 'Date' '>' INTO LS_INTERNAL_XML.
*      APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*      CLEAR LS_INTERNAL_XML.
**CONCATENATE '<' 'Rec_amt' '>' LS_OPD_RCPT_BILL-OPDAMOUNT '</' 'Rec_amt' '>' into ls_internal_xml-XML_DATA.
**CONCATENATE '<' 'Due_amt' '>' LS_OPD_RCPT_HDR-DUEAMOUNT '</' 'Due_amt' '>' INTO LS_INTERNAL_XML-XML_DATA.
**CONCATENATE '<' 'Bill_no' '>' LS_OPD_RCPT_HDR-Bill_no '</' 'Bill_no' '>' into ls_internal_xml-XML_DATA.
*
*    ENDLOOP.
*
*    LS_INTERNAL_XML = '</form1>'.
*    APPEND LS_INTERNAL_XML TO LT_INTERNAL_XML.
*
***********************************************************************
**           "Generate XML Data || By Pritam [Ended here ]
***********************************************************************
*
*
***********************************************************************
**"Call PDF || By Pritam [Started here ]
***********************************************************************
*    DATA: LS_COOKIES TYPE IF_WEB_HTTP_REQUEST=>COOKIES .
*    DATA: BASE64ENCODER TYPE REF TO CL_WEB_HTTP_UTILITY.
*    DATA(DEMO_MODE) = ABAP_FALSE.
*
*    DATA HTTP_HEADER_FIELDS  TYPE IF_WEB_HTTP_REQUEST=>NAME_VALUE_PAIRS  .
*    DATA TPUSER TYPE STRING.
*    DATA TPPASSWORD TYPE STRING.
*
**    TPUSER = 'sandip.pathak@desunhospital.com'.
**    TPPASSWORD = 'DesunHana@2025'.
*    HTTP_HEADER_FIELDS = VALUE #( ( NAME = 'token_type' VALUE = 'bearer' )
**                                  ( NAME = IF_WEB_HTTP_HEADER=>CONTENT_TYPE VALUE =  |application/json|  )
*                                  ( NAME = 'x-csrf-token' VALUE = 'fetch' )
**(  name = 'DataServiceVer7sion' value = '2.0' )
*                                  ).
**    DATA(SERVICE_RELATIVE_URL) = 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/YY1_ZPHARMACY_SALE'.
**    DATA(SERVICE_RELATIVE_URL) = 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials'.
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).
*        "SAP Help: https://help.sap.com/viewer/65de2977205c403bbc107264b8eccf4b/Cloud/en-US/f871712b816943b0ab5e04b60799e518.html
**        DATA(RELATIVE_URL) = |{ SERVICE_RELATIVE_URL }|.
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST) = LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = 'basic' )
**        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'token_type' VALUE = 'bearer' )
*         ) ).
**        CONDENSE RELATIVE_URL NO-GAPS.
*
*        " GET CSRF token
**        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_AUTHORIZATION_BASIC( I_USERNAME = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488'
*        I_PASSWORD = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' ).
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*
*        DATA(HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).  "--> works
*        DATA(HTTP_STATUS_CODE) = HTTP_RESPONSE->GET_STATUS( ).
*        DATA(X_CSRF_TOKEN) =  HTTP_RESPONSE->GET_HEADER_FIELD( 'x-csrf-token' ).
**        DATA(bearer) = HTTP_RESPONSE->GET_HEADER_FIELD( 'token_type' ).
*
*        DATA(COOKIES) = HTTP_RESPONSE->GET_COOKIES(  ).
*        DATA(HTTP_RESPONSE_BODY) =  HTTP_RESPONSE->GET_TEXT( ).
*
*        HTTP_HEADER_FIELDS = VALUE #( ( NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = |application/json| )
*                              ( NAME = 'x-csrf-token' VALUE =  X_CSRF_TOKEN )
**                                  ( name = 'authorization' value = tpcredentials )
*                              ).
*        LOOP AT COOKIES ASSIGNING FIELD-SYMBOL(<FS_COOKIES>).
*          LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST(  )->SET_COOKIE( I_NAME = <FS_COOKIES>-NAME I_PATH = <FS_COOKIES>-PATH I_VALUE = <FS_COOKIES>-VALUE
*                                                         I_DOMAIN = <FS_COOKIES>-DOMAIN I_EXPIRES = <FS_COOKIES>-EXPIRES I_SECURE = <FS_COOKIES>-SECURE ).
*        ENDLOOP.
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_HEADER_FIELDS( HTTP_HEADER_FIELDS ).
*
*        "set request method and execute request
*        DATA(LO_WEB_HTTP_RESPONSE) = LO_WEB_HTTP_CLIENT->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*        DATA(BEARER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( 'access_token' ).
*        DATA(LV_RESPONSE) = LO_WEB_HTTP_RESPONSE->GET_TEXT( ).
*        DATA(LV_HEADER) = LO_WEB_HTTP_RESPONSE->GET_HEADER_FIELD( I_NAME = 'access_token' ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    SPLIT LV_RESPONSE AT ',' INTO TABLE DATA(ITAB).
*
*    LOOP AT ITAB INTO DATA(LS_TAB).
*
*      IF SY-TABIX EQ 1.
*        SHIFT LS_TAB BY 17 PLACES LEFT.     "Deleting {"access_token":"
**        SHIFT LS_TAB by 1 places RIGHT.
*        DATA(W_LEN) = STRLEN( LS_TAB ).
*        W_LEN = W_LEN - 1.
**        subtract 1 from W_LEN.
*        DATA(LV_TOKEN) = LS_TAB+0(W_LEN).
**        DATA(Bearer_token) = 'Bearer' <token>
*        CONCATENATE 'Bearer' LV_TOKEN INTO DATA(BEARER_TOKEN) SEPARATED BY SPACE.
*
*      ENDIF.
*
*    ENDLOOP.
*    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main
**    OUT->WRITE( |response:  { LV_RESPONSE }| ).
*
***********************************************************************
**                           Call Adobe Form
***********************************************************************
*
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION2) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/YY1_ZPHARMACY_SALE' ).
*        "alternatively create HTTP destination via destination service
*        "cl_http_destination_provider=>create_by_cloud_destination( i_name = '<...>'
*        "                            i_service_instance_name = '<...>' )
*        "SAP Help: https://help.sap.com/viewer/65de2977205c403bbc107264b8eccf4b/Cloud/en-US/f871712b816943b0ab5e04b60799e518.html
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT2) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION2 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST2) = LO_WEB_HTTP_CLIENT2->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST2->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = IF_WEB_HTTP_HEADER=>AUTHORIZATION VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
**        (  NAME = 'Accept' VALUE = '*/*' )
**        (  NAME = 'Connection' VALUE = 'keep-alive' )
**        (  NAME = IF_WEB_HTTP_HEADER=>USER_AGENT VALUE = 'sb-5448df48-1d8b-4023-8a02-9b859fcaa967!b303703|ads-xsappname!b65488' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = IF_WEB_HTTP_HEADER=>ACCEPT VALUE = 'application/json' )
**        (  NAME = IF_WEB_HTTP_HEADER=>HOST VALUE = 'adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com' )
**        (  NAME = IF_WEB_HTTP_HEADER=> = ' ' )
*         ) ).
*
*        "set request method and execute request
*        DATA(LO_WEB_HTTP_RESPONSE2) = LO_WEB_HTTP_CLIENT2->EXECUTE( IF_WEB_HTTP_CLIENT=>GET ).
*        DATA(LV_RESPONSE2) = LO_WEB_HTTP_RESPONSE2->GET_TEXT( ).
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main
**    OUT->WRITE( |response:  { LV_RESPONSE2 }| ).
*
***********************************************************************
*    "Render PDF
***********************************************************************
*    TRY.
*        "create http destination by url; API endpoint for API sandbox
*        DATA(LO_HTTP_DESTINATION3) =
*             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/adsRender/pdf?templateSource=storageName&TraceLevel=1' ).
**             CL_HTTP_DESTINATION_PROVIDER=>CREATE_BY_URL( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/adsRender/pdf?TraceLevel=1&templateSource=storageName' ).
*        "alternatively create HTTP destination via destination service
*        "cl_http_destination_provider=>create_by_cloud_destination( i_name = '<...>'
*        "                            i_service_instance_name = '<...>' )
*        "SAP Help: https://help.sap.com/viewer/65de2977205c403bbc107264b8eccf4b/Cloud/en-US/f871712b816943b0ab5e04b60799e518.html
*
*        "create HTTP client by destination
*        DATA(LO_WEB_HTTP_CLIENT3) = CL_WEB_HTTP_CLIENT_MANAGER=>CREATE_BY_HTTP_DESTINATION( LO_HTTP_DESTINATION3 ) .
*
*        "adding headers
*        DATA(LO_WEB_HTTP_REQUEST3) = LO_WEB_HTTP_CLIENT3->GET_HTTP_REQUEST( ).
*        LO_WEB_HTTP_REQUEST3->SET_HEADER_FIELDS( VALUE #(
*        (  NAME = 'Authorization' VALUE = BEARER_TOKEN )
*        (  NAME = 'TPUSER' VALUE = 'sb-b924b7f4-d854-4c1d-b702-76fa16f90314!b303703|ads-xsappname!b65488' )
*        (  NAME = 'TPPASSWORD' VALUE = '067e266a-f22d-406e-966d-d68bff442dc7$e52Zq91IbnUxtS9FfyHGWrGp1Ma1gpL9fjvR5Co_7o8=' )
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
*        (  NAME = 'Accept' VALUE = 'application/json' )
*        (  NAME = 'Content-Type' VALUE = 'application/json' )
*         ) ).
*
*        TRY.
*            LO_WEB_HTTP_REQUEST3->SET_TEXT( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
*          CATCH  CX_WEB_MESSAGE_ERROR   INTO DATA(LX_MSG_ERROR).
**            OUT->WRITE( LX_MSG_ERROR->GET_LONGTEXT( ) ).
*        ENDTRY.
*        "set request method and execute request
*        TRY.
*            DATA(LO_WEB_HTTP_RESPONSE3) = LO_WEB_HTTP_CLIENT3->EXECUTE( IF_WEB_HTTP_CLIENT=>POST ).
*          CATCH CX_WEB_HTTP_CLIENT_ERROR  INTO DATA(LX_HTTPCLNT).
**            OUT->WRITE( LX_HTTPCLNT->GET_LONGTEXT(  ) ).
*        ENDTRY.
*        DATA(LV_RESPONSE3) = LO_WEB_HTTP_RESPONSE3->GET_TEXT( ).
**        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )
*
*      CATCH CX_HTTP_DEST_PROVIDER_ERROR CX_WEB_HTTP_CLIENT_ERROR CX_WEB_MESSAGE_ERROR.
*        "error handling
*    ENDTRY.
*
*    "uncomment the following line for console output; prerequisite: code snippet is implementation of if_oo_adt_classrun~main
**    OUT->WRITE( |response:  { LV_RESPONSE3 }| ).

  ENDMETHOD.
**********************************************************************
*"Call PDF || By Pritam [Ended here ]
**********************************************************************
ENDCLASS.
