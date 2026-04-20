CLASS lhc_zhims_i_ipdpost_emr_nrl_tr DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipdpost_emr_nrl_treat RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipdpost_emr_nrl_treat RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipdpost_emr_nrl_treat RESULT result.

    METHODS cumulative_print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipdpost_emr_nrl_treat~cumulative_print.

    METHODS print FOR MODIFY
      IMPORTING keys FOR ACTION zhims_i_ipdpost_emr_nrl_treat~print.

    METHODS fetchpat FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipdpost_emr_nrl_treat~fetchpat.

    METHODS sys_fields FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipdpost_emr_nrl_treat~sys_fields.

    METHODS mandatory_field_check FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipdpost_emr_nrl_treat~mandatory_field_check.
    METHODS fetchbedno FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipdpost_emr_nrl_treat~fetchbedno.
    METHODS checkzdate FOR VALIDATE ON SAVE
      IMPORTING keys FOR zhims_i_ipdpost_emr_nrl_treat~checkzdate.
    DATA: mv_use_dest_srv TYPE abap_boolean.
    METHODS:

      __json2abap
        IMPORTING
          ir_input_data TYPE data
        CHANGING
          cr_abap_data  TYPE data.


ENDCLASS.

CLASS lhc_zhims_i_ipdpost_emr_nrl_tr IMPLEMENTATION.

  METHOD get_instance_features.

    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'NETS'       "Emergency Treatment Sheet
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).


    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
          ENTITY zhims_i_ipdpost_emr_nrl_treat ALL FIELDS
          WITH CORRESPONDING #( keys )
          RESULT DATA(lt_emr).
    LOOP AT lt_emr INTO DATA(ls_emr).

      SELECT SINGLE * FROM zipd_disward
         WHERE admissionid = @ls_emr-episodeid
         INTO @DATA(ls_disword).
      SELECT SINGLE * FROM zemr_nrl_tre_sht WHERE  episodeid = @ls_emr-episodeid
      AND patientid  = @ls_emr-patientid
      AND refby  = @ls_emr-refby
      AND slno  = @ls_emr-slno
      INTO @DATA(emrdb).
      APPEND VALUE #(

     %tky = ls_emr-%tky

***********************************************************************Added for Field Edit Authorization
*    %field-zdate = COND #( WHEN lv_user_bp = '9980000000' OR lv_user_bp = '9980000165' or lv_user_bp = '9980000307'
*    THEN if_abap_behv=>fc-f-unrestricted
*    ELSE if_abap_behv=>fc-f-read_only )
*    %field-ztime = COND #( WHEN lv_user_bp = '9980000000' OR lv_user_bp = '9980000165' or lv_user_bp = '9980000307'
*    THEN if_abap_behv=>fc-f-unrestricted
*    ELSE if_abap_behv=>fc-f-read_only )
***********************************************************************

     %update = COND #(  WHEN ( ls_auth-updateflag = abap_true )
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )
     %delete = COND #(  WHEN ( ls_auth-deleteflag = abap_true )

                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )

     %action-print  = COND #( WHEN ls_emr-%is_draft = if_abap_behv=>mk-off
                                THEN if_abap_behv=>fc-o-enabled
                                ELSE if_abap_behv=>fc-o-disabled )

               ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD cumulative_print.
    TYPES: BEGIN OF st_note,
             date            TYPE string,
             time            TYPE string,
             preparedby      TYPE string,
             prg_note_trtmnt TYPE string,
             invsord         TYPE string,
           END OF st_note.
    DATA: lt_note TYPE TABLE OF st_note.

    TYPES: BEGIN OF ty_xml,
             patientname    TYPE zemr_nrl_tre_sht-patname,
             patientid      TYPE zemr_nrl_tre_sht-patientid,
             bedno          TYPE zemr_nrl_tre_sht-bedno,
             gender         TYPE zemr_nrl_tre_sht-gender,
             age            TYPE c LENGTH 40,
             consultantname TYPE zemr_nrl_tre_sht-consdoc,
             date           TYPE zemr_nrl_tre_sht-zdate,
             time           TYPE zemr_nrl_tre_sht-ztime,
*               prg_note_trtmnt type zemr_nrl_tre_sht-pronote,
*               invsord         type zemr_nrl_tre_sht-invsord,
             rmodoc         TYPE zemr_nrl_tre_sht-rmodoc,
             docid          TYPE c LENGTH 10,
             row1           TYPE STANDARD TABLE OF st_note WITH EMPTY KEY,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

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

    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_nrm_emg_trt_sht_pdf)
    FAILED DATA(lt_nrm_emg_trt_sht_pdf_failed).

    LOOP AT lt_nrm_emg_trt_sht_pdf ASSIGNING FIELD-SYMBOL(<fs_nrm_emg_trt_sht_pdf>).

      SELECT SINGLE * FROM zpatient_reg
       WHERE customerid EQ @<fs_nrm_emg_trt_sht_pdf>-patientid
       INTO  @DATA(wa_pat_reg).

*      wa_xml-patientname     = <fs_nrm_emg_trt_sht_pdf>-patname.
      CONCATENATE wa_pat_reg-ztitle wa_pat_reg-zfname wa_pat_reg-zmname wa_pat_reg-zlname INTO wa_xml-patientname SEPARATED BY space.
      wa_xml-patientid       = <fs_nrm_emg_trt_sht_pdf>-patientid.
*      wa_xml-bedno           = <fs_nrm_emg_trt_sht_pdf>-bedno.

      SELECT SINGLE currentbed1 FROM zmis_bed_allocation_c WHERE admid = @<fs_nrm_emg_trt_sht_pdf>-episodeid
      INTO @DATA(lv_bed).
      SELECT SINGLE * FROM zipd_adm
      WHERE adm_id = @<fs_nrm_emg_trt_sht_pdf>-episodeid
      INTO @DATA(ls_adm).

      DATA lv_currbed TYPE zalloc_bed.
      IF lv_bed IS NOT INITIAL.
        lv_currbed = lv_bed.
      ELSE.
        lv_currbed = ls_adm-alloc_bed.
      ENDIF.

      wa_xml-bedno           = lv_currbed.
      wa_xml-gender          = <fs_nrm_emg_trt_sht_pdf>-gender.
      DATA(obj_class) = NEW zdate_to_age(  ).

      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).

      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF wa_pat_reg-zdob IS INITIAL.
        SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE wa_pat_reg-zage wa_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.
      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
          CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.

        ENDIF.

      ENDIF.
      wa_xml-consultantname  = <fs_nrm_emg_trt_sht_pdf>-consdoc.
      wa_xml-date            = ls_adm-eff_date.
      wa_xml-time            = ls_adm-eff_time.
      wa_xml-rmodoc          = <fs_nrm_emg_trt_sht_pdf>-rmodoc.
      IF <fs_nrm_emg_trt_sht_pdf>-rmodoc IS NOT INITIAL.
        SELECT SINGLE supplier FROM i_supplier WHERE upper( suppliername ) = @<fs_nrm_emg_trt_sht_pdf>-rmodoc INTO @DATA(lv_docid).
        IF sy-subrc = 0.
          wa_xml-docid = lv_docid.
        ENDIF.
      ENDIF.
**********************************************************************
      SELECT * FROM zemr_nrl_tre_sht WHERE patientid = @<fs_nrm_emg_trt_sht_pdf>-patientid AND episodeid = @<fs_nrm_emg_trt_sht_pdf>-episodeid
      INTO TABLE @DATA(lt_treat).
      SORT lt_treat BY zdate ztime ASCENDING.
      IF lt_treat IS NOT INITIAL.

        lt_note = VALUE #(
        FOR ls_treat IN lt_treat (
        date =   ls_treat-zdate
        time =   ls_treat-ztime
        preparedby =  ls_treat-rmodoc
        prg_note_trtmnt = ls_treat-pronote
        invsord = ls_treat-invsord
        ) ).

      ENDIF.
      MOVE-CORRESPONDING lt_note   TO wa_xml-row1.
    ENDLOOP.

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

    CALL TRANSFORMATION zyemr_nrl_treat_sheet_c SOURCE root = wa_xml  RESULT XML lo_xml_conv.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination) =
             cl_http_destination_provider=>create_by_url( 'https://sap-cloud-sp42aw1w.authentication.us10.hana.ondemand.com/oauth/token?grant_type=client_credentials' ).

        DATA(lo_web_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_http_destination ) .

        "adding headers
        DATA(lo_web_http_request) = lo_web_http_client->get_http_request( ).
        lo_web_http_request->set_header_fields( VALUE #(
        (  name = 'Authorization' value = 'basic' )
        (  name = 'Accept' value = 'application/json' )
        (  name = 'token_type' value = 'bearer' )
         ) ).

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
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
        DATA(lv_token) = ls_tab+0(w_len).
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.
    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET_C' ).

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
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET_C/templates/ZYEMR_NRL_TREAT_SHEET_C' ).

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
         lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_NRL_TREAT_SHEET_C/ZYEMR_NRL_TREAT_SHEET_C"}' ).
          CATCH  cx_web_message_error   INTO DATA(lx_msg_error).

        ENDTRY.
        "set request method and execute request
        TRY.
            DATA(lo_web_http_response3) = lo_web_http_client3->execute( if_web_http_client=>get ).
          CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt).

        ENDTRY.
        DATA(lv_response3) = lo_web_http_response3->get_text( ).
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
    DATA(ls_output) = lo_xml_conv->get_output(  ).

    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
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
*
    <fs_nrm_emg_trt_sht_pdf>-c_attachment = lv_pdf.
    <fs_nrm_emg_trt_sht_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_nrm_emg_trt_sht_pdf>-episodeid '_C.PDF' INTO <fs_nrm_emg_trt_sht_pdf>-c_filename.

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat
    UPDATE FIELDS ( c_attachment mimetype c_filename )
    WITH CORRESPONDING #( lt_nrm_emg_trt_sht_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).
  ENDMETHOD.

  METHOD print.
    TYPES: BEGIN OF ty_xml,
             patientname     TYPE zemr_nrl_tre_sht-patname,
             patientid       TYPE zemr_nrl_tre_sht-patientid,
             bedno           TYPE zemr_nrl_tre_sht-bedno,
             gender          TYPE zemr_nrl_tre_sht-gender,
             age             TYPE c LENGTH 40,
             consultantname  TYPE zemr_nrl_tre_sht-consdoc,
             date            TYPE zemr_nrl_tre_sht-zdate,
             time            TYPE zemr_nrl_tre_sht-ztime,
             prg_note_trtmnt TYPE zemr_nrl_tre_sht-pronote,
             invsord         TYPE zemr_nrl_tre_sht-invsord,
             rmodoc          TYPE zemr_nrl_tre_sht-rmodoc,
             docid           TYPE c LENGTH 10,
           END OF ty_xml.

    DATA: it_xml TYPE STANDARD TABLE OF ty_xml,
          wa_xml TYPE ty_xml.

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

    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat  ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_nrm_emg_trt_sht_pdf)
    FAILED DATA(lt_nrm_emg_trt_sht_pdf_failed).

    LOOP AT lt_nrm_emg_trt_sht_pdf ASSIGNING FIELD-SYMBOL(<fs_nrm_emg_trt_sht_pdf>).
      SELECT SINGLE * FROM zpatient_reg
             WHERE customerid EQ @<fs_nrm_emg_trt_sht_pdf>-patientid
             INTO  @DATA(wa_pat_reg).
      CONCATENATE wa_pat_reg-ztitle wa_pat_reg-zfname wa_pat_reg-zmname wa_pat_reg-zlname INTO wa_xml-patientname SEPARATED BY space.
      wa_xml-patientid       = <fs_nrm_emg_trt_sht_pdf>-patientid.
      wa_xml-bedno           = <fs_nrm_emg_trt_sht_pdf>-bedno.
      wa_xml-gender          = <fs_nrm_emg_trt_sht_pdf>-gender.
      DATA(obj_class) = NEW zdate_to_age(  ).

      obj_class->date_to_age( EXPORTING i_from_date = wa_pat_reg-zdob i_to_date = sys_date IMPORTING e_age_years = e_years e_age_months = e_months e_age_days = e_days ).

      e_year = e_years.
      e_month = e_months.
      e_day = e_days.

      IF wa_pat_reg-zdob IS INITIAL.
        SHIFT wa_pat_reg-zage LEFT DELETING LEADING '0'.
        CONCATENATE wa_pat_reg-zage wa_pat_reg-zage_unit INTO wa_xml-age SEPARATED BY space.
      ELSE.

        IF e_year IS INITIAL OR e_month IS INITIAL.
          CONCATENATE e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSEIF e_year IS INITIAL.
          CONCATENATE e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.
        ELSE.
          CONCATENATE e_year 'Years' e_month 'Months' e_day 'Days' INTO wa_xml-age SEPARATED BY space.

        ENDIF.

      ENDIF.

      wa_xml-consultantname  = <fs_nrm_emg_trt_sht_pdf>-consdoc.
      wa_xml-date            = <fs_nrm_emg_trt_sht_pdf>-zdate.
      wa_xml-time            = <fs_nrm_emg_trt_sht_pdf>-ztime.
      wa_xml-prg_note_trtmnt = <fs_nrm_emg_trt_sht_pdf>-pronote.
      wa_xml-rmodoc          = <fs_nrm_emg_trt_sht_pdf>-rmodoc.
      IF <fs_nrm_emg_trt_sht_pdf>-rmodoc IS NOT INITIAL.
        SELECT SINGLE supplier FROM i_supplier WHERE upper( suppliername ) = @<fs_nrm_emg_trt_sht_pdf>-rmodoc INTO @DATA(lv_docid).
        IF sy-subrc = 0.
          wa_xml-docid = lv_docid.
        ENDIF.
      ENDIF.

      wa_xml-invsord         = <fs_nrm_emg_trt_sht_pdf>-invsord.

    ENDLOOP.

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

    CALL TRANSFORMATION zyemr_nrl_treat_sheet SOURCE root = wa_xml  RESULT XML lo_xml_conv.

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
        DATA(w_len) = strlen( ls_tab ).
        w_len = w_len - 1.
        DATA(lv_token) = ls_tab+0(w_len).
        CONCATENATE 'Bearer' lv_token INTO DATA(bearer_token) SEPARATED BY space.

      ENDIF.

    ENDLOOP.

    TRY.
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination2) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET' ).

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
        "create http destination by url; API endpoint for API sandbox
        DATA(lo_http_destination3) =
             cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYEMR_NRL_TREAT_SHEET/templates/ZYEMR_NRL_TREAT_SHEET' ).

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
            lo_web_http_request3->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZYEMR_NRL_TREAT_SHEET/ZYEMR_NRL_TREAT_SHEET"}' ).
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

    DATA(ls_output) = lo_xml_conv->get_output(  ).
    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_locale       = 'en_US'
*            IV_PQ_NAME      = 'PRINT_QUEUE'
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

    <fs_nrm_emg_trt_sht_pdf>-attachment = lv_pdf.
    <fs_nrm_emg_trt_sht_pdf>-mimetype = 'APPLICATION/PDF'.

    CONCATENATE <fs_nrm_emg_trt_sht_pdf>-episodeid '.PDF' INTO <fs_nrm_emg_trt_sht_pdf>-filename.

    MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat
    UPDATE FIELDS ( attachment mimetype filename )
    WITH CORRESPONDING #( lt_nrm_emg_trt_sht_pdf )
    REPORTED DATA(report_pdf)
    FAILED DATA(failed_pdf).
  ENDMETHOD.

  METHOD fetchpat.
    DATA: fullname   TYPE c LENGTH 82,
          presentbed TYPE zhims_i_ipdpost_emr_nrl_treat-bedno.
    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_emr_sht).

    LOOP AT it_emr_sht INTO DATA(ls_emr_sht).

      SELECT SINGLE * FROM zipd_adm
      WHERE patient_id = @ls_emr_sht-patientid
      AND adm_id = @ls_emr_sht-episodeid
      INTO @DATA(ls_adm).

      SELECT SINGLE * FROM zpatient_reg
          WHERE  customerid = @ls_emr_sht-patientid
          INTO @DATA(ls_name1).
      CONCATENATE ls_name1-zfname ls_name1-zmname ls_name1-zlname INTO fullname SEPARATED BY space.

      MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
          ENTITY zhims_i_ipdpost_emr_nrl_treat
          UPDATE FIELDS ( patname age ageunit gender consdoc )
          WITH VALUE #( (
                             %key        = ls_emr_sht-%key
                             %is_draft   = ls_emr_sht-%is_draft
                             patname = fullname
                             age     = ls_name1-zage
                             ageunit = ls_name1-zage_unit
                             gender  = ls_name1-zgender
                             consdoc = ls_adm-adm_under
                            %control = VALUE #(
                             patname   = if_abap_behv=>mk-on
                             age       = if_abap_behv=>mk-on
                             ageunit   = if_abap_behv=>mk-on
                             gender    = if_abap_behv=>mk-on
                             consdoc   = if_abap_behv=>mk-on
                       ) ) ) .

    ENDLOOP.
  ENDMETHOD.

  METHOD sys_fields.
  ENDMETHOD.

  METHOD mandatory_field_check.
    DATA permission_request TYPE STRUCTURE FOR PERMISSIONS REQUEST zhims_i_ipdpost_emr_nrl_treat.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipdpost_emr_nrl_treat.
    DATA(description_permission_request) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_data_ref( REF #( permission_request-%field ) ) ).
    DATA(components_permission_request) = description_permission_request->get_components(  ).

    LOOP AT components_permission_request INTO DATA(component_permission_request).
      permission_request-%field-(component_permission_request-name) = if_abap_behv=>mk-on.
    ENDLOOP.

    " Get current field values
    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(entities).

    LOOP AT entities INTO DATA(entity).

      GET PERMISSIONS ONLY INSTANCE FEATURES ENTITY zhims_i_ipdpost_emr_nrl_treat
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

          APPEND VALUE #( %tky = entity-%tky ) TO failed-zhims_i_ipdpost_emr_nrl_treat.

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

          APPEND reported_patient  TO reported-zhims_i_ipdpost_emr_nrl_treat.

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
  METHOD fetchbedno.
    DATA: fullname   TYPE c LENGTH 82,
          presentbed TYPE zhims_i_ipdpost_emr_nrl_treat-bedno.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipdpost_emr_nrl_treat.
*    DATA failed_patient LIKE LINE OF failed-zhims_i_ipdpost_emr_nrl_treat.
    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
    ENTITY zhims_i_ipdpost_emr_nrl_treat
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(it_emr_sht).

    LOOP AT it_emr_sht INTO DATA(ls_emr_sht).
      SELECT SINGLE * FROM zipd_adm
           WHERE patient_id = @ls_emr_sht-patientid
           AND adm_id = @ls_emr_sht-episodeid
           INTO @DATA(ls_adm).
      SELECT SINGLE * FROM zipd_discharge
         WHERE zpatientid = @ls_emr_sht-patientid
         AND zadmissionid = @ls_emr_sht-episodeid
         INTO @DATA(ls_discharge).
      IF ls_emr_sht-zdate LT ls_adm-adm_date.
*        APPEND VALUE #( %tky = ls_emr_sht-%tky ) TO failed-zhims_i_ipdpost_emr_nrl_treat.
        reported_patient-%msg = new_message_with_text(
                                                            severity = if_abap_behv_message=>severity-error
                                                            text       = |Date is earlier than admission date| ).

        APPEND reported_patient  TO reported-zhims_i_ipdpost_emr_nrl_treat.
        RETURN.
      ELSEIF ls_discharge-zdate IS NOT INITIAL AND ls_emr_sht-zdate GT ls_discharge-zdate.
*        APPEND VALUE #( %tky = ls_emr_sht-%tky ) TO failed-zhims_i_ipdpost_emr_nrl_treat.
        reported_patient-%msg = new_message_with_text(
                                                            severity = if_abap_behv_message=>severity-error
                                                            text       = | Date cannot be after discharge date| ).

        APPEND reported_patient  TO reported-zhims_i_ipdpost_emr_nrl_treat.
        RETURN.
      ENDIF.

      SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_emr_sht-episodeid
                                              AND sl_no NE 3301
                                              AND fromdt LE @ls_emr_sht-zdate
                                              AND todt   GE @ls_emr_sht-zdate
      INTO  @DATA(max_slno).

      IF max_slno IS INITIAL.
        DATA lv_slno TYPE zipd_bed_item-sl_no.
        SELECT MAX( sl_no ) FROM zipd_bed_item  WHERE adm_id = @ls_emr_sht-episodeid
        AND sl_no NE 3301
        INTO  @DATA(max_slno1).
        lv_slno = max_slno1.
      ELSE.
        lv_slno = max_slno.
      ENDIF.
      SELECT SINGLE presentbedid , changablebedid, todt FROM zipd_bed_item WHERE adm_id = @ls_emr_sht-episodeid
                                                                     AND sl_no = @lv_slno
                                                                     AND sl_no NE 3301
                                                                     INTO @DATA(ls_beds).

      IF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt = ls_emr_sht-zdate.
        presentbed = ls_beds-changablebedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS NOT INITIAL AND ls_beds-todt NE ls_emr_sht-zdate.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS NOT INITIAL AND max_slno IS INITIAL.
        presentbed = ls_beds-changablebedid.
      ELSEIF    ls_beds-presentbedid IS NOT INITIAL AND ls_beds-changablebedid IS INITIAL.
        presentbed = ls_beds-presentbedid.
      ELSEIF ls_beds-presentbedid IS INITIAL AND ls_beds-changablebedid IS INITIAL.
        SELECT SINGLE alloc_bed  FROM zipd_adm WHERE adm_id = @ls_emr_sht-episodeid
      INTO @presentbed.
      ENDIF.

      MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
          ENTITY zhims_i_ipdpost_emr_nrl_treat
          UPDATE FIELDS ( bedno )
          WITH VALUE #( (
                             %key        = ls_emr_sht-%key
                             %is_draft   = ls_emr_sht-%is_draft
                             bedno   = presentbed
                            %control = VALUE #(
                             bedno     = if_abap_behv=>mk-on

                       ) ) ) .

    ENDLOOP.
  ENDMETHOD.

  METHOD checkzdate.
    DATA reported_patient LIKE LINE OF reported-zhims_i_ipdpost_emr_nrl_treat.
    DATA failed_patient LIKE LINE OF failed-zhims_i_ipdpost_emr_nrl_treat.
    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
  ENTITY zhims_i_ipdpost_emr_nrl_treat
  ALL FIELDS
  WITH CORRESPONDING #( keys )
  RESULT DATA(it_emr_sht).
    LOOP AT it_emr_sht INTO DATA(ls_emr_sht).
      SELECT SINGLE * FROM zipd_adm
          WHERE patient_id = @ls_emr_sht-patientid
          AND adm_id = @ls_emr_sht-episodeid
          INTO @DATA(ls_adm).
      SELECT SINGLE * FROM zipd_discharge
         WHERE zpatientid = @ls_emr_sht-patientid
         AND zadmissionid = @ls_emr_sht-episodeid
         INTO @DATA(ls_discharge).

      IF ls_emr_sht-zdate LT ls_adm-adm_date.
        APPEND VALUE #( %tky = ls_emr_sht-%tky ) TO failed-zhims_i_ipdpost_emr_nrl_treat.
        reported_patient-%msg = new_message_with_text(
                                                            severity = if_abap_behv_message=>severity-error
                                                            text       = |Date is earlier than admission date| ).

        APPEND reported_patient  TO reported-zhims_i_ipdpost_emr_nrl_treat.
      ELSEIF ls_discharge-zdate IS NOT INITIAL AND ls_emr_sht-zdate GT ls_discharge-zdate.
        APPEND VALUE #( %tky = ls_emr_sht-%tky ) TO failed-zhims_i_ipdpost_emr_nrl_treat.
        reported_patient-%msg = new_message_with_text(
                                                            severity = if_abap_behv_message=>severity-error
                                                            text       = | Date cannot be after discharge date| ).

        APPEND reported_patient  TO reported-zhims_i_ipdpost_emr_nrl_treat.
      ENDIF.

    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_hd_trea DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    CONSTANTS: c_min TYPE i VALUE 80000000,
               c_max TYPE i VALUE 89999999.
    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zhims_i_ipd_pobill_hd_treat RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zhims_i_ipd_pobill_hd_treat RESULT result.
    METHODS fetch_patientdata FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zhims_i_ipd_pobill_hd_treat~fetch_patientdata.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zhims_i_ipd_pobill_hd_treat RESULT result.
    METHODS earlynumbering_cba_treatment FOR NUMBERING
      IMPORTING entities FOR CREATE zhims_i_ipd_pobill_hd_treat\_treatment.

ENDCLASS.

CLASS lhc_zhims_i_ipd_pobill_hd_trea IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD earlynumbering_cba_treatment.

    "Drug Item No.
    DATA lv_itemno TYPE zemr_nrl_tre_sht-slno.
    SELECT patientid AS pat_id, slno AS slno,  episodeid AS adm_id FROM zipd_treshtdt
      FOR ALL ENTRIES IN @entities
      WHERE  patientid = @entities-patient_id
      AND episodeid      = @entities-adm_id
       INTO TABLE @DATA(lt_tab_draft).

    SELECT patientid AS pat_id, slno AS slno,  episodeid AS adm_id FROM zemr_nrl_tre_sht
      FOR ALL ENTRIES IN @entities
      WHERE patientid = @entities-patient_id
      AND episodeid      = @entities-adm_id
       INTO TABLE @DATA(lt_tab_db).
    DATA(lt_final_keys) = entities.

    LOOP AT lt_final_keys INTO DATA(ls_final_key) .


      SELECT MAX( slno ) FROM @lt_tab_db AS itemkeys
         WHERE pat_id = @ls_final_key-patient_id
         AND adm_id = @ls_final_key-adm_id
         INTO @DATA(lv_itemno_db) .

      SELECT MAX( slno ) FROM @lt_tab_draft AS itemkeys
      WHERE pat_id = @ls_final_key-patient_id
         AND adm_id = @ls_final_key-adm_id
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
        ls_item-slno = lv_itemno.
        APPEND VALUE #( %cid = ls_item-%cid %is_draft = ls_item-%is_draft %key = ls_item-%key ) TO mapped-zhims_i_ipdpost_emr_nrl_treat.
      ENDLOOP.
    ENDLOOP.
    CLEAR lv_itemno_db.
  ENDMETHOD.

  METHOD fetch_patientdata.

    READ ENTITY IN LOCAL MODE
     zhims_i_ipd_pobill_hd_treat ALL FIELDS WITH
    CORRESPONDING #( keys )
    RESULT DATA(lt_postbill)  .

    DATA(lvpat_id) = lt_postbill[ 1 ]-patient_id.
    DATA(lvadm_id) =  lt_postbill[ 1 ]-adm_id.

    SELECT SINGLE * FROM zipd_fbill_hdr
    WHERE adm_id = @lvadm_id AND patient_id = @lvpat_id
    INTO @DATA(ls_fbilhdr_dtl).
    LOOP AT lt_postbill INTO DATA(ls_item).
      MODIFY ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
        ENTITY zhims_i_ipd_pobill_hd_treat
        UPDATE FIELDS ( either ipd_bill patname zdate  ztime  status tparefno statcount secamt gross_amount
                           befr_gross_amount  package_amount excess_amount service_charge disc_per zdisc_amt
                           znet_amt amount afterd_net_amount annex_gross_amount annex_service_charge annex_znet_amt
                           inadd_items non_sec_amt co_payment_amt approved gstin_no
                           cuky                   )
      WITH VALUE #( (
                         %key                   = ls_item-%key
                         %is_draft              = ls_item-%is_draft
                         either                 =  ls_fbilhdr_dtl-either
                         ipd_bill               =  ls_fbilhdr_dtl-ipd_bill
                         patname                =  ls_fbilhdr_dtl-patname
                         zdate                  =  ls_fbilhdr_dtl-zdate
                         ztime                  =  ls_fbilhdr_dtl-ztime
                         status                 =  ls_fbilhdr_dtl-status
                         tparefno               =  ls_fbilhdr_dtl-tparefno
                         statcount              =  ls_fbilhdr_dtl-statcount
                         secamt                 =  ls_fbilhdr_dtl-secamt
                         gross_amount           =  ls_fbilhdr_dtl-gross_amount
                         befr_gross_amount      =  ls_fbilhdr_dtl-befr_gross_amount
                         package_amount         =  ls_fbilhdr_dtl-package_amount
                         excess_amount          =  ls_fbilhdr_dtl-excess_amount
                         service_charge         =  ls_fbilhdr_dtl-service_charge
                         disc_per               =  ls_fbilhdr_dtl-disc_per
                         zdisc_amt              =  ls_fbilhdr_dtl-zdisc_amt
                         znet_amt               =  ls_fbilhdr_dtl-znet_amt
                         amount                 =  ls_fbilhdr_dtl-amount
                         afterd_net_amount      =  ls_fbilhdr_dtl-afterd_net_amount
                         annex_gross_amount     =  ls_fbilhdr_dtl-annex_gross_amount
                         annex_service_charge   =  ls_fbilhdr_dtl-annex_service_charge
                         annex_znet_amt         =  ls_fbilhdr_dtl-annex_znet_amt
                         inadd_items            =  ls_fbilhdr_dtl-inadd_items
                         non_sec_amt            =  ls_fbilhdr_dtl-non_sec_amt
                         co_payment_amt         =  ls_fbilhdr_dtl-co_payment_amt
                         approved               =  ls_fbilhdr_dtl-approved
                         gstin_no               =  ls_fbilhdr_dtl-gstin_no
                         cuky                   =  ls_fbilhdr_dtl-cuky
                      %control = VALUE #(
                      either                    =  if_abap_behv=>mk-on
                      ipd_bill                  =  if_abap_behv=>mk-on
                      patname                   =  if_abap_behv=>mk-on
                      zdate                     =  if_abap_behv=>mk-on
                      ztime                     =  if_abap_behv=>mk-on
                      status                    =  if_abap_behv=>mk-on
                      tparefno                  =  if_abap_behv=>mk-on
                      statcount                 =  if_abap_behv=>mk-on
                      secamt                    =  if_abap_behv=>mk-on
                      gross_amount              =  if_abap_behv=>mk-on
                      befr_gross_amount         =  if_abap_behv=>mk-on
                      package_amount            =  if_abap_behv=>mk-on
                      excess_amount             =  if_abap_behv=>mk-on
                      service_charge            =  if_abap_behv=>mk-on
                      disc_per                  =  if_abap_behv=>mk-on
                      zdisc_amt                 =  if_abap_behv=>mk-on
                      znet_amt                  =  if_abap_behv=>mk-on
                      amount                    =  if_abap_behv=>mk-on
                      afterd_net_amount         =  if_abap_behv=>mk-on
                      annex_gross_amount        =  if_abap_behv=>mk-on
                      annex_service_charge      =  if_abap_behv=>mk-on
                      annex_znet_amt            =  if_abap_behv=>mk-on
                      inadd_items               =  if_abap_behv=>mk-on
                      non_sec_amt               =  if_abap_behv=>mk-on
                      co_payment_amt            =  if_abap_behv=>mk-on
                      approved                  =  if_abap_behv=>mk-on
                      gstin_no                  =  if_abap_behv=>mk-on
                      cuky                      =  if_abap_behv=>mk-on


                ) ) ) .

    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_features.
    TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'IPDPOBILL'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    SELECT FROM yvh_ipd_rcpt_paytype FIELDS value_position, text  INTO TABLE @DATA(lt_payment_type).
    SORT: lt_payment_type BY value_position.
    DATA(lv_adv)    =  lt_payment_type[ 1 ]-text .
    DATA(lv_final)  =  lt_payment_type[ 2 ]-text .
    DATA(lv_befadv) =  lt_payment_type[ 3 ]-text .

    READ ENTITIES OF zhims_i_ipd_pobill_hd_treat IN LOCAL MODE
        ENTITY zhims_i_ipd_pobill_hd_treat ALL FIELDS
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_pobill).
    LOOP AT lt_pobill INTO DATA(ls_pobill).
      SELECT SINGLE * FROM zyipd_postbil_hd WHERE patient_id  = @ls_pobill-patient_id
            AND adm_id = @ls_pobill-adm_id
            INTO @DATA(pobilldb).

      APPEND VALUE #(

        %tky = ls_pobill-%tky


        %action-edit  = COND #( WHEN ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %update = COND #(  WHEN  ls_auth-updateflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )
        %delete = COND #(  WHEN  ls_auth-deleteflag = abap_true
                                   OR pobilldb IS INITIAL
                                   THEN if_abap_behv=>fc-o-enabled
                                   ELSE if_abap_behv=>fc-o-disabled )

                  ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
