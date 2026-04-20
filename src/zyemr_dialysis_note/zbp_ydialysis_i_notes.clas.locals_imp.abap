CLASS lhc_notes DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR notes RESULT result.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR notes RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR notes RESULT result.

    METHODS setpredefined_data FOR DETERMINE ON MODIFY
      IMPORTING keys FOR notes~setpredefined_data.

    METHODS print_form FOR MODIFY
      IMPORTING keys FOR ACTION notes~print_form RESULT result.

    METHODS:  __json2abap
      IMPORTING
        ir_input_data TYPE data
      CHANGING
        cr_abap_data  TYPE data.

ENDCLASS.

CLASS lhc_notes IMPLEMENTATION.

  METHOD get_instance_features.
  TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DIALYSIS'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth_seritem).

    READ ENTITIES OF zydialysis_i_notes IN LOCAL MODE
     ENTITY notes ALL FIELDS WITH
     CORRESPONDING #( keys ) RESULT DATA(it_notes).

    LOOP AT it_notes ASSIGNING FIELD-SYMBOL(<fs_notes>).

      APPEND VALUE #(
   %tky = <fs_notes>-%tky

  %action-edit  = COND #( WHEN ls_auth_seritem-updateflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   %action-print_form  = COND #( WHEN <fs_notes>-%is_draft = if_abap_behv=>mk-off AND ls_auth_seritem-readflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
  %delete = COND #(  WHEN ls_auth_seritem-deleteflag IS NOT INITIAL
                                  THEN if_abap_behv=>fc-o-enabled
                                  ELSE if_abap_behv=>fc-o-disabled )
   ) TO result.

    ENDLOOP.
  ENDMETHOD.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
     TRY.
        DATA(lv_user_bp) = cl_abap_context_info=>get_user_business_partner_id( ).
      CATCH cx_abap_context_info_error.
        ""handle exception
    ENDTRY.
    SELECT SINGLE * FROM zauth_admin_tab
    WHERE appname = 'DIALYSIS'
    AND userid = @lv_user_bp
    INTO @DATA(ls_auth).

    IF requested_authorizations-%create = if_abap_behv=>mk-on.
      IF ls_auth-createflag = abap_true.
        result-%create =  if_abap_behv=>auth-allowed.
      ELSE.
        result-%create =  if_abap_behv=>auth-unauthorized .
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD setpredefined_data.
    READ ENTITIES OF zydialysis_i_notes IN LOCAL MODE
     ENTITY notes ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_notes).

    LOOP AT it_notes ASSIGNING FIELD-SYMBOL(<fs_notes>).
      IF <fs_notes>-admid IS NOT INITIAL.
        SELECT SINGLE patient_id, full_name, zage, zgender, adm_under FROM zipd_adm WHERE adm_id = @<fs_notes>-admid INTO @DATA(ls_notes).


        MODIFY ENTITIES OF zydialysis_i_notes IN LOCAL MODE
        ENTITY notes UPDATE FIELDS ( PatientId patientname age sex consultant )
        WITH VALUE #( ( %key = <fs_notes>-%key
                        %is_draft = <fs_notes>-%is_draft
                        patientname = ls_notes-full_name
                        patientid = ls_notes-patient_id
                        age = ls_notes-zage
                        sex = ls_notes-zgender
                        consultant = ls_notes-adm_under
                        %control = VALUE #(
                           patientname  = if_abap_behv=>mk-on
                           age          = if_abap_behv=>mk-on
                           sex          = if_abap_behv=>mk-on
                           patientid = if_abap_behv=>mk-on
                           consultant = if_abap_behv=>mk-on ) ) ) .

      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD print_form.

    TYPES: BEGIN OF st_row1,
             time    TYPE ztime,
             bp      TYPE zde_char20,
             pulse   TYPE zde_char20,
             blood   TYPE zde_char20,
             vp      TYPE zde_char20,
             tmp     TYPE zde_char20,
             uf      TYPE zde_char50,
             remarks TYPE zdate,
           END OF st_row1,

           BEGIN OF st_xml,
             name          TYPE zpatient_name,
             age           TYPE zage,
             sex           TYPE zgender,
             uhidno        TYPE zpatient_id,
             inpno         TYPE zadm_id,
             namecon       TYPE zint_dcotor,
             jugular       TYPE zde_vascular,
             femoral       TYPE zde_vascular,
             avfistula     TYPE zde_vascular,
             graft         TYPE zde_vascular,
             totaldialysis TYPE zde_char100,
             dianew        TYPE zde_dialyser,
             diareuse      TYPE zde_dialyser,
             startdate     TYPE zdate,
             noofuses      TYPE zde_char50,
             disdate       TYPE zdate,
             wbd           TYPE zde_char20,
             temp          TYPE zde_char10,
             wgain         TYPE zde_char20,
             machineno     TYPE zde_char20,
             herparin      TYPE zde_char25,
             bolus         TYPE zde_char25,
             infusion      TYPE zde_char25,
             startedby     TYPE zde_char100,
             assistedby    TYPE zde_char100,
             starttime     TYPE ztime,
             endingtime    TYPE ztime,
             hoursofdia    TYPE zde_char20,
             hdate         TYPE zdate,
             postweight    TYPE zde_char20,
             lossweight    TYPE zde_char20,
             closeby       TYPE zde_char100,
             signnurse     TYPE zde_char50,
             datenurse     TYPE zdate,
             timenurse     TYPE ztime,
             timetech      TYPE ztime,
             datetech      TYPE zdate,
             signtech      TYPE zde_char50,
             vitalyes      TYPE zde_yesno,
             vitalno       TYPE zde_yesno,
             walkwith      TYPE zde_pat_walk,
             walkind       TYPE zde_pat_walk,
             walkunable    TYPE zde_pat_walk,
             condfair      TYPE zde_condis,
             condstable    TYPE zde_condis,
             conduna       TYPE zde_condis,
             dismet        TYPE zde_discrt,
             disnotmet     TYPE zde_discrt,
             Note          TYPE zde_char200,
             signdoc       TYPE zde_char50,
             datedoc       TYPE zdate,
             timedoc       TYPE ztime,
             row1          TYPE STANDARD TABLE OF st_row1 WITH DEFAULT KEY,
           END OF st_xml,

           BEGIN OF ty_form_body,
             form_name   TYPE c LENGTH 30,
             description TYPE c LENGTH 280,
             note        TYPE c LENGTH 30,
           END OF ty_form_body,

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
           END OF ty_template_body.

    DATA: lt_xml  TYPE STANDARD TABLE OF st_xml,
          wa_xml  TYPE st_xml,
          lt_row1 TYPE STANDARD TABLE OF st_row1,
          wa_row1 TYPE st_row1.

    DATA: rs_form            TYPE ty_form_body,
          rs_template        TYPE ty_template_body,
          http_header_fields TYPE if_web_http_request=>name_value_pairs.

    TRY.
        DATA(time_zone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
        "handle exception
    ENDTRY.

    READ ENTITIES OF zydialysis_i_notes IN LOCAL MODE
    ENTITY notes ALL FIELDS WITH
    CORRESPONDING #( keys ) RESULT DATA(it_notes).

    "loop over patient to get the rows from dialysis orders
    LOOP AT it_notes ASSIGNING FIELD-SYMBOL(<fs_notes>).
      SELECT * FROM zydialysis_order WHERE adm_id = @<fs_notes>-admid
                                     AND   zuuid = @<fs_notes>-zuuid
                                 INTO TABLE @DATA(lt_orders).


      "(header)
      wa_xml-name          = <fs_notes>-PatientName.
      wa_xml-age           =  <fs_notes>-Age.
      wa_xml-sex           =  <fs_notes>-Sex.
      wa_xml-uhidno        =  <fs_notes>-PatientId.
      wa_xml-inpno         =  <fs_notes>-AdmId.
      wa_xml-namecon       =  <fs_notes>-Consultant.

      IF <fs_notes>-Vascular = 'JAGULAR CATHETER'.
        wa_xml-jugular    = '1'.
      ELSEIF <fs_notes>-Vascular = 'FEMORAL CATHETER'.
        wa_xml-femoral = '1'.
      ELSEIF <fs_notes>-Vascular = 'A.V. FISTULA'.
        wa_xml-avfistula     = '1'.
      ELSEIF <fs_notes>-Vascular = 'GRAFT D PERMCATH'.
        wa_xml-graft         =  '1'.
      ENDIF.

      IF <fs_notes>-Dialyser = 'NEW'.
        wa_xml-dianew        = '1'.
      ELSEIF <fs_notes>-Dialyser = 'REUSE'.
        wa_xml-diareuse      =  '1'.
      ENDIF.

      wa_xml-totaldialysis =  <fs_notes>-TotalNumber.
      wa_xml-startdate     =  <fs_notes>-StDate.
      wa_xml-noofuses      =  <fs_notes>-NoUser.
      wa_xml-disdate       =  <fs_notes>-DisDate.
      wa_xml-wbd           =  <fs_notes>-WeightDia.
      wa_xml-temp          =  <fs_notes>-Temperature.
      wa_xml-wgain         =  <fs_notes>-WeightGain.
      wa_xml-machineno     =  <fs_notes>-Machine.
      wa_xml-herparin      =  <fs_notes>-Heparin.
      wa_xml-bolus         =  <fs_notes>-Bolus.
      wa_xml-infusion      =  <fs_notes>-Infusion.
      wa_xml-startedby     =  <fs_notes>-StartBy.
      wa_xml-assistedby    =  <fs_notes>-AssisBy.
      wa_xml-starttime     =  <fs_notes>-StTime.
      wa_xml-endingtime    =  <fs_notes>-EndTime.
      wa_xml-hoursofdia    =  <fs_notes>-HrDialysis.
      wa_xml-hdate         =  <fs_notes>-Zdate.
      wa_xml-postweight    =  <fs_notes>-PostWeight.
      wa_xml-lossweight    =  <fs_notes>-LossWeight.
      wa_xml-closeby       =  <fs_notes>-ClosedBy.
      wa_xml-signnurse     =  <fs_notes>-SigNur.
      wa_xml-datenurse     =  <fs_notes>-Date1.
      wa_xml-timenurse     =  <fs_notes>-time1.
      wa_xml-timetech      =  <fs_notes>-time2.
      wa_xml-datetech      =  <fs_notes>-date2.
      wa_xml-signtech      =  <fs_notes>-SigTech.

      IF <fs_notes>-Vitals = 'YES'.
        wa_xml-vitalyes      =  '1'.
      ELSEIF <fs_notes>-Vitals = 'NO'.
        wa_xml-vitalno       =  '1'.
      ENDIF.

      IF <fs_notes>-PatWalk = 'WITH ASSISTANCE'.
        wa_xml-walkwith = '1'.
      ELSEIF <fs_notes>-PatWalk = 'INDEPENDENT'.
        wa_xml-walkind       =  '1'.
      ELSEIF <fs_notes>-PatWalk = 'UNABLE'.
        wa_xml-walkunable = '1'.
      ENDIF.

      IF <fs_notes>-CondDis = 'STABLE'.
        wa_xml-condstable = '1'.
      ELSEIF <fs_notes>-CondDis = 'FAIR'.
        wa_xml-condfair      =  '1'.
      ELSEIF <fs_notes>-CondDis = 'UNSTABLE'.
        wa_xml-conduna       = '1'.
      ENDIF.

      IF <fs_notes>-DisCrt = 'MET'.
        wa_xml-dismet        = '1'.
      ELSEIF <fs_notes>-DisCrt = 'NOT MET'.
        wa_xml-disnotmet     = '1'.
      ENDIF.

      wa_xml-Note          =  <fs_notes>-Note.
      wa_xml-signdoc       =  <fs_notes>-SigDoctor.
      wa_xml-datedoc       =  <fs_notes>-Date3.
      wa_xml-timedoc       =  <fs_notes>-Time3.


      LOOP AT lt_orders ASSIGNING FIELD-SYMBOL(<fs_orders>).
        wa_row1-time    = <fs_orders>-entry_time.
        wa_row1-bp      = <fs_orders>-bp.
        wa_row1-pulse   = <fs_orders>-pulse.
        wa_row1-blood   = <fs_orders>-blood.
        wa_row1-vp      = <fs_orders>-vp.
        wa_row1-tmp     = <fs_orders>-tmp.
        wa_row1-uf      = <fs_orders>-uf.
        wa_row1-remarks = <fs_orders>-remark.

        APPEND wa_row1 TO lt_row1.
        CLEAR wa_row1.
      ENDLOOP.

      MOVE-CORRESPONDING lt_row1 TO wa_xml-row1.

      DATA(lo_xml_conv2) = cl_sxml_string_writer=>create( type = if_sxml=>co_xt_xml10 ).
      CALL TRANSFORMATION ztrans_dialysis_note SOURCE root = wa_xml  RESULT XML lo_xml_conv2.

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
*        (  NAME = 'DataServiceVersion' VALUE = '2.0' )
          (  name = 'Accept' value = 'application/json' )
          (  name = 'token_type' value = 'bearer' )
           ) ).


          " GET CSRF token
*        LO_WEB_HTTP_CLIENT->GET_HTTP_REQUEST( )->SET_URI_PATH( I_URI_PATH = RELATIVE_URL ).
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
*        SHIFT LS_TAB by 1 places RIGHT.
          DATA(w_len_pres) = strlen( ls_tab_pres ).
          w_len_pres = w_len_pres - 1.
*        subtract 1 from W_LEN.
          DATA(lv_token_pres) = ls_tab_pres+0(w_len_pres).
*        DATA(Bearer_token) = 'Bearer' <token>
          CONCATENATE 'Bearer' lv_token_pres INTO DATA(bearer_token_pres) SEPARATED BY space.

        ENDIF.

      ENDLOOP.

      TRY.
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination2_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYDIALYSIS_NOTES' ).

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
          "create http destination by url; API endpoint for API sandbox
          DATA(lo_http_destination3_pres) =
            cl_http_destination_provider=>create_by_url( 'https://adsrestapi-formsprocessing.cfapps.us10.hana.ondemand.com/v1/forms/ZYDIALYSIS_NOTES/templates/ZYDIALYSIS_NOTES' ).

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
              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"YY1_ZPHARMACY_SALE/YY1_ZPHARMACY_SALE"}' ).
*              lo_web_http_request3_pres->set_text( '{"changeNotAllowed":false,"embedFont":0,"formLocale":"en_US","printQueue":"PRINT_QUEUE","formType":"print","printNotAllowed":false,"taggedPdf":1,"xdpTemplate":"ZDAILY_INTAKE_OUTPUT"}' ).
            CATCH  cx_web_message_error   INTO DATA(lx_msg_error_pres).

          ENDTRY.
          "set request method and execute request
          TRY.
              DATA(lo_web_http_response3_pres) = lo_web_http_client3_pres->execute( if_web_http_client=>get ).
            CATCH cx_web_http_client_error  INTO DATA(lx_httpclnt_pres).

          ENDTRY.
          DATA(lv_response3_pres) = lo_web_http_response3_pres->get_text( ).
*        data(lv_xml) = cl_web_http_utility=>encode_base64( LO_WEB_HTTP_RESPONSE3 )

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
*             ev_pages        = DATA(lv_pages)
          ).

        CATCH cx_fp_ads_util.
          "handle exception
      ENDTRY.

      <fs_notes>-attachment = lv_pdf.
      <fs_notes>-mimetype = 'APPLICATION/PDF'.

      CONCATENATE 'Dialysis Notes' <fs_notes>-admid '_' <fs_notes>-zdate  '.PDF' INTO <fs_notes>-filename.

      MODIFY ENTITIES OF zydialysis_i_notes IN LOCAL MODE
      ENTITY notes
      UPDATE FIELDS (  attachment mimetype filename )
      WITH CORRESPONDING #( it_notes )
      REPORTED DATA(report_pdf)
      FAILED DATA(failed_pdf).

*    "Read changed data for action result
      READ ENTITIES OF zydialysis_i_notes IN LOCAL MODE
      ENTITY notes
      ALL FIELDS WITH
      CORRESPONDING #( keys )
      RESULT DATA(dis).

      result = VALUE #( FOR diss IN dis
               ( %tky   = diss-%tky
                 %param = diss ) ).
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
