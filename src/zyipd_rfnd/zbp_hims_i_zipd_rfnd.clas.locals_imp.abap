CLASS lhc_zhims_i_zipd_rfnd DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min  TYPE i VALUE 8000000,
               c_max  TYPE i VALUE 8999999,
               c_code TYPE char03 VALUE 'IPF'.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_zipd_rfnd RESULT result.
    METHODS print_rfnd FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_zipd_rfnd~print_rfnd.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_zipd_rfnd RESULT result.
    METHODS fetchpatient FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_rfnd~fetchpatient.
    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_zipd_rfnd~sys_fields.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_zipd_rfnd RESULT result.
*    METHODS print_rfnd FOR DETERMINE ON SAVE
*      IMPORTING keys FOR zhims_i_zipd_rfnd~print_rfnd.
    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_zipd_rfnd.

**************************************************************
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

CLASS lhc_zhims_i_zipd_rfnd IMPLEMENTATION.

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

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_create.
    SELECT SINGLE FROM zipd_rfnd FIELDS MAX( refund_no )  INTO @DATA(max).
    SELECT SINGLE FROM zipd_rfnd_dt FIELDS MAX( refundno )  INTO @DATA(max1).

    DATA(id_max) = CONV i( max+3(7) ).
    DATA(id_max1) = CONV i( max1+3(7) ).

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
      entity-refundno = |{ c_code }|  && |{ id_max }|.


      APPEND VALUE #( %cid = entity-%cid %is_draft = entity-%is_draft %key = entity-%key )
       TO mapped-zhims_i_zipd_rfnd.

    ENDLOOP.
  ENDMETHOD.

  METHOD print_rfnd.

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

    TYPES: BEGIN OF ty_xml,
             zpat_name        TYPE zpatient_name,
             ref_no           TYPE zrecid,
             pat_id           TYPE zpatient_id,
             refund_date_time TYPE zrefund_date,
             ref_time         TYPE ztime,
             pat_name         TYPE zpatient_name,
             amountinword     TYPE c LENGTH 40,
             amount           TYPE zamount,
             paymode          TYPE zpayment_mode,
             ref_by           TYPE c LENGTH 80,
           END OF ty_xml.

    DATA : it_xml TYPE STANDARD TABLE OF ty_xml,
           wa_xml TYPE ty_xml
           .
    TYPES: BEGIN OF ty_xml_rfnd,
             zpat_name        TYPE zpatient_name,
             ref_no           TYPE zrecid,
             pat_id           TYPE zpatient_id,
             refund_date_time TYPE zrefund_date,
             ref_time         TYPE ztime,
             pat_name         TYPE zpatient_name,
             amountinword     TYPE c LENGTH 40,
             amount           TYPE zamount,
             paymode          TYPE zpayment_mode,
             ref_by           TYPE c LENGTH 80,
           END OF ty_xml_rfnd.

    DATA : it_xml_rfnd       TYPE STANDARD TABLE OF ty_xml_rfnd,
           wa_xml_rfnd       TYPE ty_xml_rfnd,

           tt_templates_rfnd TYPE STANDARD TABLE OF ty_template_body WITH KEY template_name,

           tt_forms_rfnd     TYPE STANDARD TABLE OF ty_form_body WITH KEY form_name,

           tt_versions_rfnd  TYPE STANDARD TABLE OF ty_version_history WITH KEY version_object_id.

    DATA: rs_form_rfnd TYPE ty_form_body.
    DATA: rs_template_rfnd TYPE ty_template_body.
    DATA http_header_fields  TYPE if_web_http_request=>name_value_pairs  .
    DATA tpuser TYPE string.
    DATA tppassword TYPE string.

    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).

    READ ENTITIES OF zhims_i_zipd_rfnd IN LOCAL MODE
     ENTITY zhims_i_zipd_rfnd
     ALL FIELDS
     WITH CORRESPONDING #(  keys )
     RESULT DATA(it_ipd_rfnd).

    LOOP AT it_ipd_rfnd ASSIGNING FIELD-SYMBOL(<fs_rfnd_pdfs>).
*      wa_xml_rfnd-pat_id        = <fs_rfnd_pdfs>-zpatientid.
      wa_xml_rfnd-ref_no = <fs_rfnd_pdfs>-refundno.
      wa_xml_rfnd-zpat_name       = <fs_rfnd_pdfs>-patientname.
      wa_xml_rfnd-refund_date_time       = <fs_rfnd_pdfs>-refunddate.
      wa_xml_rfnd-ref_time       = systime_local.
      TRY.
          wa_xml_rfnd-ref_by    = cl_abap_context_info=>get_user_description( ).
        CATCH cx_abap_context_info_error.
          "handle exception
      ENDTRY.
*      wa_xml_rcpt-time           = systime_local.
      wa_xml_rfnd-pat_name      = <fs_rfnd_pdfs>-patientname.
      wa_xml_rfnd-amount       = <fs_rfnd_pdfs>-amount.
      wa_xml_rfnd-paymode   = <fs_rfnd_pdfs>-paymentmode.

      IF <fs_rfnd_pdfs>-zpatientid IS NOT INITIAL.
        wa_xml_rfnd-pat_id = <fs_rfnd_pdfs>-zpatientid.
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @<fs_rfnd_pdfs>-zpatientid
        INTO @DATA(lv_location).
      ELSE.
        wa_xml_rfnd-pat_id = <fs_rfnd_pdfs>-admid.
        SELECT SINGLE patient_id FROM zipd_adm
        WHERE adm_id = @<fs_rfnd_pdfs>-admid
        INTO @DATA(lv_patid).
        SELECT SINGLE upper( zloc_detl ) FROM zpatient_reg
        WHERE customerid = @lv_patid
        INTO @lv_location.
      ENDIF.


      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_ipd_rfnd SOURCE root = wa_xml_rfnd  RESULT XML lo_xml_conv2.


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
               cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_REFUND' ).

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
            json = lv_response2
            pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          ).
          IF lr_data_ser IS BOUND.
            ASSIGN lr_data_ser->* TO FIELD-SYMBOL(<data3>).
            __json2abap(
              EXPORTING
                ir_input_data = <data3>
              CHANGING
                cr_abap_data = rs_form_rfnd
            ).

          ENDIF.
        CATCH cx_http_dest_provider_error cx_web_http_client_error cx_web_message_error.
          "error handling
      ENDTRY.


      TRY.
          "create http destination by url; API endpoint for API sandbox
          IF lv_location = 'KOLKATA'.
            DATA(lo_http_destination3) =
                 cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_REFUND/templates/ZIPD_REFUND' ).
          ELSEIF lv_location = 'SILIGURI'.
            lo_http_destination3 =
                    cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZIPD_REFUND/templates/ZIPD_REFUND_SILIGURI' ).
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
              lo_web_http_request3->set_text(
              '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZIPD_REFUND/ZIPD_REFUND"}' ).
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
        json = lv_response3
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      ).
      IF lr_data4 IS BOUND.
        ASSIGN lr_data4->* TO FIELD-SYMBOL(<data4>).
        __json2abap(
            EXPORTING
              ir_input_data = <data4>
            CHANGING
              cr_abap_data = rs_template_rfnd
        ).
      ENDIF.





**********************************************************************

      DATA(ls_output) = lo_xml_conv2->get_output(  ).
**********************************************************************
      TRY.

          cl_fp_ads_util=>render_pdf(
          EXPORTING
                  iv_locale       = 'en_US'
*              iv_pq_name      = 'PRINT_QUEUE'
                  iv_xml_data     = ls_output
                  iv_xdp_layout   = rs_template_rfnd-xdp_template
                  is_options      = VALUE #(
                    trace_level = 2 "Use 0 in production environment
                  )
                IMPORTING
                  ev_trace_string = DATA(lv_trace)
                  ev_pdf          = DATA(lv_pdf)
*              ev_pages
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      DATA lv_itemno TYPE n.
      lv_itemno += 1.
      <fs_rfnd_pdfs>-attachment = lv_pdf.
      <fs_rfnd_pdfs>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE <fs_rfnd_pdfs>-refundno 'RFND' lv_itemno '.PDF' INTO <fs_rfnd_pdfs>-filename.


      MODIFY ENTITY IN LOCAL MODE zhims_i_zipd_rfnd
       UPDATE FIELDS ( attachment mimetype filename  )

           WITH VALUE #( ( %key = <fs_rfnd_pdfs>-%key
                        %is_draft = <fs_rfnd_pdfs>-%is_draft

                         attachment = <fs_rfnd_pdfs>-attachment
                         mimetype = <fs_rfnd_pdfs>-mimetype
                         filename = <fs_rfnd_pdfs>-filename

                    %control = VALUE #(
                         attachment    = if_abap_behv=>mk-on
                         mimetype = if_abap_behv=>mk-on
                         filename = if_abap_behv=>mk-on

                  )  ) )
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
    WHERE appname = 'IPDREFUND'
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

  METHOD fetchpatient.

    READ ENTITIES OF zhims_i_zipd_rfnd IN LOCAL MODE
    ENTITY zhims_i_zipd_rfnd ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(it_rfnd).

    LOOP AT it_rfnd INTO DATA(ls_rfnd).
      SELECT SINGLE * FROM yvh_ipd_rfnd
      WHERE receiptid = @ls_rfnd-billno
      INTO @DATA(ls_hdr).

      MODIFY ENTITIES OF zhims_i_zipd_rfnd IN LOCAL MODE
           ENTITY zhims_i_zipd_rfnd
           UPDATE FIELDS ( zpatientid finalpid advpatid admid patientname billtype )
           WITH VALUE #( (
                              %key        = ls_rfnd-%key
                              %is_draft   = ls_rfnd-%is_draft
                              zpatientid  = ls_hdr-patientid
                              finalpid    = ls_hdr-finalpid
                              advpatid    = ls_hdr-advpatid
                              admid       = ls_hdr-admissionno
                              patientname = ls_hdr-patname
                              billtype    = ls_hdr-billtype
                              %control = VALUE #(

                              zpatientid    = if_abap_behv=>mk-on
                              finalpid      = if_abap_behv=>mk-on
                              advpatid      = if_abap_behv=>mk-on
                              admid         = if_abap_behv=>mk-on
                              patientname   = if_abap_behv=>mk-on
                              billtype      = if_abap_behv=>mk-on
                        ) ) ) .

    ENDLOOP.
  ENDMETHOD.

  METHOD sys_fields.

    DATA: mapped_resp   TYPE RESPONSE FOR MAPPED zhims_i_zipd_rfnd,
          failed_resp   TYPE RESPONSE FOR FAILED zhims_i_zipd_rfnd,
          reported_resp TYPE RESPONSE FOR REPORTED zhims_i_zipd_rfnd.

*    DATA(sys_date) = cl_abap_context_info=>get_system_date( ).
    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    GET TIME STAMP FIELD DATA(systime).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO TIME DATA(systime_local).
    CONVERT TIME STAMP systime TIME ZONE time_zone INTO DATE DATA(sys_date).


    READ ENTITIES OF zhims_i_zipd_rfnd IN LOCAL MODE
    ENTITY zhims_i_zipd_rfnd  ALL FIELDS WITH
     CORRESPONDING #( keys )
    RESULT DATA(ipd_rfnd)
     FAILED DATA(ipd_rfnd_read_failed).


    MODIFY ENTITIES OF zhims_i_zipd_rfnd IN LOCAL MODE
   ENTITY zhims_i_zipd_rfnd

   UPDATE
   FIELDS ( refunddate ) WITH
     VALUE #( FOR rfnd IN ipd_rfnd (

                   %key = rfnd-%key
                   %is_draft = rfnd-%is_draft
                   refundno = rfnd-refundno
                   refunddate = sys_date
*                   paytime = systime_local

                %control = VALUE #(

                   refunddate    = if_abap_behv=>mk-on
*                   paytime    = if_abap_behv=>mk-on
                  ) ) )

     MAPPED mapped_resp
     FAILED failed_resp
     REPORTED  reported_resp.

  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDREFUND'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    READ ENTITIES OF zhims_i_zipd_rfnd IN LOCAL MODE
          ENTITY zhims_i_zipd_rfnd ALL FIELDS
*        FIELDS ( paymenttype )
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_rfnd).
    LOOP AT lt_rfnd INTO DATA(ls_rfnd).

      SELECT SINGLE * FROM zipd_disward
         WHERE admissionid = @ls_rfnd-admid
         INTO @DATA(ls_disword).

      SELECT SINGLE * FROM zipd_rfnd WHERE billno = @ls_rfnd-billno
   AND refund_no = @ls_rfnd-refundno
   INTO @DATA(rfndb).


      APPEND VALUE #(

       %tky = ls_rfnd-%tky

        %action-edit  = COND #( WHEN (   ls_disword-diswardid IS INITIAL
                                   AND ls_auth-updateflag = abap_true )
                                   OR rfndb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN (   ls_disword-diswardid IS INITIAL
                                   AND ls_auth-updateflag = abap_true )
                                   OR rfndb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN (   ls_disword-diswardid IS INITIAL
                                   AND ls_auth-deleteflag = abap_true )
                                   OR rfndb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %action-print_rfnd  = COND #( WHEN ls_rfnd-%is_draft = if_abap_behv=>mk-off
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
                  ) TO result.
    ENDLOOP.


  ENDMETHOD.

ENDCLASS.
